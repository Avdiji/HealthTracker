import 'package:drift/drift.dart';

@DataClassName('BodyEntryRow')
class BodyEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Local calendar day, `yyyy-MM-dd`.
  TextColumn get day => text()();
  RealColumn get weight => real().nullable()();
  RealColumn get waist => real().nullable()();
  RealColumn get chest => real().nullable()();
  RealColumn get arm => real().nullable()();
  RealColumn get hips => real().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get source => text().withDefault(const Constant('manual'))();
}

/// AI proposals waiting for approval (F-AP). Survive restarts.
@DataClassName('ProposalRow')
class Proposals extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// mealLog | food | dish | exercises | workout | plan | sessionLog | bodyEntry | intakeTargets
  TextColumn get kind => text()();
  TextColumn get payloadJson => text()();
  TextColumn get title => text()();
  TextColumn get summary => text().withDefault(const Constant(''))();

  /// Name of the MCP tool that created it.
  TextColumn get origin => text()();
  TextColumn get handoffId => text().nullable()();

  /// Local path of the photo or file the hand-off started from.
  TextColumn get sourceFile => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// pending | approved | rejected
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get resolvedAt => dateTime().nullable()();
}

/// Hand-offs to Claude started inside the app (F-AI-08).
@DataClassName('HandoffRow')
class Handoffs extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get filePath => text().nullable()();
  TextColumn get instruction => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Activity log of MCP tool calls (F-AI-10).
@DataClassName('ToolCallRow')
class ToolCalls extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime().withDefault(currentDateAndTime)();
  TextColumn get tool => text()();

  /// system | read | proposal
  TextColumn get kind => text()();
  BoolColumn get ok => boolean()();
  IntColumn get bytes => integer().withDefault(const Constant(0))();
  TextColumn get message => text().withDefault(const Constant(''))();
}

/// Small JSON documents: profile, targets, settings, assistant config/policy.
@DataClassName('KvRow')
class KeyValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
