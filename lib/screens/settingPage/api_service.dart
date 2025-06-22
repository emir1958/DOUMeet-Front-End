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
      Uri.parse('$baseUrl/api/Kullanici/getUserProfile'),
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
    // Kanaldan çık
  Future<Map<String, dynamic>> leaveChannel(int channelId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null) {
      throw Exception("Token bulunamadı. Lütfen tekrar giriş yapın.");
    }

    final url = '$baseUrl/api/Kanal/leave/$channelId';
    // ignore: avoid_print
    print("🚪 Leave Channel API URL: $url");

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    // ignore: avoid_print
    print("Leave Channel API Response Status: ${response.statusCode}");
    // ignore: avoid_print
    print("Leave Channel API Response Body: ${response.body}");

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception("Yetkisiz erişim. Lütfen yeniden giriş yapın.");
    } else if (response.statusCode == 404) {
      // Detaylı hata mesajı
      String errorMessage = "Bu kanala katılmadığınız için çıkamazsınız.";
      try {
        final errorBody = json.decode(response.body);
        if (errorBody['Message'] != null) {
          errorMessage = errorBody['Message'];
        }
      } catch (e) {
        // JSON parse edilemezse varsayılan mesaj
      }
      throw Exception(errorMessage);
    } else {
      // Diğer hatalar için detaylı mesaj
      String errorMessage = "Kanaldan çıkma işlemi başarısız";
      try {
        final errorBody = json.decode(response.body);
        if (errorBody['Message'] != null) {
          errorMessage = errorBody['Message'];
        }
      } catch (e) {
        errorMessage = "Kanaldan çıkma işlemi başarısız: ${response.reasonPhrase} (${response.statusCode})";
      }
      throw Exception(errorMessage);
    }
  }
    // Kanal detaylarını getir
  Future<Map<String, dynamic>> getChannelDetails(int channelId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null) {
      throw Exception("Token bulunamadı. Lütfen tekrar giriş yapın.");
    }

    final url = '$baseUrl/api/Kanal/getChannelDetails/$channelId';
    // ignore: avoid_print
    print("🌐 API URL: $url");
    // ignore: avoid_print
    print("🔑 Token: ${token.substring(0, 20)}...");

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    // ignore: avoid_print
    print("Channel Details API Response Status: ${response.statusCode}");
    // ignore: avoid_print
    print("Channel Details API Response Body: ${response.body}");

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception("Yetkisiz erişim. Lütfen yeniden giriş yapın.");
    } else if (response.statusCode == 403) {
      throw Exception("Bu kanalın bilgilerine erişim yetkiniz yok.");
    } else if (response.statusCode == 404) {
      throw Exception("Kanal bulunamadı.");
    } else {
      // Detaylı hata mesajı
      String errorMessage = "Kanal detayları alınamadı";
      try {
        final errorBody = json.decode(response.body);
        if (errorBody['Message'] != null) {
          errorMessage = errorBody['Message'];
        }
      } catch (e) {
        errorMessage = "Kanal detayları alınamadı: ${response.reasonPhrase} (${response.statusCode})";
      }
      throw Exception(errorMessage);
    }
  }
   
  // Kullanıcı profilini güncelle
  Future<Map<String, dynamic>?> updateUserProfile({
    required String fullName,
    required String department,
    required String className,
    String? description,
    String? email,
    String? profileImageUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null) {
      throw Exception("Token bulunamadı. Lütfen tekrar giriş yapın.");
    }

    // Güncellenecek veri yapısı - Kullanici modeline uygun
    final updateData = {
      'adSoyad': fullName,
      'bolum': department,
      'sinif': className,
      'aciklama': description ?? '',
      'email': email ?? '',
      'profilImageUrl': profileImageUrl ?? '',
    };

    // HTTP POST isteği gönder
    final response = await http.post(
      Uri.parse('$baseUrl/api/Kullanici/updateUserProfile'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode(updateData),
    );

    // Yanıtı logla
    // ignore: avoid_print
    print("Update API Response Status: ${response.statusCode}");
    // ignore: avoid_print
    print("Update API Response Body: ${response.body}");

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception("Yetkisiz erişim. Lütfen yeniden giriş yapın.");
    } else {
      // Detaylı hata mesajı
      String errorMessage = "Profil güncellenemedi";
      try {
        final errorBody = json.decode(response.body);
        if (errorBody['Message'] != null) {
          errorMessage = errorBody['Message'];
        }
      } catch (e) {
        errorMessage = "Profil güncellenemedi: ${response.reasonPhrase} (${response.statusCode})";
      }
      throw Exception(errorMessage);
    }
  }

  // Şifre değiştir
  Future<Map<String, dynamic>?> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null) {
      throw Exception("Token bulunamadı. Lütfen tekrar giriş yapın.");
    }

    // Şifre değiştirme veri yapısı
    final changePasswordData = {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
    };

    // HTTP POST isteği gönder
    final response = await http.post(
      Uri.parse('$baseUrl/api/Kullanici/sifreDegistir'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode(changePasswordData),
    );

    // Yanıtı logla
    // ignore: avoid_print
    print("Change Password API Response Status: ${response.statusCode}");
    // ignore: avoid_print
    print("Change Password API Response Body: ${response.body}");

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception("Yetkisiz erişim. Lütfen yeniden giriş yapın.");
    } else {
      // Detaylı hata mesajı yakalama
      String errorMessage = "Şifre değiştirilemedi";

      try {
        final errorBody = json.decode(response.body);

        // Backend'den gelen Message alanını kontrol et
        if (errorBody['Message'] != null) {
          errorMessage = errorBody['Message'];
        }
        // Model validation hatalarını kontrol et
        else if (errorBody['errors'] != null) {
          Map<String, dynamic> errors = errorBody['errors'];
          List<String> errorMessages = [];

          errors.forEach((field, messages) {
            if (messages is List) {
              for (String message in messages) {
                errorMessages.add(message);
              }
            }
          });

          if (errorMessages.isNotEmpty) {
            errorMessage = errorMessages.join('\n');
          }
        }
        // Genel hata mesajı varsa
        else if (errorBody['title'] != null) {
          errorMessage = errorBody['title'];
        }
      } catch (e) {
        // JSON parse edilemezse status code'a göre mesaj ver
        switch (response.statusCode) {
          case 400:
            errorMessage = "Geçersiz şifre bilgileri. Lütfen kontrol edin.";
            break;
          case 404:
            errorMessage = "Kullanıcı bulunamadı.";
            break;
          case 500:
            errorMessage = "Sunucu hatası. Lütfen daha sonra tekrar deneyin.";
            break;
          default:
            errorMessage = "Şifre değiştirilemedi: ${response.reasonPhrase} (${response.statusCode})";
        }
      }

      throw Exception(errorMessage);
    }
  }
  
    // Arkadaş sil
  static Future<bool> arkadasSil(int arkadasId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    if (token == null) return false;

    final response = await http.delete(
      Uri.parse('https://10.0.2.2:7171/api/Kullanici/arkadasSil?arkadasId=$arkadasId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    return response.statusCode == 200;
  }
}
