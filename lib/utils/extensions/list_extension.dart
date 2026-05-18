import 'dart:math';

extension ListExtensions<T> on List<T> {
  T random() {
    final random = Random();
    return this[random.nextInt(length)];
  }
}
