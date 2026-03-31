import 'dart:convert';

class PdfTextSanitizer {
  PdfTextSanitizer._();

  static final RegExp _arabicChars = RegExp(r'[\u0600-\u06FF]');
  static final RegExp _mojibakeHints = RegExp(
    '[\\u00D8\\u00D9\\u00DA\\u00DB\\u00C2\\u00C3]',
  );

  static String sanitize(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    final repaired = _repairUtf8Mojibake(trimmed);
    return _pickBetterCandidate(trimmed, repaired);
  }

  static String _repairUtf8Mojibake(String text) {
    try {
      final bytes = text.codeUnits
          .where((unit) => unit >= 0 && unit <= 255)
          .toList(growable: false);

      if (bytes.length != text.length) {
        return text;
      }

      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return text;
    }
  }

  static String _pickBetterCandidate(String original, String repaired) {
    final originalScore = _score(original);
    final repairedScore = _score(repaired);

    if (repairedScore > originalScore) {
      return repaired;
    }

    return original;
  }

  static int _score(String text) {
    final arabicCount = _arabicChars.allMatches(text).length;
    final mojibakePenalty = _mojibakeHints.allMatches(text).length * 2;
    final replacementPenalty = '\uFFFD'.allMatches(text).length * 3;
    return arabicCount - mojibakePenalty - replacementPenalty;
  }
}
