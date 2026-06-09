/**
 * Developed by DinkAdink Team in collaboration with Innovation Center
 * 
 * DinkAdink Members:
 * 1. Getaneh Sintayehu
 * 2. Getaneh Desie
 * 3. Gedu Silamlak
 * 4. Gebre Maryam Difabaw
 * 5. Habtamu Belete
 */

import 'package:flutter/material.dart';
import '../services/database_helper.dart';

class SettingsProvider with ChangeNotifier {
  bool _isDarkMode = false;
  bool _isSoundOn = true;
  bool _isSatelliteView = true; 
  bool _isAdminLoggedIn = false;
  Locale _locale = const Locale('en');
  
  String _adminUsername = "admin"; 
  String _adminPassword = "admin123"; 

  bool get isDarkMode => _isDarkMode;
  bool get isSoundOn => _isSoundOn;
  bool get isSatelliteView => _isSatelliteView;
  bool get isAdminLoggedIn => _isAdminLoggedIn;
  Locale get locale => _locale;
  
  String get adminUsername => _adminUsername;
  String get adminPassword => _adminPassword;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final db = DatabaseHelper();
    
    final darkMode = await db.getSetting('isDarkMode');
    if (darkMode != null) _isDarkMode = darkMode == 'true';
    
    final soundOn = await db.getSetting('isSoundOn');
    if (soundOn != null) _isSoundOn = soundOn == 'true';
    
    final satelliteView = await db.getSetting('isSatelliteView');
    if (satelliteView != null) _isSatelliteView = satelliteView == 'true';
    
    final lang = await db.getSetting('languageCode');
    if (lang != null) _locale = Locale(lang);

    final u = await db.getSetting('adminUsername');
    if (u != null) _adminUsername = u;

    final p = await db.getSetting('adminPassword');
    if (p != null) _adminPassword = p;

    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    await DatabaseHelper().saveSetting('isDarkMode', _isDarkMode.toString());
  }

  Future<void> toggleSound() async {
    _isSoundOn = !_isSoundOn;
    notifyListeners();
    await DatabaseHelper().saveSetting('isSoundOn', _isSoundOn.toString());
  }

  Future<void> toggleMapView() async {
    _isSatelliteView = !_isSatelliteView;
    notifyListeners();
    await DatabaseHelper().saveSetting('isSatelliteView', _isSatelliteView.toString());
  }

  Future<void> setLanguage(String languageCode) async {
    _locale = Locale(languageCode);
    notifyListeners();
    await DatabaseHelper().saveSetting('languageCode', languageCode);
  }

  void loginAdmin() {
    _isAdminLoggedIn = true;
    notifyListeners();
  }

  void logoutAdmin() {
    _isAdminLoggedIn = false;
    notifyListeners();
  }

  Future<void> updateAdminCredentials(String newUsername, String newPassword) async {
    _adminUsername = newUsername;
    _adminPassword = newPassword;
    notifyListeners();
    await DatabaseHelper().saveSetting('adminUsername', newUsername);
    await DatabaseHelper().saveSetting('adminPassword', newPassword);
  }

  String translate(String en, String am) {
    return _locale.languageCode == 'en' ? en : am;
  }
}
