import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefService {
  static final SharedPrefService _instance = SharedPrefService._internal();
  factory SharedPrefService() => _instance;
  SharedPrefService._internal();

  static const _isLoggedIn     = 'isLoggedIn';
  static const _userId         = 'userId';
  static const _userName       = 'userName';
  static const _userRole       = 'userRole';
  static const _lastOpenedPage = 'lastOpenedPage';

  Future<void> saveSession({
    required int userId,
    required String userName,
    required String userRole,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedIn, true);
    await prefs.setInt(_userId, userId);
    await prefs.setString(_userName, userName);
    await prefs.setString(_userRole, userRole);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<bool> get isLoggedIn async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedIn) ?? false;
  }

  Future<int?> get userId async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userId);
  }

  Future<String?> get userName async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userName);
  }

  Future<String?> get userRole async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRole);
  }

  Future<void> setLastOpenedPage(String page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastOpenedPage, page);
  }

  Future<String?> get lastOpenedPage async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastOpenedPage);
  }
}