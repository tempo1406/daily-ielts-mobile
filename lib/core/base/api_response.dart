sealed class ApiResponse<T> {
  const ApiResponse();

  factory ApiResponse.success({
    required T data,
    required int statusCode,
    required String message,
  }) = Success<T>;

  factory ApiResponse.failure({
    required String message,
    required int statusCode,
  }) = Failure<T>;

  /// Trả về `data` nếu là Success, ngược lại trả về null
  T? get dataOrNull => this is Success<T> ? (this as Success<T>).data : null;

  /// Kiểm tra trạng thái
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  /// Hàm fold xử lý success và failure
  R fold<R>({
    required R Function(Success<T> success) onSuccess,
    required R Function(Failure<T> failure) onFailure,
  }) {
    if (this is Success<T>) {
      return onSuccess(this as Success<T>);
    } else {
      return onFailure(this as Failure<T>);
    }
  }
}

class Success<T> extends ApiResponse<T> {
  final T data;
  final int statusCode;
  final String message;

  const Success({
    required this.data,
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() =>
      'Success(data: $data, statusCode: $statusCode, message: $message)';
}

class Failure<T> extends ApiResponse<T> {
  final String message;
  final int statusCode;

  const Failure({required this.message, required this.statusCode});

  @override
  String toString() => 'Failure(statusCode: $statusCode, message: $message)';
}
