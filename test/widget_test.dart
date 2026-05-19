import 'package:pinyin_app/pinyin.dart';

void main() {
  print('测试1: 带声调');
  final r1 = PinyinHelper.convert('你好世界',
      separator: ' ', format: PinyinFormat.withToneMark);
  print('  输入: 你好世界');
  print('  输出: $r1');
  assert(r1 == 'nǐ hǎo shì jiè', '期望 nǐ hǎo shì jiè, 实际 $r1');

  print('测试2: 不带声调');
  final r2 = PinyinHelper.convert('中国',
      separator: '', format: PinyinFormat.withoutTone);
  print('  输入: 中国');
  print('  输出: $r2');
  assert(r2 == 'zhongguo', '期望 zhongguo, 实际 $r2');

  print('测试3: 声调数字');
  final r3 = PinyinHelper.convert('你好',
      separator: ' ', format: PinyinFormat.withToneNumber);
  print('  输入: 你好');
  print('  输出: $r3');
  assert(r3 == 'ni3 hao3', '期望 ni3 hao3, 实际 $r3');

  print('测试4: 混合文字');
  final r4 = PinyinHelper.convert('我爱Flutter',
      separator: ' ', format: PinyinFormat.withToneMark);
  print('  输入: 我爱Flutter');
  print('  输出: $r4');

  print('\n全部测试通过!');
}
