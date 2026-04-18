import 'package:flutter/material.dart';

/// Tracks finger movement across the keyboard for swipe/glide typing.
///
/// Uses GestureDetector's pan events to record the coordinate path,
/// then emits the path for the [SwipeEngine] to resolve into word candidates.
class SwipeDetector extends StatefulWidget {
  final Widget child;
  final void Function(List<Offset> path) onSwipeComplete;
  final void Function(Offset point)? onSwipeUpdate;
  final void Function()? onSwipeStart;

  const SwipeDetector({
    super.key,
    required this.child,
    required this.onSwipeComplete,
    this.onSwipeUpdate,
    this.onSwipeStart,
  });

  @override
  State<SwipeDetector> createState() => _SwipeDetectorState();
}

class _SwipeDetectorState extends State<SwipeDetector> {
  final List<Offset> _path = [];
  bool _isSwiping = false;

  // Minimum distance to qualify as a swipe (not a tap)
  static const double _minSwipeDistance = 40.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: widget.child,
    );
  }

  void _onPanStart(DragStartDetails details) {
    _path.clear();
    _path.add(details.globalPosition);
    _isSwiping = true;
    widget.onSwipeStart?.call();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isSwiping) return;

    final point = details.globalPosition;
    _path.add(point);
    widget.onSwipeUpdate?.call(point);
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_isSwiping) return;
    _isSwiping = false;

    // Only process if path is long enough to be a swipe
    if (_path.length > 2) {
      final totalDistance = _calculateTotalDistance();
      if (totalDistance > _minSwipeDistance) {
        widget.onSwipeComplete(List.from(_path));
      }
    }
    _path.clear();
  }

  double _calculateTotalDistance() {
    double distance = 0;
    for (int i = 1; i < _path.length; i++) {
      distance += (_path[i] - _path[i - 1]).distance;
    }
    return distance;
  }
}
