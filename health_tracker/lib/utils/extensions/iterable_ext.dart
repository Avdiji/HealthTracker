extension IterableExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;

  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }

  Map<K, List<T>> groupBy<K>(K Function(T) key) {
    final out = <K, List<T>>{};
    for (final e in this) {
      (out[key(e)] ??= []).add(e);
    }
    return out;
  }

  Iterable<R> mapIndexed<R>(R Function(int index, T e) f) sync* {
    var i = 0;
    for (final e in this) {
      yield f(i++, e);
    }
  }
}
