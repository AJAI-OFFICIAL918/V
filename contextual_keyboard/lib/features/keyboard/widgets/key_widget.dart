import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/key_model.dart';

/// A single key button on the keyboard.
///
/// Lightweight StatelessWidget with haptic feedback, press animation,
/// and adaptive sizing via flex weight.
class KeyWidget extends StatefulWidget {
  final KeyModel keyModel;
  final bool isShifted;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const KeyWidget({
    super.key,
    required this.keyModel,
    required this.isShifted,
    required this.onTap,
    this.onLongPress,
  });

  @override
  State<KeyWidget> createState() => _KeyWidgetState();
}

class _KeyWidgetState extends State<KeyWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 60),
    );
    _scaleAnim = Tween(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final km = widget.keyModel;
    final isAction = km.type == KeyType.backspace ||
        km.type == KeyType.enter ||
        km.type == KeyType.shift;
    final isSpecial = km.type == KeyType.tab ||
        km.type == KeyType.emoji ||
        km.type == KeyType.voice;

    return Expanded(
      flex: (km.flex * 10).round(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Store bounds after layout for swipe coordinate mapping
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final box = context.findRenderObject() as RenderBox?;
            if (box != null && box.hasSize) {
              final pos = box.localToGlobal(Offset.zero);
              km.bounds = Rect.fromLTWH(
                pos.dx, pos.dy, box.size.width, box.size.height,
              );
            }
          });

          return AnimatedBuilder(
            animation: _scaleAnim,
            builder: (context, child) => Transform.scale(
              scale: _scaleAnim.value,
              child: child,
            ),
            child: GestureDetector(
              onTapDown: (_) => _scaleCtrl.forward(),
              onTapUp: (_) {
                _scaleCtrl.reverse();
                HapticFeedback.lightImpact();
                widget.onTap();
              },
              onTapCancel: () => _scaleCtrl.reverse(),
              onLongPress: widget.onLongPress,
              child: Container(
                margin: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  color: _getKeyColor(isAction, isSpecial),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      offset: const Offset(0, 1),
                      blurRadius: 1.5,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: _buildLabel(km, isAction, isSpecial),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getKeyColor(bool isAction, bool isSpecial) {
    if (widget.keyModel.type == KeyType.enter) {
      return const Color(0xFF4A90D9); // Blue accent for Enter
    }
    if (isAction || isSpecial) {
      return const Color(0xFF404550); // Darker for action keys
    }
    if (widget.keyModel.type == KeyType.space) {
      return const Color(0xFF3A3F48);
    }
    return const Color(0xFF4B5059); // Standard key color
  }

  Widget _buildLabel(KeyModel km, bool isAction, bool isSpecial) {
    if (km.type == KeyType.space) {
      return Text(
        'space',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.5),
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
      );
    }

    final label = widget.isShifted && km.type == KeyType.letter
        ? km.label.toUpperCase()
        : km.label;

    final isEmoji = km.type == KeyType.emoji ||
        km.type == KeyType.voice ||
        km.value == 'AI';

    return Text(
      label,
      style: TextStyle(
        color: km.type == KeyType.enter
            ? Colors.white
            : isEmoji
                ? null // Emoji renders natively
                : Colors.white.withValues(alpha: 0.92),
        fontSize: isAction || isSpecial || isEmoji ? 18 : 20,
        fontWeight: km.type == KeyType.letter
            ? FontWeight.w400
            : FontWeight.w500,
      ),
    );
  }
}
