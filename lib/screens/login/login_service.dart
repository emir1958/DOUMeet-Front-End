import 'dart:convert';
import 'package:http/io_client.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginService {
  static const String baseUrl = "https://10.0.2.2:7171"; // API Base URL

  static Future<http.Response> login(String email, String password) async {
    final HttpClient client = HttpClient()
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;

    final ioClient = IOClient(client);

    final response = await ioClient.post(
      Uri.parse('$baseUrl/api/Kullanici/login'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'Email': email,
        'Password': password,
      }),
    );

    // Yanıtı loglama
    // ignore: avoid_print
    print('Response status: ${response.statusCode}');
    // ignore: avoid_print
    print('Response body: ${response.body}');

    // Başarılı girişten sonra token'ı saklayın
    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);

      if (responseData.containsKey('token')) {
        final token = responseData['token'];
        final userId = responseData['userId']; // userId'yi al

        if (token != null && token is String) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('jwtToken', token);

          // userId'yi de kaydet
          if (userId != null) {
            await prefs.setInt('userId', userId);
            print('userId kaydedildi: $userId');
          } else {
            print('userId bulunamadı!');
          }
        } else {
          throw Exception("Geçersiz token alındı.");
        }
      } else {
        throw Exception("Yanıt içerisinde 'Token' alanı bulunamadı.");
      }
    } else if (response.statusCode == 401) {
      // Hata mesajını loglayın
      // ignore: avoid_print
      print('Unauthorized: ${response.body}');
    } else {
      // Diğer hatalar için loglama
      // ignore: avoid_print
      print('Hata: ${response.statusCode} - ${response.body}');
    }

    return response;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwtToken'); // Token'ı sil
  }
}
