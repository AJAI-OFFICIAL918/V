import 'dart:async';

/// A reusable debouncer that delays execution until the user stops interacting
/// for the specified [duration].
///
/// Used to prevent API calls on every keystroke — only fires after the user pauses.
class Debouncer {
  final Duration duration;
  Timer? _timer;

  Debouncer({int milliseconds = 400})
      : duration = Duration(milliseconds: milliseconds);

  /// Schedule [action] to run after [duration]. Cancels any pending action.
  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  /// Cancel any pending action.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Whether there is a pending action.
  bool get isActive => _timer?.isActive ?? false;

  /// Dispose the debouncer.
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
