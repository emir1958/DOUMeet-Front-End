import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'api_service.dart';
import 'package:dou_meet/widget/navigationbarWidget.dart';
import 'dart:ui';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

int selectedIndex = 0;

class _SettingPageState extends State<SettingPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? userProfile;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    try {
      final data = await _apiService.getUserProfile();
      setState(() {
        userProfile = data;
      });

      // Verileri logla
      // ignore: avoid_print
      print("userProfile: $userProfile");
    } catch (e) {
      Get.snackbar("Hata", e.toString(),
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red);
    }
  }

  void _logout() async {
    try {
      await _apiService.logout();
      Get.offAllNamed(
          '/login'); // Oturum kapatıldıktan sonra giriş sayfasına yönlendirin
    } catch (e) {
      Get.snackbar("Hata", "Oturum kapatma başarısız",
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
            'Ayarlar',
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          leading: null, // Geri butonunu kaldırıyoruz
          automaticallyImplyLeading: false,
          backgroundColor: const Color(0xFFE73232),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Column(
          children: [
            _buildProfileHeader(screenWidth),
            Expanded(
              child: _buildSettingList(context, screenWidth),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBarWidget(
          screenWidth: screenWidth,
          screenHeight: screenHeight,
          selectedIndex: 3, // Aktif sekmeyi geçiriyoruz
          onTap: (index) {
            setState(() {
              selectedIndex =
                  index; // Sekme tıklandığında aktif sekmeyi güncelle
            });
          },
        ));
  }

  Widget _buildProfileHeader(double screenWidth) {
    if (userProfile == null) {
      return Center(child: CircularProgressIndicator());
    }

    String profileImageUrl =
        userProfile!['profileImageUrl'] ?? 'https://via.placeholder.com/150';
    String name = userProfile!['fullName'] ?? 'İsim bulunamadı';
    String email = userProfile!['email'] ?? 'Email bulunamadı';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Profil fotoğrafı solda
          GestureDetector(
            onTap: () => _showProfilePopup(context),
            child: Container(
              padding: EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFE73232), Color(0xFFB22222)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.12),
                    blurRadius: 7,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: screenWidth * 0.11,
                backgroundImage: NetworkImage(profileImageUrl),
                backgroundColor: Colors.grey[200],
              ),
            ),
          ),
          SizedBox(width: 16),
          // İsim ve mail sağda
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.black,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.bold,
                    fontSize: screenWidth * 0.065,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: screenWidth * 0.038,
                    color: Colors.grey[600],
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingList(BuildContext context, double screenWidth) {
    final List<Map<String, dynamic>> settings = [
      {'icon': "edit.png", 'label': 'Profili Düzenle', 'route': '/editProfile'},
      {'icon': "password.png", 'label': 'Şifre Değiştir', 'route': '/changePassword'},
      {'icon': "block.png", 'label': 'Engellenen Kullanıcılar', 'route': '/blockedUsers'},
      {'icon': "delete.png", 'label': 'Hesabı Sil', 'route': '/deleteAccount'},
      {'icon': "security.png", 'label': 'Gizlilik Politikası', 'route': '/privacyPolicy'},
      {'icon': "conditions.png", 'label': 'Şartlar ve Koşullar', 'route': '/conditions'},
      {'icon': "log_out.png", 'label': 'Oturumu Kapat', 'logout': true},
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(0),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: List.generate(settings.length * 2 - 1, (i) {
          if (i.isOdd) {
            return Divider(
              color: Colors.grey[300],
              thickness: 1,
              height: 0,
              indent: 0,
              endIndent: 0,
            );
          }
          final index = i ~/ 2;
          final setting = settings[index];
          return Expanded(
            child: InkWell(
              onTap: () {
                if (setting['logout'] == true) {
                  _showConfirmationDialog(context);
                } else {
                  Get.toNamed(setting['route']);
                }
              },
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    margin: EdgeInsets.only(right: 8, left: 8),
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage("lib/assets/image/${setting['icon']}"),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      setting['label'],
                      style: TextStyle(
                        fontSize: screenWidth * 0.042,
                        color: Colors.black,
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey[600], size: 22),
                  SizedBox(width: 8),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  void _showConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE73232), Color(0xFFB22222)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),
                const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 50,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Oturumu Kapat',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Oturumu Kapatmak istediğinize emin misiniz?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        _logout(); // Evet butonuna basıldığında _logout fonksiyonu çalışacak
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        // Minimum genişlik ve yükseklik
                      ),
                      child: Text(
                        'Evet',
                        style: TextStyle(
                          color: Colors.black,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.bold,
                          // Dinamik yazı boyutu
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'Hayır',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showProfilePopup(BuildContext context) {
    if (userProfile == null) {
      return; // Eğer kullanıcı bilgileri yüklenmemişse bir şey yapma
    }

    String profileImageUrl =
        userProfile!['profileImageUrl'] ?? 'https://via.placeholder.com/150';

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Blur effect
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(color: Colors.black.withOpacity(0.0)),
              ),

              // Profile Image in Center
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 140, // Büyütülmüş boyut
                    backgroundImage: NetworkImage(profileImageUrl),
                  ),
                  const SizedBox(height: 20),

                  // Kapatma butonu
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon:
                        const Icon(Icons.close, color: Colors.white, size: 40),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
