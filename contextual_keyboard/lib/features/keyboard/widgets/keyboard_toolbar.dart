import 'package:flutter/material.dart';

/// Suggestion toolbar displayed above the keyboard.
///
/// Shows AI-generated suggestions, autocomplete predictions, or
/// swipe typing candidates. Tapping a suggestion commits it.
class KeyboardToolbar extends StatelessWidget {
  final List<String> suggestions;
  final void Function(String suggestion) onSuggestionTap;
  final bool isLoading;

  const KeyboardToolbar({
    super.key,
    required this.suggestions,
    required this.onSuggestionTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        color: Color(0xFF2C2F36),
        border: Border(
          bottom: BorderSide(color: Color(0xFF404450), width: 0.5),
        ),
      ),
      child: isLoading
          ? _buildLoadingState()
          : suggestions.isEmpty
              ? _buildEmptyState()
              : _buildSuggestionList(),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Thinking...',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'Contextual AI Keyboard',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.3),
          fontSize: 13,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSuggestionList() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemCount: suggestions.length,
      separatorBuilder: (_, __) => VerticalDivider(
        color: Colors.white.withValues(alpha: 0.15),
        width: 1,
        indent: 10,
        endIndent: 10,
      ),
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onSuggestionTap(suggestion),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: Text(
                suggestion,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
