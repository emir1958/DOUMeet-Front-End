import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "https://10.0.2.2:7171"; // API Base URL

  // Kullanıcı bilgilerini getir
  Future<Map<String, dynamic>?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null) {
      throw Exception("Token bulunamadı. Lütfen tekrar giriş yapın.");
    }

    // HTTP GET isteği gönder
    final response = await http.get(
      Uri.parse('$baseUrl/api/Kullanici/getProfile'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    // Yanıtı logla
    // ignore: avoid_print
    print("API Response Status: ${response.statusCode}");
    // ignore: avoid_print
    print("API Response Body: ${response.body}");

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception("Yetkisiz erişim. Lütfen yeniden giriş yapın.");
    } else {
      throw Exception(
          "Kullanıcı bilgileri alınamadı: ${response.reasonPhrase}");
    }
  }

  // Logout metodu: Token'ı sil ve sunucuya bildirim gönder
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    // Backend'e çıkış işlemi bildirimi (isteğe bağlı)
    final token = prefs.getString('jwtToken');
    if (token != null) {
      try {
        final response = await http.post(
          Uri.parse('$baseUrl/api/Kullanici/logout'),
          headers: {
            'Authorization': 'Bearer $token',
          },
        );

        // Sunucudan gelen yanıtı kontrol et (isteğe bağlı)
        if (response.statusCode == 200) {
          // ignore: avoid_print
          print("Sunucuya çıkış bildirimi başarılı");
        } else {
          // ignore: avoid_print
          print("Sunucuya çıkış bildirimi başarısız");
        }
      } catch (e) {
        // ignore: avoid_print
        print("Sunucu çıkışı sırasında hata: $e");
      }
    }

    // Token'ı SharedPreferences'ten sil
    await prefs.remove('jwtToken'); // Token'ı sil

    // ignore: avoid_print
    print("Kullanıcı çıkışı yapıldı.");
  }
}
