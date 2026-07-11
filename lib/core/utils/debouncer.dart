import 'dart:async';

/// Runs [action] after [delay] of silence — cancels any pending call when
/// [run] is invoked again before the delay elapses. Shared by every
/// search-as-you-type input in the app instead of hand-rolled `Timer`s.
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({this.delay = const Duration(milliseconds: 400)});

  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() => cancel();
}
