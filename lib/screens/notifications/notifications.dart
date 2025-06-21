import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dou_meet/widget/navigationbarWidget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:dou_meet/controller/notification_controller.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  _NotificationsPageState createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> notifications = [];
  bool isLoading = true;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    const String apiUrl =
        'https://10.0.2.2:7171/api/Bildirim/arkadas_onay_listesi';
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null) {
      Get.snackbar(
        "Hata",
        "Kullanıcı token bulunamadı, lütfen tekrar giriş yapın.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          notifications =
              List<Map<String, dynamic>>.from(jsonDecode(response.body));
          isLoading = false;
        });
      } else {
        throw Exception('Bildirimler yüklenemedi');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Get.snackbar(
        "Hata",
        "Bildirimler yüklenemedi: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> acceptFriendRequest(int arkadasId) async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Bildirim/arkadas_kabul_et';
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null) {
      Get.snackbar(
        "Hata",
        "Kullanıcı token bulunamadı, lütfen tekrar giriş yapın.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(arkadasId),
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          "Başarılı",
          "Arkadaşlık isteği kabul edildi.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.find<NotificationController>().fetchNotifications();

        fetchNotifications(); // Bildirimleri yenilemek için tekrar çek
      } else {
        throw Exception('Arkadaşlık isteği kabul edilemedi');
      }
    } catch (e) {
      Get.snackbar(
        "Hata",
        "Arkadaşlık isteği kabul edilemedi: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> rejectFriendRequest(int arkadasId) async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Bildirim/arkadas_reddet';
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null) {
      Get.snackbar(
        "Hata",
        "Kullanıcı token bulunamadı, lütfen tekrar giriş yapın.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(arkadasId),
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          "Başarılı",
          "Arkadaşlık isteği reddedildi.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        Get.find<NotificationController>().fetchNotifications();

        fetchNotifications(); // Bildirimleri yenilemek için tekrar çek
      } else {
        throw Exception('Arkadaşlık isteği reddedilemedi');
      }
    } catch (e) {
      Get.snackbar(
        "Hata",
        "Arkadaşlık isteği reddedilemedi: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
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
        automaticallyImplyLeading: false,
        title: const Text(
          'Bildirimler',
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
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : notifications.isEmpty
                ? Center(
                    child: Text(
                      'Bildiriminiz bulunmamaktadır',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return GestureDetector(
                        onTap: () async {
                          final userId = notification['kullaniciID'];
                          const String apiUrl =
                              'https://10.0.2.2:7171/api/Kullanici/getUserProfile/';

                          final prefs = await SharedPreferences.getInstance();
                          final token = prefs.getString('jwtToken');

                          if (token == null) {
                            Get.snackbar("Hata", "Token bulunamadı",
                                backgroundColor: Colors.red,
                                colorText: Colors.white);
                            return;
                          }

                          try {
                            final response = await http.get(
                              Uri.parse('$apiUrl$userId'),
                              headers: {
                                'Authorization': 'Bearer $token',
                              },
                            );

                            if (response.statusCode == 200) {
                              final profileData = jsonDecode(response.body);
                              Get.toNamed('/view_profile',
                                  arguments: profileData);
                            } else {
                              Get.snackbar("Hata", "Profil verisi alınamadı",
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white);
                            }
                          } catch (e) {
                            Get.snackbar("Hata", "İstek başarısız: $e",
                                backgroundColor: Colors.red,
                                colorText: Colors.white);
                          }
                        },
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(screenWidth * 0.04),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: screenWidth * 0.08,
                                  backgroundImage: NetworkImage(
                                      notification['profilImageUrl']),
                                ),
                                SizedBox(width: screenWidth * 0.04),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notification['adSoyad'] ?? '',
                                        style: TextStyle(
                                          fontSize: screenWidth * 0.045,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: screenHeight * 0.005),
                                      Text(
                                        'Sana bir arkadaşlık isteği gönderdi.',
                                        style: TextStyle(
                                          fontSize: screenWidth * 0.04,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    ElevatedButton(
                                      onPressed: () {
                                        acceptFriendRequest(
                                            notification['kullaniciID']);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: const Text('Kabul Et',
                                          style:
                                              TextStyle(color: Colors.white)),
                                    ),
                                    SizedBox(height: screenHeight * 0.005),
                                    ElevatedButton(
                                      onPressed: () {
                                        rejectFriendRequest(
                                            notification['kullaniciID']);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: const Text('Reddet',
                                          style:
                                              TextStyle(color: Colors.white)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
      bottomNavigationBar: NavigationBarWidget(
        screenWidth: screenWidth,
        screenHeight: screenHeight,
        selectedIndex: 1, // Aktif sekme olarak 'Bildirimler' sekmesini ayarla
        onTap: (index) {
          setState(() {
            // Tap ile seçili indeksi değiştir
            selectedIndex = index;
          });
        },
      ),
    );
  }
}
