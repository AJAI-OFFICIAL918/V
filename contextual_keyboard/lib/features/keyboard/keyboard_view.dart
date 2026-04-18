import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/keyboard_provider.dart';
import '../swipe/swipe_detector.dart';
import '../swipe/swipe_engine.dart';
import '../ai/widgets/ai_panel.dart';
import '../voice/widgets/voice_input_button.dart';
import '../voice/voice_service.dart';
import '../../core/channels/keyboard_channel.dart';
import 'widgets/key_widget.dart';
import 'widgets/keyboard_toolbar.dart';
import 'layouts/qwerty_layout.dart';
import 'models/key_model.dart';

class KeyboardView extends StatefulWidget {
  const KeyboardView({super.key});

  @override
  State<KeyboardView> createState() => _KeyboardViewState();
}

class _KeyboardViewState extends State<KeyboardView> {
  late final SwipeEngine _swipeEngine;
  final VoiceService _voiceService = VoiceService();
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _swipeEngine = SwipeEngine(keys: QwertyLayout.allLetterKeys);
    // You could initialize suggestions here or fetch some defaults
  }

  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }

  void _handleVoiceStart(KeyboardProvider provider) async {
    final started = await _voiceService.startRecording();
    if (started) {
      provider.setRecording(true);
    }
  }

  void _handleVoiceStop(KeyboardProvider provider) async {
    provider.setRecording(false);
    setState(() => _suggestions = ['Listening...']);
    final text = await _voiceService.tamilVoiceToEnglish();
    if (text.isNotEmpty && !text.startsWith('Error') && !text.startsWith('[')) {
      KeyboardChannel.commitFullText(text);
    }
    setState(() => _suggestions = []);
  }

  void _handleSwipe(List<Offset> path, KeyboardProvider provider) {
    if (provider.currentLayoutType != KeyboardLayoutType.letters) return;
    
    final candidates = _swipeEngine.processSwipe(path);
    if (candidates.isNotEmpty) {
      provider.commitWord(candidates.first);
      setState(() {
        _suggestions = candidates;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<KeyboardProvider>(
      builder: (context, provider, child) {
        return Container(
          color: const Color(0xFF1E2128),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Suggestion Toolbar or AI Panel
              if (provider.isAIPanelOpen)
                AIPanel(
                  onInsertText: (text) {
                    KeyboardChannel.commitFullText(text);
                    provider.toggleAIPanel(); // Close panel after insert
                  },
                )
              else
                KeyboardToolbar(
                  suggestions: provider.isRecording ? ['Listening...'] : _suggestions,
                  isLoading: provider.isRecording,
                  onSuggestionTap: (suggestion) {
                    // Usually this means replacing current word, but for simplicity
                    KeyboardChannel.sendText('$suggestion ');
                    setState(() => _suggestions = []);
                  },
                ),

              // Keyboard Layout
              SwipeDetector(
                onSwipeComplete: (path) => _handleSwipe(path, provider),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: provider.activeLayout.map((row) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: row.map((keyModel) {
                            // Intercept Voice Key
                            if (keyModel.type == KeyType.voice) {
                              return Expanded(
                                flex: (keyModel.flex * 10).round(),
                                child: VoiceInputButton(
                                  isRecording: provider.isRecording,
                                  isProcessing: false,
                                  onRecordStart: () => _handleVoiceStart(provider),
                                  onRecordStop: () => _handleVoiceStop(provider),
                                ),
                              );
                            }

                            return KeyWidget(
                              keyModel: keyModel,
                              isShifted: provider.isShifted,
                              onTap: () => provider.handleKeyTap(keyModel),
                              onLongPress: () {
                                // Add logic for long press if needed
                              },
                            );
                          }).toList(),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
