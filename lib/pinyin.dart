import 'pinyin_data.dart';

enum PinyinFormat {
  /// 不带声调: ni hao
  withoutTone,
  /// 带声调符号: nǐ hǎo
  withToneMark,
  /// 带声调数字: ni3 hao3
  withToneNumber,
}

class PinyinHelper {
  /// 将中文汉字转为拼音
  ///
  /// [input] 输入的中文字符串
  /// [separator] 拼音之间的分隔符，默认空格
  /// [format] 输出格式
  static String convert(
    String input, {
    String separator = ' ',
    PinyinFormat format = PinyinFormat.withToneMark,
  }) {
    final buffer = StringBuffer();
    final runes = input.runes.toList();

    for (int i = 0; i < runes.length; i++) {
      final char = String.fromCharCode(runes[i]);
      final pinyin = _lookup(char);

      if (pinyin != null) {
        if (buffer.isNotEmpty) buffer.write(separator);
        buffer.write(_formatPinyin(pinyin, format));
      } else {
        // 非汉字原样输出
        if (buffer.isNotEmpty && char.trim().isNotEmpty) {
          buffer.write(separator);
        }
        if (char.trim().isNotEmpty) {
          buffer.write(char);
        }
      }
    }

    return buffer.toString();
  }

  static String? _lookup(String char) {
    final code = char.runes.first;
    // CJK统一表意文字: U+4E00 - U+9FFF
    if (code < 0x4E00 || code > 0x9FFF) return null;
    return pinyinMap[char];
  }

  static String _formatPinyin(String raw, PinyinFormat format) {
    // raw格式: "zhong1" → 拼音+声调数字
    final match = RegExp(r'^([a-zA-ZüÜ]+)([1-5])$').firstMatch(raw);
    if (match == null) return raw;

    final base = match.group(1)!.toLowerCase();
    final tone = int.parse(match.group(2)!);

    switch (format) {
      case PinyinFormat.withoutTone:
        return base;
      case PinyinFormat.withToneNumber:
        return base + tone.toString();
      case PinyinFormat.withToneMark:
        return _applyToneMark(base, tone);
    }
  }

  static String _applyToneMark(String base, int tone) {
    if (tone == 5) return base;

    // 声调标记规则: 按 a e i o u ü 的优先级放置声调
    // 优先标在 a 上，其次 e，再次 o，然后 a e i o u ü 中最靠后出现者
    const toneMarks = {
      'a': {1: 'ā', 2: 'á', 3: 'ǎ', 4: 'à'},
      'e': {1: 'ē', 2: 'é', 3: 'ě', 4: 'è'},
      'i': {1: 'ī', 2: 'í', 3: 'ǐ', 4: 'ì'},
      'o': {1: 'ō', 2: 'ó', 3: 'ǒ', 4: 'ò'},
      'u': {1: 'ū', 2: 'ú', 3: 'ǔ', 4: 'ù'},
      'ü': {1: 'ǖ', 2: 'ǘ', 3: 'ǚ', 4: 'ǜ'},
    };

    // 优先: a 或 e
    for (final v in ['a', 'e']) {
      final idx = base.indexOf(v);
      if (idx >= 0) {
        return base.substring(0, idx) +
            toneMarks[v]![tone]! +
            base.substring(idx + 1);
      }
    }

    // 其次: ou 中的 o
    final ouIdx = base.indexOf('ou');
    if (ouIdx >= 0) {
      return base.substring(0, ouIdx) +
          toneMarks['o']![tone]! +
          base.substring(ouIdx + 1);
    }

    // 最后: 最后一个元音
    const vowels = ['a', 'e', 'i', 'o', 'u', 'ü'];
    for (int i = base.length - 1; i >= 0; i--) {
      final c = base[i];
      if (vowels.contains(c)) {
        return base.substring(0, i) +
            toneMarks[c]![tone]! +
            base.substring(i + 1);
      }
    }

    return base;
  }
}
