import '../models/key_model.dart';

/// QWERTY keyboard layout definitions.
///
/// Each row is a list of [KeyModel] objects with flex weights for proportional sizing.
/// The layout is designed to mimic standard mobile keyboards (Gboard-like).
class QwertyLayout {
  QwertyLayout._();

  /// Standard QWERTY letter rows
  static List<List<KeyModel>> get letterRows => [
        // Row 1: q w e r t y u i o p
        'qwertyuiop'
            .split('')
            .map((c) => KeyModel(label: c, type: KeyType.letter))
            .toList(),

        // Row 2: a s d f g h j k l
        'asdfghjkl'
            .split('')
            .map((c) => KeyModel(label: c, type: KeyType.letter))
            .toList(),

        // Row 3: shift + z x c v b n m + backspace
        [
          KeyModel(label: '⇧', value: 'SHIFT', type: KeyType.shift, flex: 1.5),
          ...'zxcvbnm'
              .split('')
              .map((c) => KeyModel(label: c, type: KeyType.letter)),
          KeyModel(label: '⌫', value: 'BACKSPACE', type: KeyType.backspace, flex: 1.5),
        ],

        // Row 4: bottom bar — 123, emoji, voice, space, tone, enter
        [
          KeyModel(label: '123', value: 'NUMBERS', type: KeyType.tab, flex: 1.2),
          KeyModel(label: '😊', value: 'EMOJI', type: KeyType.emoji, flex: 1.0),
          KeyModel(label: '🎤', value: 'VOICE', type: KeyType.voice, flex: 1.0),
          KeyModel(label: 'space', value: ' ', type: KeyType.space, flex: 4.0),
          KeyModel(label: '✨', value: 'AI', type: KeyType.tab, flex: 1.0),
          KeyModel(label: '↵', value: 'ENTER', type: KeyType.enter, flex: 1.5),
        ],
      ];

  /// Number & symbol rows (shown when "123" is pressed)
  static List<List<KeyModel>> get numberRows => [
        '1234567890'
            .split('')
            .map((c) => KeyModel(label: c, type: KeyType.number))
            .toList(),
        '@#\$_&-+()'
            .split('')
            .map((c) => KeyModel(label: c, type: KeyType.symbol))
            .toList(),
        [
          KeyModel(label: '=\\<', value: 'SYMBOLS2', type: KeyType.tab, flex: 1.5),
          ...'*"\'/:;!?'
              .split('')
              .map((c) => KeyModel(label: c, type: KeyType.symbol)),
          KeyModel(label: '⌫', value: 'BACKSPACE', type: KeyType.backspace, flex: 1.5),
        ],
        [
          KeyModel(label: 'ABC', value: 'LETTERS', type: KeyType.tab, flex: 1.2),
          KeyModel(label: '😊', value: 'EMOJI', type: KeyType.emoji, flex: 1.0),
          KeyModel(label: '🎤', value: 'VOICE', type: KeyType.voice, flex: 1.0),
          KeyModel(label: 'space', value: ' ', type: KeyType.space, flex: 4.0),
          KeyModel(label: '.', value: '.', type: KeyType.symbol, flex: 1.0),
          KeyModel(label: '↵', value: 'ENTER', type: KeyType.enter, flex: 1.5),
        ],
      ];

  /// Extended symbols (shown when "=\\<" is pressed)
  static List<List<KeyModel>> get symbolRows => [
        '~`|•√π÷×¶'
            .split('')
            .map((c) => KeyModel(label: c, type: KeyType.symbol))
            .toList(),
        '£¥€¢^°={}' 
            .split('')
            .map((c) => KeyModel(label: c, type: KeyType.symbol))
            .toList(),
        [
          KeyModel(label: '123', value: 'NUMBERS', type: KeyType.tab, flex: 1.5),
          ...'\\©®™℅[]'
              .split('')
              .map((c) => KeyModel(label: c, type: KeyType.symbol)),
          KeyModel(label: '⌫', value: 'BACKSPACE', type: KeyType.backspace, flex: 1.5),
        ],
        [
          KeyModel(label: 'ABC', value: 'LETTERS', type: KeyType.tab, flex: 1.2),
          KeyModel(label: '😊', value: 'EMOJI', type: KeyType.emoji, flex: 1.0),
          KeyModel(label: '🎤', value: 'VOICE', type: KeyType.voice, flex: 1.0),
          KeyModel(label: 'space', value: ' ', type: KeyType.space, flex: 4.0),
          KeyModel(label: '.', value: '.', type: KeyType.symbol, flex: 1.0),
          KeyModel(label: '↵', value: 'ENTER', type: KeyType.enter, flex: 1.5),
        ],
      ];

  /// All letter keys (for swipe engine coordinate mapping)
  static List<KeyModel> get allLetterKeys {
    final keys = <KeyModel>[];
    for (final row in letterRows) {
      for (final key in row) {
        if (key.type == KeyType.letter) {
          keys.add(key);
        }
      }
    }
    return keys;
  }
}
