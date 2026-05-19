import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'pinyin.dart';

void main() {
  runApp(const PinyinApp());
}

class PinyinApp extends StatelessWidget {
  const PinyinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '汉字转拼音',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFE53935),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const PinyinPage(),
    );
  }
}

class PinyinPage extends StatefulWidget {
  const PinyinPage({super.key});

  @override
  State<PinyinPage> createState() => _PinyinPageState();
}

class _PinyinPageState extends State<PinyinPage> {
  final _controller = TextEditingController();
  String _result = '';
  bool _showTone = true;
  bool _multiline = false;

  void _convert() {
    final input = _controller.text.trim();
    if (input.isEmpty) {
      setState(() => _result = '');
      return;
    }

    final pinyin = PinyinHelper.convert(
      input,
      separator: ' ',
      format: _showTone
          ? PinyinFormat.withToneMark
          : PinyinFormat.withoutTone,
    );

    setState(() => _result = pinyin);
  }

  void _copyResult() {
    if (_result.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: _result));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('已复制到剪贴板'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _clear() {
    _controller.clear();
    setState(() => _result = '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('汉字转拼音'),
        centerTitle: true,
        actions: [
          if (_result.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.copy),
              tooltip: '复制结果',
              onPressed: _copyResult,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              maxLines: _multiline ? 5 : 3,
              minLines: 1,
              onChanged: (_) => _convert(),
              decoration: InputDecoration(
                labelText: '输入中文',
                hintText: '请输入要转换的汉字...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clear,
                      )
                    : null,
              ),
              autofocus: true,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('带声调'),
                        Switch(
                          value: _showTone,
                          onChanged: (v) {
                            setState(() => _showTone = v);
                            _convert();
                          },
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('多行输入'),
                        Switch(
                          value: _multiline,
                          onChanged: (v) {
                            setState(() => _multiline = v);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_result.isNotEmpty) ...[
              Row(
                children: [
                  Text(
                    '转换结果',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    '${_result.replaceAll(' ', '').length} 个字符',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme.outlineVariant,
                  ),
                ),
                child: SelectableText(
                  _result,
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.6,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _copyResult,
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('复制拼音'),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    Icon(
                      Icons.translate,
                      size: 64,
                      color: colorScheme.outlineVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '在上方输入汉字，自动转换为拼音',
                      style: TextStyle(
                        color: colorScheme.outline,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
