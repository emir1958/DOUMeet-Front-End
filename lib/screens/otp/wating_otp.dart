import 'dart:async';
import 'dart:convert'; // Add this import statement
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class OtpWaiting extends StatefulWidget {
  const OtpWaiting({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _OtpWaitingState createState() => _OtpWaitingState();
}

class _OtpWaitingState extends State<OtpWaiting> {
  Future<void> _resendOtp() async {
  try {
      String yeniEmail = "$_email@dogus.edu.tr";

    final response = await http.post(
      Uri.parse('https://10.0.2.2:7171/api/Kullanici/otp_tekrar_gonder'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },

      body: jsonEncode(<String, String>{
         'email': yeniEmail, 
         'OtpCode': '',
         // Gönderilecek e-posta adresi{"type":"https://tools.ietf.org/html/rfc9110#section-15.5.1","title":"One or more validation errors occurred.","status":400,"errors":{"OtpCode":["The OtpCode field is required."]},"traceId":"00-ae661ea6bdb6d355aff2b39b4732bf8c-b3da0085eff41330-00"}
      }),
    );

    if (response.statusCode == 200) {
      _showPopup('Başarılı!', 'Yeni OTP kodu e-postanıza gönderildi.', true);
    } else {
      print(yeniEmail);
      _showPopup('Hata!', 'OTP gönderilemedi. Lütfen tekrar deneyin.', false);
    }
  } catch (e) {
    _showPopup('Hata!', 'Bir hata oluştu: $e', false);
  }
}

  final List<TextEditingController> _controllers =
      List.generate(4, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (index) => FocusNode());

  late Timer _timer;
  int _remainingTime = 30;
  late String _email; // E-posta adresini saklamak için değişken

  @override
  void initState() {
    super.initState();
    _email = Get.arguments['email']; // E-posta adresini al
    _startCountdown();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        setState(() {
          _remainingTime--;
        });
      } else {
        _timer.cancel();
      }
    });
  }

  Future<void> _verifyOtp(String otpCode) async {
    final response = await http.post(
      Uri.parse('https://10.0.2.2:7171/api/Kullanici/verify_otp'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'email': _email, // Burada argument ile gelen e-posta adresini kullanın
        'otpCode': otpCode,
      }),
    );

    if (response.statusCode == 200) {
      _showPopup('Giriş Başarılı!', 'OTP doğrulaması başarılı.', true);
      await Future.delayed(const Duration(seconds: 2));
      Get.offNamed('/login');
    } else {
      _showPopup('Hatalı OTP!',
          'Hatalı OTP! Lütfen gönderilen kodu doğru şekilde girin.', false);
    }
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
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFE73232),
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(25),
            bottomRight: Radius.circular(25),
          ),
        ),
        title: const Center(
          child: Text(
            "OTP Doğrulaması",
            style: TextStyle(
              fontFamily: 'Roboto',
              fontWeight: FontWeight.bold,
              fontSize: 32,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.05,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: screenHeight * 0.03),
            const Center(
              child: Text(
                "Lütfen mail adresinize gönderilen 4 haneli doğrulama kodunu girin.",
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: screenHeight * 0.05),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _buildOtpFields(context, screenWidth, screenHeight),
            ),
            SizedBox(height: screenHeight * 0.03),
            _remainingTime > 0
                ? Text(
                    "Tekrar gönderilebilir: $_remainingTime saniye",
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  )
                : GestureDetector(
                    onTap: () async {
                      await _resendOtp(); // OTP kodunu yeniden gönder
                      setState(() {
                        _remainingTime = 30; // Süreyi sıfırla
                        _startCountdown();
                      });
                    },
                    child: const Text(
                      "Tekrar Gönder",
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.red,
                      ),
                    ),
                  ),
            SizedBox(height: screenHeight * 0.05),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final otpCode =
                      _controllers.map((controller) => controller.text).join();
                  _verifyOtp(otpCode); // Burada e-posta adresini kaldırdık
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE73232),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: EdgeInsets.symmetric(
                    vertical: screenHeight * 0.02,
                  ),
                ),
                child: const Text(
                  "Doğrulama",
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildOtpFields(
      BuildContext context, double screenWidth, double screenHeight) {
    return List.generate(4, (index) {
      return SizedBox(
        width: screenWidth * 0.15,
        height: screenHeight * 0.08,
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          textAlignVertical: TextAlignVertical.center,
          maxLength: 1,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: InputDecoration(
            counterText: "",
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.08),
              borderSide: const BorderSide(
                color: Color(0xFFE73232),
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.08),
              borderSide: const BorderSide(
                color: Color(0xFFE73232),
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.all(0),
          ),
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          onChanged: (value) {
            if (value.isNotEmpty) {
              if (index < 3) {
                FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
              } else {
                _focusNodes[index].unfocus();
              }
            } else if (value.isEmpty) {
              if (index > 0) {
                FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
              }
            }
          },
        ),
      );
    });
  }
}
