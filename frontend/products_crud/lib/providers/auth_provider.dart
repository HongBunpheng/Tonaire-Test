import 'package:flutter/material.dart';
import '../repositories/auth_repository.dart';
import '../services/api_service.dart';

enum AuthMode { login, register, forgot, reset }

class AuthProvider with ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  AuthMode mode = AuthMode.login;
  bool loading = false;
  String error = "";

  bool passwordVisible = false;

  void switchMode(AuthMode m) {
    mode = m;
    error = "";
    notifyListeners();
  }

  void togglePasswordVisibility() {
    passwordVisible = !passwordVisible;
    notifyListeners();
  }

  // ---------- VALIDATION ----------
  bool isValidEmail(String email) {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(email);
  }

  bool isValidPassword(String password) {
    return password.length >= 6;
  }

  bool canSubmit({
    required String email,
    required String password,
    String otp = "",
  }) {
    if (!isValidEmail(email)) return false;

    if (mode == AuthMode.login || mode == AuthMode.register) {
      return isValidPassword(password);
    }

    if (mode == AuthMode.reset) {
      return otp.isNotEmpty && isValidPassword(password);
    }

    if (mode == AuthMode.forgot) {
      return isValidEmail(email);
    }

    return false;
  }

  // ---------- ACTIONS ----------
  Future<bool> login(String email, String password) async {
    loading = true;
    error = "";
    notifyListeners();

    final ApiResponse res = await _repo.login(email, password);

    loading = false;
    if (!res.success) {
      error = res.error ?? "Login failed";
      notifyListeners();
      return false;
    }

    notifyListeners();
    return true;
  }

  Future<void> register(String email, String password) async {
    loading = true;
    error = "";
    notifyListeners();

    final res = await _repo.register(email, password);

    loading = false;
    if (!res.success) {
      error = res.error ?? "Register failed";
    } else {
      mode = AuthMode.login;
    }
    notifyListeners();
  }

  Future<void> sendOtp(String email) async {
    loading = true;
    error = "";
    notifyListeners();

    final res = await _repo.forgotPassword(email);

    loading = false;
    if (!res.success) {
      error = res.error ?? "Account not found";
    } else {
      mode = AuthMode.reset;
    }
    notifyListeners();
  }

  Future<void> resetPassword(String email, String otp, String password) async {
    loading = true;
    error = "";
    notifyListeners();

    final res = await _repo.resetPassword(email, otp, password);

    loading = false;
    if (!res.success) {
      error = res.error ?? "Invalid or expired OTP";
    } else {
      mode = AuthMode.login;
    }
    notifyListeners();
  }
}
