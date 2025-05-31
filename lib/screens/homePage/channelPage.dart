// ignore_for_file: file_names

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// ignore: duplicate_import
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dou_meet/widget/searchWidget.dart';

class ChannelPage extends StatefulWidget {
  const ChannelPage({super.key});

  @override
  State<ChannelPage> createState() => _ChannelPageState();
}

class _ChannelPageState extends State<ChannelPage> {
  String selectedFilter = 'Tümü'; // Varsayılan filtre
  List<dynamic> channels = []; // Kanal listesi (API'den gelecek)
  bool isLoading = true; // Yükleniyor durumu
  TextEditingController searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    fetchChannels(); // API çağrısını başlat
  }

  Future<void> fetchChannels() async {
    const String apiUrl =
        'https://10.0.2.2:7171/api/Kanal/liste'; // API URL'niz
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        setState(() {
          channels = jsonDecode(response.body);
          isLoading = false; // Yükleme tamamlandı
        });
      } else {
        throw Exception('Failed to load channels');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Get.snackbar(
        "Hata",
        "Kanal listesi yüklenemedi: $e",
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

    // Arama yaparak filtreleme
    final filteredChannels2 = channels.where((channel) {
      // Arama yapılacak olan kanal adı
      final channelName = channel['kanalAdi']?.toLowerCase() ?? '';
      final matchesSearch = searchController.text.isEmpty ||
          channelName.contains(searchController.text.toLowerCase());
      
      // Kanal tipine göre filtreleme
      if (selectedFilter == 'Grup') {
        return matchesSearch && channel['kanalTipi'] == 1;
      } else if (selectedFilter == 'Kulüp') {
        return matchesSearch && channel['kanalTipi'] == 2;
      }
      return matchesSearch; // Tümü seçiliyse sadece arama filtresini uygula
    }).toList();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: const Color(0xFFE73232),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        title: const Text(
          'Kanallar',
          style: TextStyle(
              fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Get.toNamed(
                '/homepage'); // Burada '/homepage' sayfasına yönlendiriyoruz
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(130),
          child: Column(
            children: [
              SearchWidget(
                controller: searchController,
                onChanged: (value) {
                  setState(() {}); // Arama yapıldığında filtreyi güncelle
                },
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFE73232),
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
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    FilterChip(
                      label: const Text('Tümü'),
                      selected: selectedFilter == 'Tümü',
                      onSelected: (isSelected) {
                        setState(() {
                          selectedFilter = 'Tümü';
                        });
                      },
                      selectedColor: const Color(0xFFE73232),
                      labelStyle: TextStyle(
                        color: selectedFilter == 'Tümü'
                            ? Colors.white
                            : Colors.black,
                      ),
                      backgroundColor: Colors.white,
                    ),
                    FilterChip(
                      label: const Text('Grup'),
                      selected: selectedFilter == 'Grup',
                      onSelected: (isSelected) {
                        setState(() {
                          selectedFilter = 'Grup';
                        });
                      },
                      selectedColor: const Color(0xFFE73232),
                      labelStyle: TextStyle(
                        color: selectedFilter == 'Grup'
                            ? Colors.white
                            : Colors.black,
                      ),
                      backgroundColor: Colors.white,
                    ),
                    FilterChip(
                      label: const Text('Kulüp'),
                      selected: selectedFilter == 'Kulüp',
                      onSelected: (isSelected) {
                        setState(() {
                          selectedFilter = 'Kulüp';
                        });
                      },
                      selectedColor: const Color(0xFFE73232),
                      labelStyle: TextStyle(
                        color: selectedFilter == 'Kulüp'
                            ? Colors.white
                            : Colors.black,
                      ),
                      backgroundColor: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                      vertical: screenHeight * 0.02,
                    ),
                    itemCount: filteredChannels2.length,
                    itemBuilder: (context, index) {
                      final channel = filteredChannels2[index];
                      return Card(
                        elevation: 4,
                        margin: EdgeInsets.only(bottom: screenHeight * 0.02),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.04),
                          child: Row(
                            children: [
                              Container(
                                width: screenWidth * 0.15,
                                height: screenWidth * 0.15,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  image: DecorationImage(
                                    image: channel['resimUrl'] != null &&
                                            channel['resimUrl']!.isNotEmpty
                                        ? NetworkImage(channel['resimUrl']!)
                                        : const AssetImage("assets/default.jpg")
                                            as ImageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              SizedBox(width: screenWidth * 0.04),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      channel['kanalAdi'],
                                      style: TextStyle(
                                        fontSize: screenWidth * 0.05,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: screenHeight * 0.01),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          _showConfirmationDialog(
                                              context,
                                              channel['kanalID'],
                                              channel['kanalAdi']);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFE73232),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        child: Text(
                                          "Kanala Katıl",
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.04,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  void _showConfirmationDialog(
      BuildContext context, int kanalID, String channelName) {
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
                  Icons.group_add,
                  color: Colors.white,
                  size: 50,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Kanala Katıl',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$channelName kanalına katılmak istediğinize emin misiniz?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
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
                        _joinChannel(kanalID, channelName);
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

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    return token;
  }

  Future<void> _joinChannel(int kanalID, String channelName) async {
    final prefs = await SharedPreferences.getInstance();
    final token =
        prefs.getString('jwtToken'); // Token'ı SharedPreferences'tan alın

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

    const String apiUrl = 'https://10.0.2.2:7171/api/Kanal/join';
    try {
      final response = await http.post(
        Uri.parse('$apiUrl?kanalID=$kanalID'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar(
          "Başarılı",
          "$channelName kanalına katıldınız.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else if (response.statusCode == 401) {
        Get.snackbar(
          "Hata",
          "Yetkilendirme hatası, lütfen giriş yapın.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          "Hata",
          "Kanala katılma başarısız: ${response.body}",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Hata",
        "Bir hata oluştu: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
