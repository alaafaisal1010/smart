import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  String _username = '';
  String _currentLanguage = 'ar';

  String get username => _username;
  String get currentLanguage => _currentLanguage;

  /// تحميل بيانات المستخدم عند بداية التشغيل
  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    _username = prefs.getString('username') ?? '';
    notifyListeners();
  }

  /// حفظ بيانات المستخدم
  Future<void> saveUser(String name) async {
    _username = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', _username);
    notifyListeners();
  }

  /// تحميل اللغة
  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('language') ?? 'ar';
    notifyListeners();
  }

  /// تغيير اللغة وحفظها
  Future<void> changeLanguage(String langCode) async {
    _currentLanguage = langCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', _currentLanguage);
    notifyListeners();
  }

  void setLanguage(String value) {}

  Future<void> logout() async {}
}
