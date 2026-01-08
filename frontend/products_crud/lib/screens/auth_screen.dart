// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'product_list_screen.dart';
import '../widgets/glass_card.dart';

class AuthScreen extends StatelessWidget {
  AuthScreen({super.key});

  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final otpCtrl = TextEditingController();

  InputDecoration glassInput(String hint, {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white.withOpacity(0.6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      suffixIcon: suffix,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final canSubmit = auth.canSubmit(
      email: emailCtrl.text,
      password: passCtrl.text,
      otp: otpCtrl.text,
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFFFFF), Color.fromARGB(255, 177, 177, 177)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  auth.mode == AuthMode.login
                      ? "Log In"
                      : auth.mode == AuthMode.register
                      ? "Register"
                      : auth.mode == AuthMode.forgot
                      ? "Forgot Password"
                      : "Reset Password",
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),

                // EMAIL
                TextField(
                  controller: emailCtrl,
                  onChanged: (_) => auth.notifyListeners(),
                  decoration: glassInput("Email"),
                ),

                // PASSWORD (login / register)
                if (auth.mode == AuthMode.login ||
                    auth.mode == AuthMode.register) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: passCtrl,
                    onChanged: (_) => auth.notifyListeners(),
                    obscureText: !auth.passwordVisible,
                    decoration: glassInput(
                      "Password",
                      suffix: IconButton(
                        icon: Icon(
                          auth.passwordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: auth.togglePasswordVisibility,
                      ),
                    ),
                  ),
                ],

                // RESET
                if (auth.mode == AuthMode.reset) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: otpCtrl,
                    onChanged: (_) => auth.notifyListeners(),
                    decoration: glassInput("OTP"),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: passCtrl,
                    onChanged: (_) => auth.notifyListeners(),
                    obscureText: !auth.passwordVisible,
                    decoration: glassInput(
                      "New Password",
                      suffix: IconButton(
                        icon: Icon(
                          auth.passwordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: auth.togglePasswordVisibility,
                      ),
                    ),
                  ),
                ],

                if (auth.error.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    auth.error,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],

                const SizedBox(height: 24),

                // BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          canSubmit ? Colors.black : Colors.grey[400],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    onPressed:
                        canSubmit
                            ? () async {
                              if (auth.mode == AuthMode.login) {
                                final success = await auth.login(
                                  emailCtrl.text,
                                  passCtrl.text,
                                );

                                if (success && context.mounted) {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ProductListScreen(),
                                    ),
                                  );
                                }
                              } else if (auth.mode == AuthMode.register) {
                                await auth.register(
                                  emailCtrl.text,
                                  passCtrl.text,
                                );
                              } else if (auth.mode == AuthMode.forgot) {
                                await auth.sendOtp(emailCtrl.text);
                              } else {
                                await auth.resetPassword(
                                  emailCtrl.text,
                                  otpCtrl.text,
                                  passCtrl.text,
                                );
                              }
                            }
                            : null,
                    child:
                        auth.loading
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : Text(
                              auth.mode == AuthMode.login
                                  ? "Login"
                                  : auth.mode == AuthMode.register
                                  ? "Register"
                                  : auth.mode == AuthMode.forgot
                                  ? "Send OTP"
                                  : "Reset Password",
                            ),
                  ),
                ),

                const SizedBox(height: 16),

                if (auth.mode == AuthMode.login) ...[
                  GestureDetector(
                    onTap: () => auth.switchMode(AuthMode.forgot),
                    child: const Text(
                      "Forgot Password?",
                      style: TextStyle(color: Color.fromARGB(255, 6, 39, 67)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => auth.switchMode(AuthMode.register),
                    child: const Text("Don't have any account? Register"),
                  ),
                ],

                if (auth.mode != AuthMode.login)
                  GestureDetector(
                    onTap: () => auth.switchMode(AuthMode.login),
                    child: const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text(
                        "Back to login",
                        style: TextStyle(decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
