import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dou_meet/widget/searchWidget.dart'; // SearchWidget'ı içe aktarıyoruz
import 'package:dou_meet/widget/navigationbarWidget.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TextEditingController searchController =
      TextEditingController(); // Arama kontrolcüsü

  List<dynamic> chats = [];
  bool isLoading = true;

  int selectedIndex = 0; // Hangi sekmenin aktif olduğunu takip ediyoruz

  @override
  void initState() {
    super.initState();
    fetchChats();
  }

  Future<void> fetchChats() async {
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

      final response = await http.get(
        Uri.parse('https://10.0.2.2:7171/api/Sohbet/sohbet_listesi'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = jsonDecode(response.body);
        setState(() {
          chats = responseData;
          isLoading = false;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          chats = [];
          isLoading = false;
        });
      } else {
        throw Exception('Sohbet listesi yüklenemedi: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Get.snackbar(
        "Hata",
        "Sohbet listesi yüklenirken bir hata oluştu: $e",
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

    // Arama filtresi ile sohbetleri filtreleme
    final filteredChats = chats.where((chat) {
      final name = chat['adSoyad']?.toString().toLowerCase() ?? '';
      final message = chat['sonMesaj']?.toString().toLowerCase() ?? '';
      final searchText = searchController.text.toLowerCase();

      return searchText.isEmpty ||
          name.contains(searchText) ||
          message.contains(searchText);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        shadowColor: const Color(0x26000000),
        backgroundColor: const Color(0xFFE73232),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        toolbarHeight: screenHeight * 0.10,
        title: Container(
          width: screenWidth * 0.8,
          height: screenHeight * 0.06,
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FFFF),
            borderRadius: BorderRadius.circular(25),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1935B7B7),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: SearchWidget(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {}); // Arama her değiştiğinde listeyi güncelle
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed('/users'),
            icon: Image.asset(
              "lib/assets/image/addFriends.png",
              width: screenWidth * 0.07,
              height: screenHeight * 0.05,
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(screenHeight * 0.05),
          child: Padding(
            padding: EdgeInsets.only(bottom: screenHeight * 0.01),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTopBarButton('Sohbetler', 0, screenWidth),
                SizedBox(width: screenWidth * 0.08),
                _buildTopBarButton('Kanallar', 1, screenWidth, onTap: () {
                  setState(() {
                    selectedIndex = 1; // Kanallar sekmesi aktif
                  });
                  Get.toNamed('/channel');
                }),
                SizedBox(width: screenWidth * 0.08),
                _buildTopBarButton('Kayıtlı Kanallar', 2, screenWidth,
                    onTap: () {
                  setState(() {
                    selectedIndex = 2; // Kayıtlı Kanallar sekmesi aktif
                  });
                  Get.toNamed('/registerChannel');
                }),
              ],
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : filteredChats.isEmpty
              ? Center(
                  child: Text(
                    'Sohbet kutunuz şuanda boş\nyeni sohbetler edinin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xF2191919),
                      fontSize: screenWidth * 0.04,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.42,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: fetchChats,
                  child: ListView.builder(
                    itemCount: filteredChats.length,
                    itemBuilder: (context, index) {
                      final chat = filteredChats[index];
                      return Column(
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              backgroundImage: chat['profilResmiUrl'] != null &&
                                      chat['profilResmiUrl']
                                          .toString()
                                          .isNotEmpty
                                  ? NetworkImage(chat['profilResmiUrl'])
                                  : const AssetImage("lib/assets/image/ben.jpg")
                                      as ImageProvider,
                            ),
                            title: Text(chat['adSoyad'] ?? 'İsimsiz Kullanıcı'),
                            subtitle: Text(chat['sonMesaj'] ?? ''),
                            onTap: () {
                              Get.toNamed('/chatP', arguments: {
                                'userId': chat['kullaniciID'],
                                'name': chat['adSoyad'],
                                'profileImage': chat['profilResmiUrl'],
                              });
                            },
                          ),
                          Divider(
                            thickness: 1,
                            indent: 16,
                            endIndent: 16,
                            color: Colors.grey[300],
                          ),
                        ],
                      );
                    },
                  ),
                ),
      bottomNavigationBar: NavigationBarWidget(
        screenWidth: screenWidth,
        screenHeight: screenHeight,
        selectedIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index; // Sekme tıklandığında aktif sekmeyi güncelle
          });
        },
      ),
    );
  }

  Widget _buildTopBarButton(String text, int index, double screenWidth,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: TextStyle(
          color: selectedIndex == index
              ? Colors.white
              // ignore: deprecated_member_use
              : Colors.white.withOpacity(0.7),
          fontSize: screenWidth * 0.045,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
