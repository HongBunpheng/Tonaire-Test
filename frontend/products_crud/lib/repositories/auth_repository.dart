import '../services/api_service.dart';

class AuthRepository {
  Future<ApiResponse> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      return ApiResponse(status: 400, error: "Email and password are required");
    }

    final res = await ApiService.post("/auth/login", {
      "email": email,
      "password": password,
    });

    if (!res.success) {
      return ApiResponse(
        status: res.status,
        error: res.data?["message"] ?? "Login failed",
      );
    }

    return res;
  }

  Future<ApiResponse> register(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      return ApiResponse(status: 400, error: "Missing fields");
    }

    final res = await ApiService.post("/auth/signup", {
      "email": email,
      "password": password,
    });

    if (!res.success) {
      return ApiResponse(
        status: res.status,
        error: res.data?["message"] ?? "Register failed",
      );
    }

    return res;
  }

  Future<ApiResponse> forgotPassword(String email) {
    if (email.isEmpty) {
      return Future.value(ApiResponse(status: 400, error: "Email required"));
    }

    return ApiService.post("/auth/forgot-password", {"email": email});
  }

  Future<ApiResponse> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) {
    if (email.isEmpty || otp.isEmpty || newPassword.isEmpty) {
      return Future.value(ApiResponse(status: 400, error: "Missing fields"));
    }

    return ApiService.post("/auth/reset-password", {
      "email": email,
      "otp": otp,
      "new_password": newPassword,
    });
  }
}
