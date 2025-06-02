import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class NotificationController extends GetxController {
  var notificationCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();

    // her 30 saniyede bir kontrol et
    Timer.periodic(Duration(seconds: 30), (_) => fetchNotifications());
  }

  Future<void> fetchNotifications() async {
    const String apiUrl =
        'https://10.0.2.2:7171/api/Bildirim/arkadas_onay_listesi';
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        notificationCount.value = data.length;
      }
    } catch (_) {}
  }

  void decreaseCount() {
    if (notificationCount.value > 0) {
      notificationCount.value--;
    }
  }
}
