import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:pin_code_fields/pin_code_fields.dart';

class VerifyCode extends StatefulWidget {
  const VerifyCode({super.key});

  @override
  State<VerifyCode> createState() => _VerifyCodeState();
}

class _VerifyCodeState extends State<VerifyCode> {
  String _code = "";
  int _resendTimer = 20;
  Timer? _timer;

  final TextEditingController _pinController = TextEditingController();
  late String email;

  @override
  void initState() {
    super.initState();
    email = Get.arguments['email'];
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendTimer = 20;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer == 0) {
        timer.cancel();
      } else {
        setState(() {
          _resendTimer--;
        });
      }
    });
  }

  Future<void> _verifyCode() async {
    if (_code.length != 4) {
      _showPopup("Hata", "Lütfen 4 haneli kodu girin", false);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("https://10.0.2.2:7171/api/Kullanici/kodDogrula"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'code': _code}),
      );

      if (response.statusCode == 200) {
        _showPopup("Başarılı", "Kod doğrulandı", true);
        Get.toNamed('/reset-password',
            arguments: {'email': email, 'code': _code});
      } else {
        final errorData = jsonDecode(response.body);
        _showPopup("Hata", errorData?['message'] ?? "Kod hatalı", false);
      }
    } catch (e) {
      _showPopup("Hata", "Bir hata oluştu: $e", false);
    }
  }

  Future<void> _resendCode() async {
    try {
      final response = await http.post(
        Uri.parse(
            "https://10.0.2.2:7171/api/Kullanici/sifreSifirlamaKoduTekrarGonder"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'code': '', 'newPassword': ''}),
      );

      if (response.statusCode == 200) {
        _showPopup("Başarılı", "Kod tekrar gönderildi", true);
        _startResendTimer();
      } else {
        final errorData = jsonDecode(response.body);
        _showPopup("Hata", errorData?['message'] ?? "Kod gönderilemedi", false);
      }
    } catch (e) {
      _showPopup("Hata", "Kod gönderme hatası: $e", false);
    }
  }

  void _showPopup(String title, String message, bool isSuccess) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE73232),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "OTP Doğrulaması",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              "Lütfen mail adresinize gönderilen 4 haneli doğrulama kodunu girin.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            PinCodeTextField(
              controller: _pinController,
              length: 4,
              keyboardType: TextInputType.number,
              obscureText: false,
              animationType: AnimationType.fade,
              autoFocus: true,
              pinTheme: PinTheme(
                shape: PinCodeFieldShape.circle,
                borderRadius: BorderRadius.circular(5),
                fieldHeight: 60,
                fieldWidth: 50,
                activeColor: Colors.red,
                inactiveColor: Colors.black54,
                selectedColor: Colors.redAccent,
              ),
              animationDuration: const Duration(milliseconds: 300),
              onChanged: (value) => _code = value,
              appContext: context,
            ),
            const SizedBox(height: 16),
            Text(
              _resendTimer > 0
                  ? "Tekrar gönderilebilir: $_resendTimer saniye"
                  : "",
              style: const TextStyle(color: Colors.grey),
            ),
            if (_resendTimer == 0)
              TextButton(
                onPressed: _resendCode,
                child: const Text(
                  "Tekrar Gönder",
                  style:
                      TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              )
            else
              const SizedBox(height: 48), // Buton yokken boşluk korunsun diye

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _verifyCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE73232),
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 60),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text(
                "Doğrulama",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
