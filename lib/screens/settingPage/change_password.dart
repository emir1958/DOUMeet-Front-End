import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'api_service.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  ChangePasswordState createState() => ChangePasswordState();
}

class ChangePasswordState extends State<ChangePassword> {
  final ApiService _apiService = ApiService();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Şifre değiştirme fonksiyonu
  Future<void> _changePassword() async {
    try {
      // Form verilerini kontrol et
      if (_currentPasswordController.text.trim().isEmpty) {
        Get.snackbar("Hata", "Mevcut şifre alanı boş olamaz.",
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
        return;
      }

      if (_newPasswordController.text.trim().isEmpty) {
        Get.snackbar("Hata", "Yeni şifre alanı boş olamaz.",
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
        return;
      }

      if (_confirmPasswordController.text.trim().isEmpty) {
        Get.snackbar("Hata", "Şifre onayı alanı boş olamaz.",
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
        return;
      }

      if (_newPasswordController.text.trim() != _confirmPasswordController.text.trim()) {
        Get.snackbar("Hata", "Yeni şifre ve onayı eşleşmiyor.",
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
        return;
      }

      if (_newPasswordController.text.trim().length < 6) {
        Get.snackbar("Hata", "Yeni şifre en az 6 karakter olmalıdır.",
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
        return;
      }

      // Loading göster
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // API çağrısı yap
      await _apiService.changePassword(
        currentPassword: _currentPasswordController.text.trim(),
        newPassword: _newPasswordController.text.trim(),
        confirmPassword: _confirmPasswordController.text.trim(),
      );

      // Loading'i kapat
      Get.back();

      // Başarı mesajı göster
      Get.snackbar(
        'Başarılı',
        'Şifreniz başarıyla değiştirildi.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

      // Form alanlarını temizle
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      // Sayfayı kapat
      Navigator.pop(context);

    } catch (e) {
      // Loading'i kapat
      Get.back();

      // Hata mesajı göster
      Get.snackbar("Hata", e.toString(),
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Şifre Değiştir',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: const Color(0xFFE73232),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Get.toNamed(
                '/settings'); // Burada yönlendirme yapılacak sayfanın yolunu belirtin
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: screenHeight * 0.04),
            PasswordField(
              labelText: 'Mevcut Şifreniz',
              height: screenHeight * 0.07,
              fontSize: screenWidth * 0.04,
              controller: _currentPasswordController,
            ),
            SizedBox(height: screenHeight * 0.03),
            PasswordField(
              labelText: 'Yeni Şifreniz',
              height: screenHeight * 0.07,
              fontSize: screenWidth * 0.04,
              controller: _newPasswordController,
            ),
            SizedBox(height: screenHeight * 0.03),
            PasswordField(
              labelText: 'Yeni Şifrenizi Tekrar Giriniz',
              height: screenHeight * 0.07,
              fontSize: screenWidth * 0.04,
              controller: _confirmPasswordController,
            ),
            SizedBox(height: screenHeight * 0.04),
            ElevatedButton(
              onPressed: _changePassword,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.2,
                  vertical: screenHeight * 0.015,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                backgroundColor: const Color(0xFFE73232),
              ),
              child: Text(
                'Şifremi Değiştir',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.bold,
                  fontSize: screenWidth * 0.045,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



class PasswordField extends StatefulWidget {
  final String labelText;
  final double height;
  final double fontSize;
  final TextEditingController controller;

  const PasswordField({
    required this.labelText,
    required this.height,
    required this.fontSize,
    required this.controller,
    super.key,
  });

  @override
  // ignore: library_private_types_in_public_api
  _PasswordFieldState createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;

  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.labelText,
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: widget.fontSize,
          ),
        ),
        SizedBox(height: widget.height * 0.1),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscureText,
          cursorColor: Colors.black,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFFE73232)),
              borderRadius: BorderRadius.circular(10),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureText ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: _togglePasswordVisibility,
            ),
          ),
        ),
      ],
    );
  }
}
