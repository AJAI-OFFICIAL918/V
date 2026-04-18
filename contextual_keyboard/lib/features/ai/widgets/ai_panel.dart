import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/ai_provider.dart';
import 'tone_selector.dart';

/// AI feature panel displayed as an overlay above the keyboard.
///
/// Features:
/// - Email generation
/// - Tone rewriting
/// - Tanglish → English conversion
/// - Input field + output display
class AIPanel extends StatefulWidget {
  final void Function(String text) onInsertText;

  const AIPanel({super.key, required this.onInsertText});

  @override
  State<AIPanel> createState() => _AIPanelState();
}

class _AIPanelState extends State<AIPanel> {
  final _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AIProvider>(
      builder: (context, ai, _) {
        return Container(
          height: 320,
          decoration: const BoxDecoration(
            color: Color(0xFF1E2128),
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Feature tabs
              _buildFeatureTabs(ai),

              // Input area
              _buildInputArea(ai),

              // Output / Result
              Expanded(child: _buildOutput(ai)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeatureTabs(AIProvider ai) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          _featureChip('✉️ Email', AIFeature.email, ai),
          const SizedBox(width: 6),
          _featureChip('🎨 Tone', AIFeature.toneRewrite, ai),
          const SizedBox(width: 6),
          _featureChip('🔄 Tanglish', AIFeature.tanglish, ai),
        ],
      ),
    );
  }

  Widget _featureChip(String label, AIFeature feature, AIProvider ai) {
    final isSelected = ai.selectedFeature == feature;
    return Expanded(
      child: GestureDetector(
        onTap: () => ai.selectFeature(feature),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF4A90D9)
                : const Color(0xFF2D3139),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF4A90D9)
                  : Colors.white12,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea(AIProvider ai) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        children: [
          // Tone selector (visible for Email and Tone Rewrite)
          if (ai.selectedFeature == AIFeature.email ||
              ai.selectedFeature == AIFeature.toneRewrite)
            ToneSelector(
              selectedTone: ai.selectedTone,
              onToneSelected: ai.selectTone,
            ),

          const SizedBox(height: 6),

          // Text input
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D3139),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _inputController,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: _getHint(ai.selectedFeature),
                      hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 13,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Generate button
              GestureDetector(
                onTap: ai.isLoading
                    ? null
                    : () => _generate(ai),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ai.isLoading
                        ? const Color(0xFF3A3F48)
                        : const Color(0xFF4A90D9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ai.isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white54,
                          ),
                        )
                      : const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOutput(AIProvider ai) {
    if (ai.result == null && !ai.isLoading) {
      return Center(
        child: Text(
          'Type your input above and tap ✨ to generate',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.3),
            fontSize: 13,
          ),
        ),
      );
    }

    if (ai.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF4A90D9)),
            SizedBox(height: 8),
            Text(
              'Generating...',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        if (ai.result != null) {
          widget.onInsertText(ai.result!);
        }
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF2D3139),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF4A90D9).withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: Color(0xFF4A90D9), size: 14),
                const SizedBox(width: 6),
                const Text(
                  'Tap to insert',
                  style: TextStyle(
                    color: Color(0xFF4A90D9),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => ai.clearResult(),
                  child: const Icon(Icons.close, color: Colors.white38, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  ai.result ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getHint(AIFeature feature) {
    switch (feature) {
      case AIFeature.email:
        return 'Describe the email you need...';
      case AIFeature.toneRewrite:
        return 'Enter text to rewrite...';
      case AIFeature.tanglish:
        return 'Type in Tanglish...';
    }
  }

  void _generate(AIProvider ai) {
    final input = _inputController.text.trim();
    if (input.isEmpty) return;

    switch (ai.selectedFeature) {
      case AIFeature.email:
        ai.generateEmail(input);
        break;
      case AIFeature.toneRewrite:
        ai.rewriteTone(input);
        break;
      case AIFeature.tanglish:
        ai.tanglishToEnglish(input);
        break;
    }
  }
}
