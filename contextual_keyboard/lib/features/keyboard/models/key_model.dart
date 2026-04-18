import 'dart:ui';

/// Represents a single key on the keyboard with its visual and positional data.
///
/// Used for both rendering the key widget and mapping swipe gesture coordinates
/// to the nearest key during swipe typing.
enum KeyType {
  letter,
  number,
  symbol,
  backspace,
  enter,
  shift,
  space,
  tab,        // switches to symbols/emoji/AI tabs
  voice,
  emoji,
  special,
}

class KeyModel {
  /// Display label on the key face
  final String label;

  /// Value committed when pressed (may differ from label, e.g. shifted)
  final String value;

  /// Uppercase value when shifted
  final String? shiftValue;

  /// Key type for special handling
  final KeyType type;

  /// Flex weight for proportional sizing within a row
  final double flex;

  /// Absolute screen position (set after layout)
  Rect bounds = Rect.zero;

  KeyModel({
    required this.label,
    String? value,
    this.shiftValue,
    this.type = KeyType.letter,
    this.flex = 1.0,
  }) : value = value ?? label;

  /// Get the current value based on shift state.
  String getValue(bool isShifted) {
    if (isShifted && type == KeyType.letter) {
      return shiftValue ?? value.toUpperCase();
    }
    return value;
  }

  /// Center point of this key (for swipe matching).
  Offset get center => bounds.center;
}
