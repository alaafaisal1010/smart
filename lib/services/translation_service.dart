class TranslationService {
  Future<String> translate(String text, String targetLang) async {
    await Future.delayed(const Duration(seconds: 1));
    return 'ترجمة "$text" إلى $targetLang';
  }
}
