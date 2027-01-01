sealed class Result<T, F> {
  const new();
}

final class Success<T, F> extends Result<T, F> {
  const new(this.value);

  final T value;
}

final class Failure<T, F> extends Result<T, F> {
  const new(this.reason);

  final F reason;
}
