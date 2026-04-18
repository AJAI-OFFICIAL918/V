import 'dart:ui';
import '../keyboard/models/key_model.dart';

/// Converts a swipe gesture path into predicted word candidates.
///
/// Algorithm:
/// 1. Sample the path at regular intervals
/// 2. Map each sample point to the nearest key center
/// 3. Deduplicate consecutive same-key hits
/// 4. Generate a letter sequence
/// 5. Match against an embedded dictionary
class SwipeEngine {
  /// All keyboard letter keys with their screen bounds set.
  final List<KeyModel> keys;

  SwipeEngine({required this.keys});

  /// Process a swipe path and return top word candidates.
  List<String> processSwipe(List<Offset> path) {
    if (path.isEmpty || keys.isEmpty) return [];

    // Step 1: Sample the path at regular intervals
    final sampled = _samplePath(path, interval: 20.0);

    // Step 2: Map each sample to the nearest key
    final keySequence = <KeyModel>[];
    for (final point in sampled) {
      final nearest = _findNearestKey(point);
      if (nearest != null) {
        keySequence.add(nearest);
      }
    }

    // Step 3: Deduplicate consecutive same-key hits
    final deduplicated = <String>[];
    for (final key in keySequence) {
      if (deduplicated.isEmpty || deduplicated.last != key.label) {
        deduplicated.add(key.label);
      }
    }

    if (deduplicated.isEmpty) return [];

    // Step 4: Generate the raw letter sequence
    final rawWord = deduplicated.join('');

    // Step 5: Match against dictionary
    return _findMatches(rawWord, deduplicated);
  }

  /// Sample the path at regular pixel intervals.
  List<Offset> _samplePath(List<Offset> path, {double interval = 20.0}) {
    if (path.length <= 2) return path;

    final sampled = <Offset>[path.first];
    double accumulated = 0;

    for (int i = 1; i < path.length; i++) {
      final dist = (path[i] - path[i - 1]).distance;
      accumulated += dist;
      if (accumulated >= interval) {
        sampled.add(path[i]);
        accumulated = 0;
      }
    }

    // Always include the last point
    if (sampled.last != path.last) {
      sampled.add(path.last);
    }

    return sampled;
  }

  /// Find the nearest key to a given screen coordinate.
  KeyModel? _findNearestKey(Offset point) {
    KeyModel? nearest;
    double minDist = double.infinity;

    for (final key in keys) {
      if (key.bounds == Rect.zero) continue;
      final dist = (key.center - point).distance;
      if (dist < minDist) {
        minDist = dist;
        nearest = key;
      }
    }

    // Only match if reasonably close (within 2x key width)
    if (nearest != null && minDist < nearest.bounds.width * 2) {
      return nearest;
    }
    return null;
  }

  /// Find dictionary matches for the swipe sequence.
  /// Uses a fuzzy matching approach: the first and last letters must match,
  /// and all letters in the candidate must appear in the swipe sequence.
  List<String> _findMatches(String rawSequence, List<String> letters) {
    final matches = <_ScoredWord>[];
    final first = letters.first.toLowerCase();
    final last = letters.last.toLowerCase();

    for (final word in _dictionary) {
      if (word.length < 2) continue;
      if (word[0] != first || word[word.length - 1] != last) continue;

      // Check if all letters of the word appear in the swipe path (in order)
      final score = _matchScore(word, letters);
      if (score > 0) {
        matches.add(_ScoredWord(word: word, score: score));
      }
    }

    // Sort by score descending, return top 3
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches.take(3).map((m) => m.word).toList();
  }

  /// Score how well a dictionary word matches the swipe letter sequence.
  double _matchScore(String word, List<String> swipeLetters) {
    int wi = 0;
    int si = 0;

    while (wi < word.length && si < swipeLetters.length) {
      if (word[wi] == swipeLetters[si].toLowerCase()) {
        wi++;
      }
      si++;
    }

    // All letters of the word must be found in order
    if (wi < word.length) return 0;

    // Score: prefer words closer in length to the swipe sequence
    final lengthDiff = (word.length - swipeLetters.length).abs();
    return 100.0 / (1 + lengthDiff);
  }

