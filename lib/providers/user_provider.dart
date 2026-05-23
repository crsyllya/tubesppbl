import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/db_helper.dart';
import '../services/shared_pref_service.dart';

class UserProvider extends ChangeNotifier {
  final _db   = DbHelper();
  final _pref = SharedPrefService();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  String get role => _currentUser?.role ?? '';

  bool isLoading = false;
  String? errorMessage;

  Future<void> tryAutoLogin() async {
    final loggedIn = await _pref.isLoggedIn;
    if (!loggedIn) return;
    final id = await _pref.userId;
    if (id == null) return;
    _currentUser = await _db.getUserById(id);
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final user = await _db.login(email.trim(), password.trim());
    isLoading = false;

    if (user == null) {
      errorMessage = 'Email atau password salah, atau akun telah diblokir.';
      notifyListeners();
      return false;
    }

    _currentUser = user;
    await _pref.saveSession(
      userId: user.id!,
      userName: user.name,
      userRole: user.role,
    );
    notifyListeners();
    return true;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String role = 'visitor',
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final exists = await _db.emailExists(email.trim());
    if (exists) {
      errorMessage = 'Email sudah terdaftar.';
      isLoading = false;
      notifyListeners();
      return false;
    }

    final user = UserModel(
      name: name.trim(),
      email: email.trim(),
      password: password,
      role: role,
    );

    final id = await _db.insertUser(user);
    final newUser = user.copyWith(id: id);
    _currentUser = newUser;

    await _pref.saveSession(
      userId: id,
      userName: newUser.name,
      userRole: newUser.role,
    );

    isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await _pref.clearSession();
    _currentUser = null;
    notifyListeners();
  }
}