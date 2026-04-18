import 'package:flutter/material.dart';

/// Horizontal tone selector chips for AI features.
///
/// Allows the user to pick a tone for email generation or text rewriting.
class ToneSelector extends StatelessWidget {
  final String selectedTone;
  final void Function(String tone) onToneSelected;

  const ToneSelector({
    super.key,
    required this.selectedTone,
    required this.onToneSelected,
  });

  static const List<String> tones = [
    'Professional',
    'Casual',
    'Friendly',
    'Formal',
    'Assertive',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tones.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final tone = tones[index];
          final isSelected = tone == selectedTone;

          return GestureDetector(
            onTap: () => onToneSelected(tone),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF4A90D9).withValues(alpha: 0.25)
                    : const Color(0xFF2D3139),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF4A90D9)
                      : Colors.white12,
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                tone,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF6AB0FF) : Colors.white54,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
