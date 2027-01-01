import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/approvals/domain/proposal_entity.dart';
import '../../core/approvals/state/pending_proposals_provider.dart';
import '../../core/assistant/domain/ai_task_entity.dart';
import '../../core/assistant/state/ask_ai_provider.dart';
import '../../core/assistant/state/assistant_provider.dart';
import '../../l10n/proposal_text.dart';
import '../../services/files/attachment_loader.dart';
import '../../services/files/file_service.dart';
import '../../utils/exceptions/app_exception.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../approvals/proposal_review_screen.dart';
import '../common/widgets/widgets.dart';

/// Where an attachment comes from.
enum _Source {
  camera,
  gallery,
  file;

  String get label => switch (this) {
    camera => l10n.takePhoto,
    gallery => l10n.chooseGallery,
    file => l10n.chooseFile,
  };
}

typedef _Attachment = ({String path, String name});

/// Ask the AI anything about your data, or let it prepare changes (F-AI-12). Follow-up questions work while the
/// screen is open; nothing of the conversation is stored. With [task] it starts right away, and a single proposal
/// opens straight in its review.
class AskAiScreen extends ConsumerStatefulWidget {
  const AskAiScreen({super.key, this.task});
  final AiTask? task;

  @override
  ConsumerState<AskAiScreen> createState() => _AskAiScreenState();
}

class _AskAiScreenState extends ConsumerState<AskAiScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  _Attachment? _file;

  static List<String> get _examples => [l10n.askExample1, l10n.askExample2, l10n.askExample3];

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      Future.microtask(() {
        if (mounted) _run(widget.task!);
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _run(AiTask task) async {
    final proposals = await ref.read(askAiProvider.notifier).send(task);
    if (!mounted) return;
    if (identical(task, widget.task) &&
        proposals.length == 1 &&
        ref.read(askAiProvider).error == null &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      await Routes.replace<void>(context, ProposalReviewScreen(id: proposals.single));
    }
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty || ref.read(askAiProvider).busy) return;
    final file = _file;
    _text.clear();
    setState(() => _file = null);
    _run(AiTask(instruction: text, label: text, filePath: file?.path, fileName: file?.name));
  }

  Future<void> _attach() async {
    final from = await pickOne<_Source>(
      context,
      title: l10n.addPhotoFile,
      values: _Source.values,
      label: (s) => s.label,
      subtitle: (s) => s == _Source.file ? l10n.fileKinds : null,
    );
    if (from == null) return;
    try {
      final _Attachment? picked;
      if (from == _Source.file) {
        final f = await ref.read(fileServiceProvider).pickOne();
        if (f == null) return;
        if (f.path == null) {
          throw ImportException('${f.name} could not be read.', code: ErrorCode.namedFileUnreadable, args: [f.name]);
        }
        // Refuse an unreadable file now, not after the question was sent.
        await ref.read(attachmentLoaderProvider).load(f.path!, name: f.name);
        picked = (path: f.path!, name: f.name);
      } else {
        final x = await ImagePicker().pickImage(
          source: from == _Source.camera ? ImageSource.camera : ImageSource.gallery,
          maxWidth: 1600,
          imageQuality: 85,
        );
        picked = x == null ? null : (path: x.path, name: l10n.photo);
      }
      if (picked != null && mounted) setState(() => _file = picked);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = ref.watch(askAiProvider);
    final provider = ref.watch(assistantConfigProvider).value?.provider;
    ref.listen(askAiProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    });
    return CalmScaffold(
      controller: _scroll,
      top: TopRow(
        left: const CloseLink(),
        center: Text(l10n.askAi),
        right: Text(provider?.label ?? '', style: AppText.tiny(c)),
      ),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_file != null) ListRow(title: _file!.name, onDelete: () => setState(() => _file = null)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FieldInput(
                  label: l10n.questionOrChange,
                  controller: _text,
                  maxLines: 4,
                  dictation: true,
                  autofocus: widget.task == null,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              StepButton('＋', onTap: s.busy ? null : _attach),
              const SizedBox(width: 8),
              StepButton('↑', color: c.accent, onTap: s.busy || _text.text.trim().isEmpty ? null : _send),
            ],
          ),
        ],
      ),
      children: [
        if (s.messages.isEmpty) ...[
          ScreenTitle(l10n.whatToKnow, size: 22),
          SubText(l10n.changesPrepared, top: 8),
          Hairlines(
            top: 18,
            children: [
              for (final e in _examples) ListRow(title: e, muted: true, onTap: () => setState(() => _text.text = e)),
            ],
          ),
        ],
        for (final m in s.messages) _message(m, c),
        if (s.activity != null)
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Row(
              children: [
                SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.5, color: c.accent)),
                const SizedBox(width: 12),
                Text(switch (s.activity!) {
                  AskActivity.thinking => l10n.thinking,
                  AskActivity.reading => l10n.readingData,
                  AskActivity.proposing => l10n.preparingProposal,
                }, style: AppText.small(c)),
              ],
            ),
          ),
        if (s.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Text(ExceptionMapper.message(s.error!), style: AppText.small(c).copyWith(color: c.warn)),
          ),
        if (s.failed != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextLink(l10n.tryAgain, size: 13, onTap: () => _run(s.failed!)),
          ),
      ],
    );
  }

  Widget _message(AskMessage m, AppColors c) => Padding(
    padding: const EdgeInsets.only(top: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (m.fromUser) ...[
          Text(l10n.you, style: AppText.caption(c)),
          const SizedBox(height: 2),
          Text(m.text, style: AppText.small(c)),
          if (m.fileName != null) Text(m.fileName!, style: AppText.tiny(c)),
        ] else ...[
          if (m.text.isNotEmpty) SelectableText(m.text, style: AppText.body(c)),
          if (m.proposalIds.isNotEmpty)
            Hairlines(top: 12, children: [for (final id in m.proposalIds) _ProposalRow(id: id)]),
        ],
      ],
    ),
  );
}

class _ProposalRow extends ConsumerWidget {
  const _ProposalRow({required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(proposalByIdProvider(id)).value;
    if (p == null) return const SizedBox.shrink();
    return ListRow(
      title: p.displayTitle,
      subtitle: p.displaySummary,
      muted: !p.isPending,
      trailing: switch (p.status) {
        ProposalStatus.pending => Tag(l10n.review, tone: TagTone.warn),
        ProposalStatus.approved => Tag(l10n.approved),
        ProposalStatus.rejected => Tag(l10n.rejected, tone: TagTone.amber),
      },
      onTap: () => Routes.push(context, ProposalReviewScreen(id: id)),
    );
  }
}
