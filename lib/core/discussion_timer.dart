import 'dart:async';

class DiscussionTimer {
  DiscussionTimer({this.durationSeconds = 180});

  final int durationSeconds;
  Timer? _timer;
  int remainingSeconds = 180;

  void start({
    required void Function(int remainingSeconds) onTick,
    required void Function() onComplete,
  }) {
    stop();
    remainingSeconds = durationSeconds;
    onTick(remainingSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remainingSeconds -= 1;
      onTick(remainingSeconds);
      if (remainingSeconds <= 0) {
        stop();
        onComplete();
      }
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stop();
  }
}
