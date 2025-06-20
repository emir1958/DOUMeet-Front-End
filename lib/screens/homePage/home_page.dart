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
  int? currentUserId;
  bool isImageMessage(String mesaj) {
    return mesaj.toString().startsWith('[img]');
  }

  bool isFileMessage(String mesaj) {
    return mesaj.toString().startsWith('[file]');
  }

  String renderMessagePreview(String mesaj) {
    if (isImageMessage(mesaj)) {
      return '🖼️ Fotoğraf';
    } else if (isFileMessage(mesaj)) {
      return '📄 Dosya';
    }
    return mesaj;
  }

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
    fetchChats();
  }

  Future<void> _loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentUserId = prefs.getInt('userId');
    });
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

      final headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      final bireyselRes = await http.get(
        Uri.parse('https://10.0.2.2:7171/api/Sohbet/sohbet_listesi'),
        headers: headers,
      );

      final kanalRes = await http.get(
        Uri.parse(
            'https://10.0.2.2:7171/api/KanalMesaj/katildigim-kanallar-mesajlar'),
        headers: headers,
      );

      if (bireyselRes.statusCode == 200 && kanalRes.statusCode == 200) {
        final List<dynamic> bireyselData = jsonDecode(bireyselRes.body);
        final List<dynamic> kanalData = jsonDecode(kanalRes.body);

        final allChats = [...bireyselData, ...kanalData];

        allChats.sort((a, b) {
          final aDate =
              DateTime.tryParse(a['gonderilenTarih'] ?? '') ?? DateTime(1970);
          final bDate =
              DateTime.tryParse(b['gonderilenTarih'] ?? '') ?? DateTime(1970);
          return bDate.compareTo(aDate);
        });

        setState(() {
          chats = allChats;
          isLoading = false;
        });
      } else {
        throw Exception('Sohbet veya kanal listesi alınamadı.');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Get.snackbar(
        "Hata",
        "Veriler alınırken bir hata oluştu: $e",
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
                      final isChannel = chat['Tip'] == 2 || chat['tip'] == 2;
                      final imageUrl = isChannel
                          ? chat['ResimUrl'] ?? chat['resimUrl']
                          : chat['ProfilResmiUrl'] ?? chat['profilResmiUrl'];
                      final name = chat['AdSoyad'] ?? chat['adSoyad'] ?? '';
                      final lastMessage =
                          chat['SonMesaj'] ?? chat['sonMesaj'] ?? '';
                      final senderName =
                          chat['GonderenAdSoyad'] ?? chat['gonderenAdSoyad'];
                      final dateStr =
                          chat['GonderilenTarih'] ?? chat['gonderilenTarih'];
                      final date = dateStr != null
                          ? DateTime.tryParse(dateStr.toString()) ??
                              DateTime.now()
                          : DateTime.now();

                      String hourMinute =
                          "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";

                      final senderIdRaw =
                          chat['GonderenId'] ?? chat['gonderenId'];
                      final senderId = senderIdRaw is int
                          ? senderIdRaw
                          : int.tryParse(senderIdRaw?.toString() ?? '');
                      final myId = currentUserId;

                      String subtitle;
                      if (isChannel) {
                        if (senderName == null || senderName.isEmpty) {
                          subtitle = renderMessagePreview(lastMessage);
                        } else if (senderId != null &&
                            myId != null &&
                            senderId == myId) {
                          subtitle =
                              "Siz: ${renderMessagePreview(lastMessage)}";
                        } else {
                          subtitle =
                              "$senderName: ${renderMessagePreview(lastMessage)}";
                        }
                      } else {
                        if (senderId != null &&
                            myId != null &&
                            senderId == myId) {
                          subtitle =
                              "Siz: ${renderMessagePreview(lastMessage)}";
                        } else {
                          subtitle = renderMessagePreview(lastMessage);
                        }
                      }

                      return Column(
                        children: [
                          Container(
                            margin: EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.07),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundImage: (imageUrl != null &&
                                        imageUrl.toString().isNotEmpty)
                                    ? NetworkImage(imageUrl)
                                    : const AssetImage(
                                            "lib/assets/image/ben.jpg")
                                        as ImageProvider,
                                radius: 26,
                              ),
                              title: Text(
                                name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: screenWidth * 0.045,
                                ),
                              ),
                              subtitle: Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: screenWidth * 0.037,
                                  color: Colors.grey[700],
                                ),
                              ),
                              trailing: Text(
                                hourMinute,
                                style: TextStyle(
                                  fontSize: screenWidth * 0.032,
                                  color: Colors.grey[600],
                                ),
                              ),
                              onTap: () async {
                                if (isChannel) {
                                  final result = await Get.toNamed(
                                      '/channelChatP',
                                      arguments: {
                                        'channelId': chat['ID'] ?? chat['id'],
                                        'channelName': name,
                                        'channelImage': imageUrl,
                                      });
                                  if (result == true) fetchChats();
                                } else {
                                  final result =
                                      await Get.toNamed('/chatP', arguments: {
                                    'userId': chat['KullaniciID'] ??
                                        chat['kullaniciID'],
                                    'name': name,
                                    'profileImage': imageUrl,
                                  });
                                  if (result == true) fetchChats();
                                }
                              },
                            ),
                          ),
                          Divider(
                            thickness: 1,
                            height: 0,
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
