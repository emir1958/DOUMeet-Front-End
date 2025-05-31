import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
 
class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});
 
  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}
 
class _ForgotPasswordState extends State<ForgotPassword> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
 
  bool _isCodeSent = false;
  bool _isCodeVerified = false;
 
  Future<void> _sendResetCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showPopup("Hata", "Lütfen mail adresinizi girin", false);
      return;
    }
 
    try {
      final response = await http.post(
        Uri.parse("https://10.0.2.2:7171/api/Kullanici/sifremiUnuttum"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
 
      if (response.statusCode == 200) {
        setState(() {
          _isCodeSent = true;
        });
        _showPopup("Başarılı", "Kod e-postanıza gönderildi", true);
      } else {
        _showPopup("Hata", "Geçersiz mail adresi veya sistem hatası", false);
      }
    } catch (e) {
      _showPopup("Hata", "Bir hata oluştu: $e", false);
    }
  }
 
  Future<void> _verifyCode() async {
    final code = _codeController.text.trim();
 
    if (code.isEmpty) {
      _showPopup("Hata", "Lütfen kodu girin", false);
      return;
    }
 
    // Kod doğrulama için API çağrısı:
    final response = await http.post(
      Uri.parse("https://10.0.2.2:7171/api/Kullanici/kodDogrula"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': _emailController.text.trim(),
        'code': code,
      }),
    );
 
    if (response.statusCode == 200) {
      setState(() {
        _isCodeVerified = true;
      });
      _showPopup("Doğrulandı", "Kod doğru, şimdi şifrenizi girin.", true);
    } else {
      _showPopup("Hata", "Kod hatalı", false);
    }
  }
 
  Future<void> _resetPassword() async {
    final newPassword = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    final code = _codeController.text.trim();
    final email = _emailController.text.trim();
 
    if (newPassword.length < 8) {
      _showPopup("Hata", "Şifre en az 8 karakter olmalı", false);
      return;
    }
 
    if (newPassword != confirmPassword) {
      _showPopup("Hata", "Şifreler uyuşmuyor", false);
      return;
    }
 
    final response = await http.post(
      Uri.parse("https://10.0.2.2:7171/api/Kullanici/sifreSifirla"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'code': code,
        'newPassword': newPassword,
      }),
    );
 
    final responseBody = jsonDecode(response.body);
 
    if (response.statusCode == 200) {
      _showPopup("Başarılı", "Şifreniz değiştirildi.", true);
 
      Future.delayed(const Duration(seconds: 2), () {
        Get.offAllNamed('/login');
      });
    } else {
      _showPopup(
          "Hata", responseBody["Message"] ?? "Şifre güncellenemedi", false);
    }
  }
 
  Widget _buildEmailField() {
    return TextField(
      controller: _emailController,
      decoration: InputDecoration(
        labelText: "Okul Mail Adresiniz",
        hintText: "Okul Mail Adresiniz",
        suffixText: "@dogus.edu.tr",
        hintStyle: const TextStyle(color: Colors.grey),
        labelStyle: const TextStyle(color: Colors.black),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE73232)),
        ),
      ),
    );
  }
 
  bool _isPasswordVisible = false;
  final TextEditingController _passwordController = TextEditingController();
 
  Widget _buildPasswordField() {
    return TextField(
      controller: _passwordController,
      obscureText: !_isPasswordVisible,
      decoration: InputDecoration(
        labelText: "Şifre",
        hintText: "Şifre",
        labelStyle: const TextStyle(color: Colors.black),
        hintStyle: const TextStyle(color: Colors.grey),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
          ),
          onPressed: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible;
            });
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE73232)),
        ),
      ),
    );
  }
 
  Widget _buildConfirmPasswordField() {
    return TextField(
      controller: _confirmPasswordController,
      obscureText: !_isPasswordVisible,
      decoration: InputDecoration(
        labelText: "Şifre Tekrar",
        hintText: "Şifrenizi tekrar girin",
        labelStyle: const TextStyle(color: Colors.black),
        hintStyle: const TextStyle(color: Colors.grey),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
          ),
          onPressed: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible;
            });
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE73232)),
        ),
      ),
    );
  }
 
  void _showPopup(String title, String message, bool isSuccess) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: isSuccess ? Colors.green : Colors.red,
          contentPadding: const EdgeInsets.all(16),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isSuccess
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE73232),
        elevation: 0,
        centerTitle: true,
        iconTheme:
            const IconThemeData(color: Colors.white), // Geri tuşunu beyaz yapar
        title: const Text(
          "Şifremi Unuttum",
          style: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Text(
                "Devam etmek için okul mail adresinizi girin.",
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _buildEmailField(),
              const SizedBox(height: 16),
              _buildActionButton("Kod Gönder", _sendResetCode),
              if (_isCodeSent) ...[
                const SizedBox(height: 24),
                _buildCodeField(),
                const SizedBox(height: 16),
                _buildActionButton("Kodu Doğrula", _verifyCode),
              ],
              if (_isCodeVerified) ...[
                const SizedBox(height: 24),
                _buildPasswordField(),
                const SizedBox(height: 16),
                _buildConfirmPasswordField(), // burayı ekle
                const SizedBox(height: 16),
                _buildActionButton("Şifreyi Değiştir", _resetPassword),
              ],
            ],
          ),
        ),
      ),
    );
  }
 
  Widget _buildActionButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE73232),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.white,
        ),
      ),
    );
  }
 
  Widget _buildCodeField() {
    return TextField(
      controller: _codeController,
      decoration: InputDecoration(
        labelText: "Gelen Kodu Girin",
        labelStyle: const TextStyle(color: Colors.black),
        hintText: "4 haneli doğrulama kodu",
        hintStyle: const TextStyle(color: Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFE73232)),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      keyboardType: TextInputType.number,
    );
  }
}
 