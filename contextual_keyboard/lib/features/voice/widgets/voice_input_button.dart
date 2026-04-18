import 'package:flutter/material.dart';

/// Animated microphone button for voice input.
///
/// - Press and hold to record
/// - Visual feedback with pulsing animation during recording
/// - Release to stop and process
class VoiceInputButton extends StatefulWidget {
  final bool isRecording;
  final bool isProcessing;
  final VoidCallback onRecordStart;
  final VoidCallback onRecordStop;

  const VoiceInputButton({
    super.key,
    required this.isRecording,
    required this.isProcessing,
    required this.onRecordStart,
    required this.onRecordStop,
  });

  @override
  State<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends State<VoiceInputButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulseAnim = Tween(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(VoiceInputButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRecording && !oldWidget.isRecording) {
      _pulseCtrl.repeat(reverse: true);
    } else if (!widget.isRecording && oldWidget.isRecording) {
      _pulseCtrl.stop();
      _pulseCtrl.reset();
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => widget.onRecordStart(),
      onLongPressEnd: (_) => widget.onRecordStop(),
      child: AnimatedBuilder(
        animation: _pulseAnim,
        builder: (context, child) {
          return Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.isRecording
                  ? Colors.red.withValues(alpha: 0.2)
                  : widget.isProcessing
                      ? Colors.blue.withValues(alpha: 0.2)
                      : Colors.transparent,
            ),
            child: Transform.scale(
              scale: widget.isRecording ? _pulseAnim.value : 1.0,
              child: Icon(
                widget.isProcessing
                    ? Icons.hourglass_top
                    : widget.isRecording
                        ? Icons.mic
                        : Icons.mic_none,
                color: widget.isRecording
                    ? Colors.red
                    : widget.isProcessing
                        ? Colors.blue
                        : Colors.white70,
                size: 24,
              ),
            ),
          );
        },
      ),
    );
  }
}
