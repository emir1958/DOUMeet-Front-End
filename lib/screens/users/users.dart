import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dou_meet/widget/searchWidget.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dou_meet/services/user_service.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _UsersPageState createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  List<dynamic> users = [];
  bool isLoading = true;
  List<dynamic> allUsers = [];
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Kullanici/onerilen-kullanicilar';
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
          users = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception('Kullanıcılar yüklenemedi');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Get.snackbar(
        "Hata",
        "Kullanıcı listesi yüklenemedi: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> addFriend(int friendId) async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Kullanici/arkadas_ekle';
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
        body: jsonEncode(friendId), // API sadece ID bekliyor
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          "Başarılı",
          "Arkadaşlık isteği gönderildi.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        throw Exception('Arkadaşlık isteği gönderilemedi: ${response.body}');
      }
    } catch (e) {
      Get.snackbar(
        "Hata",
        "Arkadaşlık isteği gönderilemedi: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> fetchAllUsers() async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Kullanici/kullanicilarilistele';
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
        setState(() {
          allUsers = jsonDecode(response.body);
        });
      }
    } catch (_) {}
  }

  TextEditingController searchController =
      TextEditingController(); // Arama kontrolcüsü

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    // Arama filtresi ile kişileri filtreleme
    final filteredUsers = isSearching
        ? allUsers.where((user) {
            return (user['adSoyad'] ?? '')
                .toLowerCase()
                .contains(searchController.text.toLowerCase());
          }).toList()
        : users;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE73232),
        elevation: 0,
        shadowColor: const Color(0x26000000),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: Text(
          "Arkadaş Ekle",
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.08,
          ),
          textAlign: TextAlign.center,
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(screenHeight * 0.1),
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05, vertical: 10),
            child: Container(
              height: screenHeight * 0.07,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FFFF),
                borderRadius: BorderRadius.circular(25),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1935B7B7),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SearchWidget(
                      controller: searchController,
                      onChanged: (value) async {
                        if (value.isNotEmpty) {
                          if (allUsers.isEmpty) {
                            await fetchAllUsers();
                          }
                          setState(() {
                            isSearching = true;
                          });
                        } else {
                          setState(() {
                            isSearching = false;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: filteredUsers.length, // Arama sonucuna göre itemCount
              itemBuilder: (context, index) {
                final user = filteredUsers[index]; // Arama sonucuna göre user
                // ignore: unused_local_variable
                String profileImageUrl = user['profileImageUrl'] ??
                    'https://via.placeholder.com/150';

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 25, // Avatar boyutu
                      backgroundColor: const Color(0xFFE73232),
                      backgroundImage: NetworkImage(
                          user['profilImageUrl']), // Profil resim URL'si
                      onBackgroundImageError: (exception, stackTrace) {
                        debugPrint("Resim yüklenemedi: $exception");
                      },
                    ),
                    title: Text('${user['adSoyad']}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () {
                        _showOptionsDialog(context, user['adSoyad'],
                            user['profilImageUrl'], user['kullaniciID']);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showOptionsDialog(
      BuildContext context, String name, String profilImageUrl, int friendId) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFFB71C1C), Color(0xFFE53935)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Kapatma Butonu (Sağ Üstte)
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),

                // Profil Resmi & Kullanıcı Adı
                CircleAvatar(
                  radius: 40,
                  backgroundImage: NetworkImage(profilImageUrl),
                  onBackgroundImageError: (exception, stackTrace) {
                    debugPrint("Resim yüklenemedi: $exception");
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                // ignore: deprecated_member_use
                Divider(color: Colors.white.withOpacity(0.3)),
                const SizedBox(height: 10),

                // Seçenek Butonları
                _popupMenuItem(
                  icon: Icons.person_add,
                  text: 'Arkadaş Ekle',
                  iconColor: Colors.white,
                  onTap: () {
                    addFriend(friendId); // Kullanıcı ID'sini fonksiyona geçin
                    Navigator.pop(context);
                  },
                ),
                _popupMenuItem(
                  icon: Icons.block,
                  text: 'Kişiyi Engelle',
                  iconColor: Colors.white,
                  onTap: () {
                    Get.toNamed('/blockedUsers');
                  },
                ),
                _popupMenuItem(
                  icon: Icons.person,
                  text: 'Profili Görüntüle',
                  iconColor: Colors.white,
                  onTap: () async {
                    try {
                      final prefs = await SharedPreferences.getInstance();
                      final token = prefs.getString('jwtToken');

                      if (token == null) {
                        Get.snackbar(
                          "Hata",
                          "Oturum süresi dolmuş, lütfen tekrar giriş yapın.",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                        return;
                      }

                      // Seçilen kullanıcının bilgilerini al
                      final response = await http.get(
                        Uri.parse('https://10.0.2.2:7171/api/Kullanici/$friendId'),
                        headers: {
                          'Authorization': 'Bearer $token',
                          'Content-Type': 'application/json',
                        },
                      );

                      if (response.statusCode == 200) {
                        final userData = jsonDecode(response.body);
                        
                        Navigator.pop(context); // Dialog'u kapat
                        Get.toNamed('/view_profile', arguments: {
                          'fullName': userData['adSoyad'],
                          'email': userData['email'],
                          'profileImageUrl': userData['profilImageUrl'],
                          'bolum': userData['bolum'],
                          'sinif': userData['sinif'],
                          'id': userData['kullaniciID']
                        });
                      } else {
                        throw Exception('Kullanıcı bilgileri alınamadı');
                      }
                    } catch (e) {
                      Get.snackbar(
                        "Hata",
                        "Kullanıcı bilgileri alınamadı: $e",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                    }
                  },
                ),
                _popupMenuItem(
                  icon: Icons.message,
                  text: 'Mesaj Gönder',
                  iconColor: Colors.white,
                  onTap: () async {
                    try {
                      print('Mesaj gönderme işlemi başladı');
                      print('Friend ID: $friendId');

                      final prefs = await SharedPreferences.getInstance();
                      final token = prefs.getString('jwtToken');

                      if (token == null) {
                        Get.snackbar(
                          "Hata",
                          "Oturum süresi dolmuş, lütfen tekrar giriş yapın.",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                        return;
                      }

                      // Seçilen kullanıcının bilgilerini al
                      final response = await http.get(
                        Uri.parse('https://10.0.2.2:7171/api/Kullanici/$friendId'),
                        headers: {
                          'Authorization': 'Bearer $token',
                          'Content-Type': 'application/json',
                        },
                      );

                      if (response.statusCode == 200) {
                        final userData = jsonDecode(response.body);
                        print('Kullanıcı bilgileri alındı: $userData');

                        // Chat ekranına yönlendir
                        Get.toNamed('/chatP', arguments: {
                          'userId': friendId,
                          'name': userData['adSoyad'],
                          'profileImage': userData['profilImageUrl'],
                        });
                      } else {
                        throw Exception('Kullanıcı bilgileri alınamadı');
                      }
                    } catch (e) {
                      print('Hata oluştu: $e');
                      Get.snackbar(
                        "Hata",
                        "Kullanıcı bilgileri alınamadı: $e",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

// Özel Buton Tasarımı
  Widget _popupMenuItem({
    required IconData icon,
    required String text,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: BoxDecoration(
          // ignore: deprecated_member_use
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.black.withOpacity(0.1),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 26),
            const SizedBox(width: 15),
            Text(
              text,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
