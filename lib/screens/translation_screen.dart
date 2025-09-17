import 'package:flutter/material.dart';
import 'package:translator/translator.dart';

class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  final TextEditingController _controller = TextEditingController();
  String _translationResult = '';
  bool _isTranslating = false;

  final GoogleTranslator _translator = GoogleTranslator();

  Future<void> _translateText() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isTranslating = true;
      _translationResult = '';
    });

    try {
      // إذا النص طويل يمكن تقسيمه هنا
      final translation = await _translator.translate(text, to: 'ar');
      setState(() {
        _translationResult = translation.text;
      });
    } catch (e) {
      setState(() {
        _translationResult = 'حدث خطأ أثناء الترجمة';
      });
    } finally {
      setState(() {
        _isTranslating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الترجمة'),
        backgroundColor: const Color(0xFF1565C0),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              decoration: const InputDecoration(
                hintText: 'اكتب النص هنا بالإنجليزية أو العربية',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.translate),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isTranslating ? null : _translateText,
                icon: const Icon(Icons.send),
                label: Text(_isTranslating ? 'جارٍ الترجمة...' : 'ترجمة'),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  _translationResult,
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
