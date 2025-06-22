import 'dart:convert';
import 'package:dou_meet/widget/searchWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dou_meet/widget/navigationbarWidget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Contacts extends StatefulWidget {
  const Contacts({super.key});

  @override
  State<Contacts> createState() => _ContactsState();
}

class _ContactsState extends State<Contacts> {
  List<Map<String, dynamic>> contacts = [];
  bool isLoading = true;
  int selectedIndex = 0;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchFriends();
  }

  Future<void> fetchFriends() async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Bildirim/arkadas_listesi';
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
      print('Token: Bearer $token'); // Token'ı konsola yazdırarak kontrol edin
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          contacts = List<Map<String, dynamic>>.from(jsonDecode(response.body));
          isLoading = false;
        });
      } else if (response.statusCode == 401) {
        Get.snackbar(
          "Hata",
          "Kimlik doğrulama başarısız. Lütfen tekrar giriş yapın.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } else {
        throw Exception('Arkadaş listesi yüklenemedi');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Get.snackbar(
        "Hata",
        "Arkadaş listesi yüklenemedi: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> blockUser(int userId) async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Kullanici/engelle';
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    if (token == null) {
      Get.snackbar("Hata", "Token bulunamadı",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: userId.toString(), // 🟢 düz sayı gönder
      );

      if (response.statusCode == 200) {
        Get.snackbar("Başarılı", "Kullanıcı engellendi",
            backgroundColor: Colors.green, colorText: Colors.white);
        fetchFriends(); // Listeyi güncelle
      } else {
        Get.snackbar("Hata", "Engelleme başarısız: ${response.body}",
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Hata", "Bir hata oluştu: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> removeFriend(int arkadasId) async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Bildirim/arkadas_sil';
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
      final response = await http.delete(
        Uri.parse('$apiUrl/$arkadasId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          "Başarılı",
          "Arkadaş başarıyla silindi.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        fetchFriends(); // Arkadaş listesini yenile
      } else {
        throw Exception('Arkadaş silinemedi: ${response.body}');
      }
    } catch (e) {
      Get.snackbar(
        "Hata",
        "Arkadaş silme işlemi sırasında bir hata oluştu: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _showRemoveFriendDialog(BuildContext context, int arkadasId) {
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
                  Icons.person_remove,
                  color: Colors.white,
                  size: 50,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Arkadaşı Sil',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Bu arkadaşı silmek istediğinize emin misiniz?',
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
                        removeFriend(arkadasId);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Evet',
                        style: TextStyle(
                          color: Colors.black,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.bold,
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
                        style: TextStyle(
                          color: Colors.black,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.bold,
                        ),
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

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    final filteredContacts = contacts.where((contact) {
      return searchController.text.isEmpty ||
          contact['adSoyad']
              .toLowerCase()
              .contains(searchController.text.toLowerCase());
    }).toList();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        backgroundColor: const Color(0xFFE73232),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: Text(
          "Kişiler",
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.bold,
            fontSize: screenWidth * 0.08,
          ),
          textAlign: TextAlign.center,
        ),
        centerTitle: true,
        leading: null,
        automaticallyImplyLeading: false,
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
                      onChanged: (value) {
                        setState(() {});
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: filteredContacts.isEmpty
                ? Center(
                    child: Text(
                      "Henüz hiçbir arkadaşınız yok.",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredContacts.length,
                    itemBuilder: (context, index) {
                      final contact = filteredContacts[index];
                      return _buildContactItem(screenWidth, context, contact);
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBarWidget(
        screenWidth: screenWidth,
        screenHeight: screenHeight,
        selectedIndex: 2,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildContactItem(
      double screenWidth, BuildContext context, Map<String, dynamic> contact) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: CircleAvatar(
          radius: screenWidth * 0.07,
          backgroundImage: NetworkImage(contact['profilImageUrl']),
        ),
        title: Text(contact['adSoyad'],
            style: TextStyle(fontSize: screenWidth * 0.05)),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showOptionsDialog(context, contact['adSoyad'],
              contact['kullaniciID'], contact['profilImageUrl']),
        ),
      ));
  }

  void _showOptionsDialog(BuildContext context, String name, int arkadasId,
      String profileImageUrl) {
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
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),
                CircleAvatar(
                  radius: 40,
                  backgroundImage: NetworkImage(profileImageUrl),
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
                Divider(color: Colors.white.withOpacity(0.3)),
                const SizedBox(height: 10),
                _popupMenuItem(
                  icon: Icons.person_remove,
                  text: 'Arkadaşlıktan Çıkart',
                  iconColor: Colors.white,
                  onTap: () {
                    Navigator.pop(context);
                    _showRemoveFriendDialog(context, arkadasId);
                  },
                ),
                _popupMenuItem(
                  icon: Icons.block,
                  text: 'Arkadaşı Engelle',
                  iconColor: Colors.white,
                  onTap: () {
                    Navigator.pop(context);
                    blockUser(arkadasId);
                  },
                ),
                _popupMenuItem(
                  icon: Icons.person,
                  text: 'Profili Görüntüle',
                  iconColor: Colors.white,
                  onTap: () async {
                    try {
                      print('Profil görüntüleme başladı');
                      print('Arkadaş ID: $arkadasId');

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

                      print('API isteği yapılıyor...');
                      final apiUrl =
                          'https://10.0.2.2:7171/api/Kullanici/$arkadasId';
                      print('API URL: $apiUrl');

                      // Seçilen kullanıcının bilgilerini al
                      final response = await http.get(
                        Uri.parse(apiUrl),
                        headers: {
                          'Authorization': 'Bearer $token',
                          'Content-Type': 'application/json',
                        },
                      );

                      print('API yanıt kodu: ${response.statusCode}');
                      print('API yanıtı: ${response.body}');

                      if (response.statusCode == 200) {
                        final userData = jsonDecode(response.body);
                        print('Çözümlenen kullanıcı verileri: $userData');

                        final profileData = {
                          'fullName': userData['adSoyad'],
                          'email': userData['email'],
                          'profileImageUrl': userData['profilImageUrl'],
                          'bolum': userData['bolum'],
                          'sinif': userData['sinif'],
                          'id': userData['kullaniciID'],
                          'aciklama': userData['aciklama'],
                          // Fonksiyonları gönderiyoruz:
                          'onRemoveFriend': () => _showRemoveFriendDialog(context, arkadasId),
                          'onBlockUser': () => blockUser(arkadasId),
                        };
                        print(
                            'Profil ekranına gönderilecek veriler: $profileData');

                        Navigator.pop(context); // Dialog'u kapat
                        Get.toNamed('/view_profile', arguments: profileData);
                      } else {
                        throw Exception(
                            'Kullanıcı bilgileri alınamadı: ${response.statusCode}');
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
                _popupMenuItem(
                  icon: Icons.message,
                  text: 'Mesaj Gönder',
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
                        Uri.parse(
                            'https://10.0.2.2:7171/api/Kullanici/$arkadasId'),
                        headers: {
                          'Authorization': 'Bearer $token',
                          'Content-Type': 'application/json',
                        },
                      );

                      if (response.statusCode == 200) {
                        final userData = jsonDecode(response.body);

                        Navigator.pop(context); // Dialog'u kapat
                        Get.toNamed('/chatP', arguments: {
                          'userId': userData['kullaniciID'],
                          'userName': userData['adSoyad'],
                          'profileImageUrl': userData['profilImageUrl']
                        });
                      } else {
                        throw Exception('Kullanıcı bilgileri alınamadı');
                      }
                    } catch (e) {
                      Get.snackbar(
                        "Hata",
                        "Mesaj ekranı açılamadı: $e",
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
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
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
