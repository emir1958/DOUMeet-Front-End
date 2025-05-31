import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class Message {
  final int aliciId;
  final int mesajId;
  final String mesajimiz;
  final DateTime gonderilenTarih;
  final int gondericiId;

  Message({
    required this.aliciId,
    required this.mesajId,
    required this.mesajimiz,
    required this.gonderilenTarih,
    required this.gondericiId,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      aliciId: json['aliciID'],
      mesajId: json['mesajID'],
      mesajimiz: json['mesajimiz'],
      gonderilenTarih: DateTime.parse(json['gonderilenTarih']),
      gondericiId: json['gondericiID'],
    );
  }
}

class MessageService {
  final String baseUrl = 'https://10.0.2.2:7171/api';

  Future<http.Client> _getHttpClient() async {
    final ioc = HttpClient()
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
    return IOClient(ioc);
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwtToken');
  }

  Future<List<Message>> getMessages() async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Token bulunamadı');
      }

      final prefs = await SharedPreferences.getInstance();
      final currentUserId = prefs.getInt('userId');
      print('Mevcut kullanıcı ID: $currentUserId');

      if (currentUserId == null) {
        throw Exception('Kullanıcı ID bulunamadı');
      }

      final client = await _getHttpClient();
      final response = await client.get(
        Uri.parse('$baseUrl/Sohbet/mesaj_listesi'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Mesaj listesi API yanıtı: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final messages = data.map((json) => Message.fromJson(json)).toList();

        // Mesajları filtrele
        final filteredMessages = messages.where((message) {
          final isRelevant = message.gondericiId == currentUserId ||
              message.aliciId == currentUserId;
          print(
              'Mesaj ID: ${message.mesajId}, Gönderici: ${message.gondericiId}, Alıcı: ${message.aliciId}, İlgili mi: $isRelevant');
          return isRelevant;
        }).toList();

        print('Filtrelenmiş mesaj sayısı: ${filteredMessages.length}');
        return filteredMessages;
      } else {
        throw Exception('Mesajlar alınamadı: ${response.statusCode}');
      }
    } catch (e) {
      print('Mesaj listesi alınırken hata: $e');
      throw Exception('Bir hata oluştu: $e');
    }
  }

  Future<void> sendMessage(int aliciId, String message) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Token bulunamadı');
      }

      final client = await _getHttpClient();
      final response = await client.post(
        Uri.parse('$baseUrl/Sohbet/mesaj_gonder'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'aliciID': aliciId,
          'mesajimiz': message,
        }),
      );

      if (response.statusCode != 201) {
        throw Exception('Mesaj gönderilemedi: ${response.statusCode}');
      }
    } catch (e) {
      print('Hata: $e');
      throw Exception('Bir hata oluştu: $e');
    }
  }
}
