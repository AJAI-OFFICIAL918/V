/// Local emoji dataset organized by categories.
///
/// Uses Unicode emoji characters directly — no external dependencies.
/// Supports search by keyword and tracks recently used emojis.
class EmojiService {
  /// All emoji categories with their emojis.
  static const Map<String, List<String>> categories = {
    'Smileys': [
      '😀', '😃', '😄', '😁', '😆', '😅', '🤣', '😂', '🙂', '🙃',
      '😉', '😊', '😇', '🥰', '😍', '🤩', '😘', '😗', '☺️', '😚',
      '😋', '😛', '😜', '🤪', '😝', '🤑', '🤗', '🤭', '🤫', '🤔',
      '🤐', '🤨', '😐', '😑', '😶', '😏', '😒', '🙄', '😬', '🤥',
      '😌', '😔', '😪', '🤤', '😴', '😷', '🤒', '🤕', '🤢', '🤮',
      '🤧', '🥵', '🥶', '🥴', '😵', '🤯', '🤠', '🥳', '🥸', '😎',
      '🤓', '🧐', '😕', '😟', '🙁', '☹️', '😮', '😯', '😲', '😳',
      '🥺', '😦', '😧', '😨', '😰', '😥', '😢', '😭', '😱', '😖',
      '😣', '😞', '😓', '😩', '😫', '🥱', '😤', '😡', '😠', '🤬',
    ],
    'Gestures': [
      '👋', '🤚', '🖐️', '✋', '🖖', '👌', '🤌', '🤏', '✌️', '🤞',
      '🤟', '🤘', '🤙', '👈', '👉', '👆', '🖕', '👇', '☝️', '👍',
      '👎', '✊', '👊', '🤛', '🤜', '👏', '🙌', '👐', '🤲', '🤝',
      '🙏', '💪', '🦾', '🖊️', '✍️',
    ],
    'Hearts': [
      '❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍', '🤎', '💔',
      '❣️', '💕', '💞', '💓', '💗', '💖', '💘', '💝', '💟', '♥️',
    ],
    'People': [
      '👶', '🧒', '👦', '👧', '🧑', '👱', '👨', '🧔', '👩', '🧓',
      '👴', '👵', '🙍', '🙎', '🙅', '🙆', '💁', '🙋', '🧏', '🙇',
      '🤦', '🤷', '👮', '🕵️', '💂', '🥷', '👷', '🤴', '👸', '👰',
    ],
    'Animals': [
      '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼', '🐻‍❄️', '🐨',
      '🐯', '🦁', '🐮', '🐷', '🐸', '🐵', '🙈', '🙉', '🙊', '🐒',
      '🐔', '🐧', '🐦', '🐤', '🐣', '🦆', '🦅', '🦉', '🦇', '🐺',
      '🐴', '🦄', '🐝', '🪱', '🐛', '🦋', '🐌', '🐞', '🐜', '🦟',
    ],
    'Food': [
      '🍎', '🍐', '🍊', '🍋', '🍌', '🍉', '🍇', '🍓', '🫐', '🍈',
      '🍒', '🍑', '🥭', '🍍', '🥥', '🥝', '🍅', '🍆', '🥑', '🥦',
      '🌭', '🍔', '🍟', '🍕', '🌮', '🌯', '🥪', '🧆', '🥚', '🍳',
      '☕', '🍵', '🧃', '🥤', '🍶', '🍺', '🍻', '🥂', '🍷', '🍸',
    ],
    'Travel': [
      '🚗', '🚕', '🚙', '🚌', '🚎', '🏎️', '🚓', '🚑', '🚒', '🚐',
      '✈️', '🚀', '🛸', '🚁', '⛵', '🚢', '🏠', '🏢', '🏥', '🏫',
      '⛰️', '🏔️', '🌋', '🏕️', '🏖️', '🏜️', '🏝️', '🗾', '🌍', '🌎',
    ],
    'Objects': [
      '⌚', '📱', '💻', '⌨️', '🖥️', '🖨️', '🖱️', '💾', '💿', '📀',
      '📷', '📸', '📹', '🎥', '📽️', '🎬', '📺', '📻', '🎙️', '🎚️',
      '💡', '🔦', '🕯️', '📚', '📖', '✏️', '📝', '🔒', '🔑', '🗝️',
    ],
    'Symbols': [
      '✅', '❌', '⭕', '❗', '❓', '‼️', '⁉️', '💯', '🔥', '✨',
      '⭐', '🌟', '💫', '💥', '💢', '💤', '🕐', '⏰', '⏳', '📌',
      '🔔', '🎵', '🎶', '🏆', '🥇', '🥈', '🥉', '🎯', '🎮', '🎲',
    ],
  };

  /// Search emojis by keyword (matches category names).
  static List<String> search(String query) {
    if (query.isEmpty) return [];
    final lq = query.toLowerCase();
    final results = <String>[];
    for (final entry in categories.entries) {
      if (entry.key.toLowerCase().contains(lq)) {
        results.addAll(entry.value);
      }
    }
    return results;
  }

  /// Get all emojis as a flat list.
  static List<String> get allEmojis {
    return categories.values.expand((e) => e).toList();
  }

  /// Get category names.
  static List<String> get categoryNames => categories.keys.toList();
}