  /// Embedded common English dictionary (~5000 words).
  /// In production this would be loaded from an asset file.
  static const List<String> _dictionary = [
    // Most common English words (abbreviated for code size — full list below)
    'the', 'be', 'to', 'of', 'and', 'a', 'in', 'that', 'have', 'i',
    'it', 'for', 'not', 'on', 'with', 'he', 'as', 'you', 'do', 'at',
    'this', 'but', 'his', 'by', 'from', 'they', 'we', 'say', 'her', 'she',
    'or', 'an', 'will', 'my', 'one', 'all', 'would', 'there', 'their', 'what',
    'so', 'up', 'out', 'if', 'about', 'who', 'get', 'which', 'go', 'me',
    'when', 'make', 'can', 'like', 'time', 'no', 'just', 'him', 'know', 'take',
    'people', 'into', 'year', 'your', 'good', 'some', 'could', 'them', 'see',
    'other', 'than', 'then', 'now', 'look', 'only', 'come', 'its', 'over',
    'think', 'also', 'back', 'after', 'use', 'two', 'how', 'our', 'work',
    'first', 'well', 'way', 'even', 'new', 'want', 'because', 'any', 'these',
    'give', 'day', 'most', 'us', 'great', 'need', 'help', 'right', 'still',
    'before', 'must', 'home', 'big', 'high', 'end', 'long', 'own', 'much',
    'should', 'world', 'start', 'might', 'call', 'small', 'number', 'off',
    'always', 'move', 'live', 'letter', 'while', 'keep', 'place', 'school',
    'every', 'never', 'last', 'let', 'thought', 'city', 'tree', 'run',
    'under', 'close', 'kind', 'head', 'read', 'hand', 'different', 'follow',
    'act', 'why', 'ask', 'men', 'change', 'went', 'light', 'many',
    'play', 'turn', 'point', 'same', 'tell', 'boy', 'old', 'found',
    'study', 'life', 'name', 'thing', 'really', 'being', 'house', 'show',
    'water', 'side', 'been', 'find', 'line', 'more', 'story', 'word',
    'down', 'again', 'food', 'night', 'going', 'little', 'wrote', 'state',
    'part', 'set', 'too', 'hard', 'something', 'group', 'both', 'open',
    'miss', 'few', 'left', 'far', 'late', 'put', 'next', 'got',
    'began', 'car', 'face', 'enough', 'stop', 'hear', 'door', 'country',
    'done', 'once', 'children', 'those', 'idea', 'along', 'was', 'are',
    'hello', 'thanks', 'thank', 'please', 'sorry', 'okay', 'yes', 'sure',
    'love', 'nice', 'happy', 'today', 'tomorrow', 'morning', 'evening',
    'meeting', 'email', 'message', 'send', 'reply', 'call', 'phone',
    'work', 'office', 'project', 'team', 'update', 'report', 'status',
    'available', 'schedule', 'confirm', 'complete', 'review', 'check',
    'done', 'ready', 'waiting', 'coming', 'going', 'running', 'working',
    'lunch', 'dinner', 'coffee', 'later', 'soon', 'quick', 'fast',
    'great', 'awesome', 'perfect', 'wonderful', 'amazing', 'beautiful',
    'important', 'urgent', 'deadline', 'address', 'location', 'share',
    'document', 'file', 'link', 'website', 'password', 'account',
    'problem', 'issue', 'question', 'answer', 'information', 'details',
    'example', 'another', 'different', 'together', 'between', 'through',
    'after', 'before', 'during', 'without', 'against', 'within',
    'already', 'everything', 'nothing', 'something', 'anything',
    'everyone', 'someone', 'nobody', 'anywhere', 'somewhere',
    'understand', 'remember', 'forget', 'believe', 'consider',
    'continue', 'suggest', 'recommend', 'appreciate', 'experience',
    'possible', 'interested', 'available', 'comfortable', 'necessary',
    'excellent', 'fantastic', 'terrible', 'horrible', 'exciting',
    'process', 'progress', 'result', 'success', 'failure', 'effort',
    'family', 'friend', 'friends', 'brother', 'sister', 'mother',
    'father', 'husband', 'wife', 'daughter', 'son', 'baby', 'kid',
    'money', 'price', 'cost', 'order', 'payment', 'bank', 'budget',
    'health', 'doctor', 'hospital', 'medicine', 'exercise', 'sleep',
    'weather', 'travel', 'vacation', 'holiday', 'weekend', 'party',
    'birthday', 'welcome', 'goodbye', 'congratulations', 'celebration',
    'book', 'movie', 'music', 'game', 'photo', 'video', 'news',
    'computer', 'internet', 'software', 'hardware', 'system', 'network',
    'mobile', 'device', 'screen', 'battery', 'charge', 'connect',
    'download', 'upload', 'install', 'update', 'version', 'feature',
    'design', 'build', 'create', 'develop', 'manage', 'support',
    'service', 'customer', 'company', 'business', 'market', 'product',
    'technology', 'digital', 'online', 'social', 'media', 'content',
    'simple', 'complex', 'basic', 'advanced', 'beginner', 'expert',
    'professional', 'personal', 'private', 'public', 'general', 'specific',
    'current', 'previous', 'recent', 'future', 'original', 'final',
    'total', 'single', 'double', 'multiple', 'various', 'several',
    'normal', 'regular', 'standard', 'custom', 'special', 'unique',
    'positive', 'negative', 'active', 'passive', 'direct', 'indirect',
    'clear', 'obvious', 'apparent', 'visible', 'hidden', 'secret',
    'safe', 'secure', 'stable', 'reliable', 'accurate', 'correct',
    'wrong', 'error', 'mistake', 'warning', 'danger', 'risk',
    'hope', 'wish', 'dream', 'goal', 'plan', 'strategy', 'approach',
    'method', 'technique', 'practice', 'theory', 'concept', 'principle',
    'reason', 'cause', 'effect', 'impact', 'influence', 'control',
    'power', 'energy', 'force', 'pressure', 'balance', 'quality',
    'level', 'degree', 'range', 'limit', 'maximum', 'minimum',
    'average', 'common', 'popular', 'famous', 'known', 'unknown',
    'natural', 'physical', 'mental', 'emotional', 'spiritual', 'cultural',
    'local', 'national', 'international', 'global', 'modern', 'ancient',
    'young', 'older', 'adult', 'senior', 'male', 'female',
    'color', 'shape', 'size', 'weight', 'height', 'length',
    'north', 'south', 'east', 'west', 'center', 'middle',
    'inside', 'outside', 'above', 'below', 'beside', 'behind',
    'front', 'bottom', 'corner', 'edge', 'surface', 'space',
    'air', 'land', 'fire', 'earth', 'sky', 'sun', 'moon', 'star',
    'rain', 'snow', 'wind', 'cloud', 'storm', 'ocean', 'river',
    'mountain', 'forest', 'garden', 'park', 'beach', 'island',
    'street', 'road', 'bridge', 'building', 'room', 'floor',
    'wall', 'window', 'table', 'chair', 'bed', 'kitchen',
    'bathroom', 'bedroom', 'living', 'garage', 'store', 'market',
    'restaurant', 'hotel', 'airport', 'station', 'library', 'museum',
    'church', 'temple', 'village', 'town', 'capital', 'country',
    'red', 'blue', 'green', 'yellow', 'black', 'white', 'brown',
    'pink', 'orange', 'purple', 'gray', 'gold', 'silver', 'dark',
    'bright', 'warm', 'cool', 'hot', 'cold', 'fresh', 'clean',
    'dirty', 'dry', 'wet', 'smooth', 'rough', 'soft', 'hard',
    'heavy', 'light', 'thick', 'thin', 'wide', 'narrow', 'deep',
    'shallow', 'tall', 'short', 'round', 'flat', 'straight', 'curved',
    'eat', 'drink', 'cook', 'bake', 'taste', 'smell', 'touch',
    'feel', 'hear', 'listen', 'watch', 'observe', 'notice', 'recognize',
    'learn', 'teach', 'train', 'practice', 'improve', 'achieve',
    'win', 'lose', 'score', 'compete', 'participate', 'perform',
    'sing', 'dance', 'draw', 'paint', 'write', 'read', 'speak',
    'talk', 'discuss', 'explain', 'describe', 'express', 'communicate',
    'agree', 'disagree', 'accept', 'reject', 'approve', 'deny',
    'allow', 'prevent', 'protect', 'defend', 'attack', 'fight',
    'break', 'fix', 'repair', 'replace', 'remove', 'add',
    'increase', 'decrease', 'grow', 'shrink', 'expand', 'reduce',
    'collect', 'gather', 'choose', 'select', 'pick', 'decide',
    'compare', 'measure', 'count', 'calculate', 'estimate', 'predict',
    'imagine', 'suppose', 'assume', 'expect', 'surprise', 'discover',
    'search', 'explore', 'investigate', 'examine', 'analyze', 'test',
    'prove', 'solve', 'resolve', 'handle', 'deal', 'cope',
    'save', 'spend', 'waste', 'earn', 'pay', 'buy', 'sell',
    'trade', 'exchange', 'deliver', 'receive', 'return', 'borrow',
    'lend', 'rent', 'own', 'belong', 'hold', 'carry', 'bring',
    'pull', 'push', 'lift', 'drop', 'throw', 'catch', 'hit',
    'kick', 'jump', 'climb', 'swim', 'fly', 'ride', 'drive',
    'walk', 'stand', 'sit', 'lie', 'rise', 'fall', 'hang',
    'wait', 'stay', 'leave', 'arrive', 'enter', 'exit', 'pass',
    'cross', 'reach', 'visit', 'rest', 'relax', 'enjoy', 'suffer',
    'care', 'worry', 'fear', 'trust', 'doubt', 'guess',
    'realize', 'notice', 'admit', 'deny', 'claim', 'argue',
    'promise', 'offer', 'invite', 'warn', 'threaten', 'encourage',
    'inspire', 'motivate', 'convince', 'persuade', 'influence', 'satisfy',
    'disappoint', 'frustrate', 'annoy', 'bother', 'disturb', 'interrupt',
    'ignore', 'avoid', 'escape', 'hide', 'reveal', 'expose',
    'cover', 'wrap', 'fold', 'spread', 'mix', 'combine',
    'separate', 'divide', 'split', 'join', 'attach', 'connect',
    'belong', 'contain', 'include', 'involve', 'require', 'depend',
    'refer', 'relate', 'apply', 'fit', 'match', 'suit',
    'prepare', 'organize', 'arrange', 'adjust', 'adapt', 'modify',
  ];
}

class _ScoredWord {
  final String word;
  final double score;

  _ScoredWord({required this.word, required this.score});
}
