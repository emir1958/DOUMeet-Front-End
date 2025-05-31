import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/io_client.dart';
import 'dart:io';
import 'package:dou_meet/services/user_service.dart';

class UserService {
  final String baseUrl = 'https://10.0.2.2:7171/api';
  final String defaultProfileImage =
      'https://10.0.2.2:7171/uploads/default_profile.jpg';

  // Token'ı kaydet
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwtToken', token);
    print('Token kaydedildi: $token');
  }

  // Token'ı al
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    print('Kayıtlı token: $token');
    return token;
  }

  // HTTP istemcisini oluştur
  Future<http.Client> _getHttpClient() async {
    final ioc = HttpClient()
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
    return IOClient(ioc);
  }

  // Mevcut kullanıcının profilini al
  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final token = await getToken();

      if (token == null) {
        print('Token bulunamadı hatası!');
        throw Exception('Token bulunamadı');
      }

      print('Token: $token');
      final url = '$baseUrl/Kullanici/GetProfile';
      print('API URL: $url');

      final client = await _getHttpClient();
      final response = await client.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Oturum süresi dolmuş');
      } else {
        throw Exception('Kullanıcı profili alınamadı: ${response.statusCode}');
      }
    } catch (e) {
      print('Hata: $e');
      throw Exception('Bir hata oluştu: $e');
    }
  }

  // Belirli bir kullanıcının profilini al
  Future<Map<String, dynamic>> getOtherUserProfile(int userId) async {
    try {
      print('=== getOtherUserProfile Başladı ===');
      print('Kullanıcı ID: $userId');

      final token = await getToken();
      print('Token alındı: ${token != null ? 'Evet' : 'Hayır'}');

      if (token == null) {
        print('Token bulunamadı hatası!');
        throw Exception('Token bulunamadı');
      }

      final url = '$baseUrl/Kullanici/getUserProfile/$userId';
      print('API URL: $url');

      final client = await _getHttpClient();
      final response = await client.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print('Ham API Yanıtı: $data');
        print('Profil Resmi URL: ${data['profileImageUrl']}');

        // Profil resmi URL'sini kontrol et
        String profileImageUrl = data['profileImageUrl'] ?? defaultProfileImage;
        print('İşlenmiş Profil Resmi URL: $profileImageUrl');

        final result = {
          'fullName': data['fullName'],
          'email': data['email'],
          'profileImageUrl': profileImageUrl,
          'id': data['id']
        };

        print('Dönüştürülmüş Sonuç: $result');
        return result;
      } else if (response.statusCode == 401) {
        print('401 Unauthorized hatası');
        throw Exception('Oturum süresi dolmuş');
      } else if (response.statusCode == 404) {
        print('404 Not Found hatası');
        throw Exception('Kullanıcı bulunamadı');
      } else {
        print('Beklenmeyen durum kodu: ${response.statusCode}');
        throw Exception('Kullanıcı profili alınamadı: ${response.statusCode}');
      }
    } catch (e) {
      print('=== Hata Detayları ===');
      print('Hata oluştu: $e');
      print('Hata tipi: ${e.runtimeType}');
      print('Stack trace: ${StackTrace.current}');
      throw Exception('Bir hata oluştu: $e');
    }
  }
}
