extension Let<T> on T {
  /// Kotlin-style scope function, handy with `?.`: `row?.let(toEntity)`.
  R let<R>(R Function(T) f) => f(this);
}
