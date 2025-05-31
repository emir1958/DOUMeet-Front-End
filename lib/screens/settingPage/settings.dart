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
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.05),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileHeader(screenWidth),
                      Divider(
                        height: screenHeight * 0.05,
                        thickness: 1.75,
                        color: const Color(0xFFE73232),
                      ),
                      _buildSettingList(context, screenWidth),
                    ],
                  ),
                ),
              ),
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

    // Varsayılan bir placeholder resmi kullanın
    String profileImageUrl =
        userProfile!['profileImageUrl'] ?? 'https://via.placeholder.com/150';
    String name = userProfile!['fullName'] ?? 'İsim bulunamadı';
    String email = userProfile!['email'] ?? 'Email bulunamadı';

    return Row(
      children: [
        GestureDetector(
          onTap: () {
            _showProfilePopup(
                context); // Fotoğraf büyütme fonksiyonu çağrılıyor
          },
          child: Container(
            width: screenWidth * 0.15,
            height: screenWidth * 0.15,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(profileImageUrl),
                fit: BoxFit.cover,
              ),
              border: Border.all(
                color: const Color(0xFFE73232),
                width: 3,
              ),
            ),
          ),
        ),
        SizedBox(width: screenWidth * 0.03),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: TextStyle(
                color: Colors.black,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.bold,
                fontSize: screenWidth * 0.05,
              ),
            ),
            Text(
              email,
              style: TextStyle(
                fontSize: screenWidth * 0.04,
                color: Colors.grey,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSettingList(BuildContext context, double screenWidth) {
    final List<Map<String, dynamic>> settings = [
      {'icon': "edit.png", 'label': 'Profili Düzenle', 'route': '/editProfile'},
      {
        'icon': "password.png",
        'label': 'Şifre Değiştir',
        'route': '/changePassword'
      },
      {
        'icon': "block.png",
        'label': 'Engellenen Kullanıcılar',
        'route': '/blockedUsers'
      },
      {'icon': "delete.png", 'label': 'Hesabı Sil', 'route': '/deleteAccount'},
      {
        'icon': "security.png",
        'label': 'Gizlilik Politikası',
        'route': '/privacyPolicy'
      },
      {
        'icon': "conditions.png",
        'label': 'Şartlar ve Koşullar',
        'route': '/conditions'
      },
      {'icon': "log_out.png", 'label': 'Oturumu Kapat', 'logout': true},
    ];

    return Column(
      children: settings.map((setting) {
        return ListTile(
          leading: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("lib/assets/image/${setting['icon']}"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          title: Text(
            setting['label'],
            style: TextStyle(
              fontSize: screenWidth * 0.05,
              color: Colors.black,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.bold,
            ),
          ),
          onTap: () {
            if (setting['logout'] == true) {
              _showConfirmationDialog(context);
            } else {
              Get.toNamed(setting['route']);
            }
          },
        );
      }).toList(),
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
