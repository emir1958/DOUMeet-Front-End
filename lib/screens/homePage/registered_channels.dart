import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dou_meet/widget/searchWidget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../settingPage/api_service.dart';

class RegisterChannelPage extends StatefulWidget {
  const RegisterChannelPage({super.key});

  @override
  State<RegisterChannelPage> createState() => _RegisterChannelPageState();
}

class _RegisterChannelPageState extends State<RegisterChannelPage> {
  String selectedFilter = 'Tümü';
  TextEditingController searchController =
      TextEditingController(); // Arama kontrolcüsü
  List<dynamic> channels = [];
  bool isLoading = true;
  final ApiService _apiService = ApiService();

  // Dinamik alan için state
  Map<int, bool> expandedChannels = {}; // Hangi kanalların açık olduğunu takip eder
  Map<int, Map<String, dynamic>?> channelDetails = {}; // Kanal detaylarını saklar
  Map<int, bool> loadingDetails = {}; // Detay yükleme durumunu takip eder

  @override
  void initState() {
    super.initState();
    fetchChannels(); // API çağrısını başlat
  }

  Future<void> fetchChannels() async {
    const String apiUrl =
        'https://10.0.2.2:7171/api/Kanal/kayitlikanalliste'; // API URL
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken'); // Token'ı alın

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

  // Kanal detaylarını getir
  Future<void> fetchChannelDetails(int channelId) async {
    print("🔍 Kanal detayları isteniyor - Channel ID: $channelId");

    setState(() {
      loadingDetails[channelId] = true;
    });

    try {
      final details = await _apiService.getChannelDetails(channelId);
      setState(() {
        channelDetails[channelId] = details;
        loadingDetails[channelId] = false;
      });
    } catch (e) {
      setState(() {
        loadingDetails[channelId] = false;
      });
      Get.snackbar(
        "Hata",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Kanal genişletme/daraltma
  void toggleChannelExpansion(int channelId) {
    setState(() {
      expandedChannels[channelId] = !(expandedChannels[channelId] ?? false);
    });

    // Eğer kanal açılıyorsa ve detaylar henüz yüklenmemişse, detayları getir
    if (expandedChannels[channelId] == true && channelDetails[channelId] == null) {
      fetchChannelDetails(channelId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    // Arama ve filtreleme işlemi
    final filteredChannels = channels.where((channel) {
      // Arama yapılacak olan kanal adı
      final channelName = channel['kanalAdi']?.toLowerCase() ?? '';
      return searchController.text.isEmpty ||
          channelName.contains(searchController.text.toLowerCase());
    }).toList();

    // Filtrelenmiş listeye kanal tipi filtresi ekliyoruz
    final filteredByType = filteredChannels.where((channel) {
      if (selectedFilter == 'Tümü') {
        return true; // Tümü seçilirse tüm kanallar
      } else if (selectedFilter == 'Grup') {
        return channel['kanalTipi'] == 1; // Kanal tipi 1 -> Grup
      } else if (selectedFilter == 'Kulüp') {
        return channel['kanalTipi'] == 2; // Kanal tipi 2 -> Kulüp
      }
      return false;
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
          'Kayıtlı Kanallar',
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
                // SearchWidget'ı buraya ekliyoruz
                controller: searchController,
                onChanged: (value) {
                  setState(
                      () {}); // Arama alanı her değiştiğinde listeyi yeniden oluştur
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
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                      vertical: screenHeight * 0.02,
                    ),
                    itemCount: filteredByType.length,
                    itemBuilder: (context, index) {
                      final channel = filteredByType[index];
                      final channelId = channel['kanalID'] ?? 0;
                      final isExpanded = expandedChannels[channelId] ?? false;
                      final details = channelDetails[channelId];
                      final isLoadingDetails = loadingDetails[channelId] ?? false;

                      return Card(
                        elevation: 4,
                        margin: EdgeInsets.only(bottom: screenHeight * 0.02),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            Padding(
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
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.more_vert, // 3 nokta ikonu
                                      color: Color(0xFFE73232),
                                    ),
                                    onPressed: () => _showPopup(context, channel),
                                  ),
                                ],
                              ),
                            ),
                            // Dinamik genişleyen alan
                            if (isExpanded) ...[
                              const Divider(height: 1),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(screenWidth * 0.04),
                                child: isLoadingDetails
                                    ? const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(20.0),
                                          child: CircularProgressIndicator(),
                                        ),
                                      )
                                    : details != null
                                        ? _buildChannelDetailsWidget(details, screenWidth)
                                        : const Center(
                                            child: Text(
                                              'Kanal detayları yüklenemedi',
                                              style: TextStyle(color: Colors.red),
                                            ),
                                          ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Kanal detayları widget'ı
  Widget _buildChannelDetailsWidget(Map<String, dynamic> details, double screenWidth) {
    final members = details['members'] as List<dynamic>? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Kanal Bilgileri
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[600], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Kanal Bilgileri',
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInfoRow('Kanal Adı:', details['channelName'] ?? 'Bilinmiyor', screenWidth),
              _buildInfoRow('Açıklama:', details['channelDescription'] ?? 'Açıklama yok', screenWidth),
              _buildInfoRow('Tip:', details['channelType'] == 1 ? 'Grup Kanalı' : 'Kulüp Kanalı', screenWidth),
              _buildInfoRow('Üye Sayısı:', '${details['memberCount'] ?? 0} kişi', screenWidth),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Üyeler Listesi
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.people_outline, color: Colors.green[600], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Kanal Üyeleri',
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (members.isEmpty)
                const Text(
                  'Henüz üye bulunmuyor',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey,
                  ),
                )
              else
                ...members.take(5).map((member) => _buildMemberItem(member, screenWidth)),

              if (members.length > 5)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '... ve ${members.length - 5} kişi daha',
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, double screenWidth) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: screenWidth * 0.25,
            child: Text(
              label,
              style: TextStyle(
                fontSize: screenWidth * 0.035,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: screenWidth * 0.035,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberItem(Map<String, dynamic> member, double screenWidth) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundImage: member['profileImageUrl'] != null &&
                    member['profileImageUrl'].toString().isNotEmpty
                ? NetworkImage(member['profileImageUrl'])
                : const AssetImage("assets/default.jpg") as ImageProvider,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member['fullName'] ?? 'İsimsiz',
                  style: TextStyle(
                    fontSize: screenWidth * 0.035,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (member['email'] != null)
                  Text(
                    member['email'],
                    style: TextStyle(
                      fontSize: screenWidth * 0.03,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPopup(BuildContext context, Map<String, dynamic> channel) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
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
            padding: const EdgeInsets.all(20),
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

                // API'den Gelen Profil Resmi
                CircleAvatar(
                  radius: 40,
                  backgroundImage: channel['resimUrl'] != null &&
                          channel['resimUrl'].isNotEmpty
                      ? NetworkImage(channel['resimUrl'])
                      : const AssetImage("assets/default.jpg") as ImageProvider,
                ),
                const SizedBox(height: 10),

                // Kanal Adı
                Text(
                  channel['kanalAdi'],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),

                // Grup veya Kulüp Bilgisi
                Text(
                  (channel['kanalTipi'] == 1) ? 'Grup Kanalı' : 'Kulüp Kanalı',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 15),

                // ignore: deprecated_member_use
                Divider(color: Colors.white.withOpacity(0.3)),
                const SizedBox(height: 10),

                // Menü Seçenekleri
                _popupMenuItem(
                  icon: Icons.info_rounded,
                  text: 'Grup Bilgisi',
                  iconColor: Colors.white,
                  onTap: () {
                    Navigator.of(context).pop();
                    // Dinamik alanı aç/kapat
                    final channelId = channel['kanalID'] ?? 0;
                    toggleChannelExpansion(channelId);
                  },
                ),
                _popupMenuItem(
                  icon: Icons.message_rounded,
                  text: 'Mesaj Gönder',
                  iconColor: Colors.white,
                  onTap: () {
                    Navigator.of(context).pop();
                    Get.toNamed('/channelChatP');
                  },
                ),

                // ✅ **Gruptan veya Kulüpten Çıkış Onayı İçin Butonlar**
                if (channel['kanalTipi'] == 1)
                  _popupMenuItem(
                    icon: Icons.exit_to_app_rounded,
                    text: 'Gruptan Çık',
                    iconColor: Colors.white,
                    onTap: () {
                      _showExitConfirmation(context, channel, 'gruptan çıkmak');
                    },
                  ),
                if (channel['kanalTipi'] == 2)
                  _popupMenuItem(
                    icon: Icons.exit_to_app_rounded,
                    text: 'Kulüpten Çık',
                    iconColor: Colors.white,
                    onTap: () {
                      _showExitConfirmation(
                          context, channel, 'kulüpten çıkmak');
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showExitConfirmation(
      BuildContext context, Map<String, dynamic> channel, String action) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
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
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Kapatma Butonu (Sağ Üst)
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),

                // Kanal Profil Resmi
                CircleAvatar(
                  radius: 40,
                  backgroundImage: channel['resimUrl'] != null &&
                          channel['resimUrl'].isNotEmpty
                      ? NetworkImage(channel['resimUrl'])
                      : const AssetImage("assets/default.jpg") as ImageProvider,
                ),
                const SizedBox(height: 10),

                // Kanal Adı
                Text(
                  channel['kanalAdi'],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),

                // Grup veya Kulüp Bilgisi
                Text(
                  (channel['kanalTipi'] == 1) ? 'Grup Kanalı' : 'Kulüp Kanalı',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 15),

                // ignore: deprecated_member_use
                Divider(color: Colors.white.withOpacity(0.3)),
                const SizedBox(height: 10),

                // Çıkış Uyarısı
                const Text(
                  "Bu kanaldan ayrılmak istediğinize emin misiniz?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),

                // Butonlar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Hayır Butonu
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop(); // Pop-up'ı kapat
                        },
                        style: ElevatedButton.styleFrom(
                          // ignore: deprecated_member_use
                          backgroundColor: Colors.white.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Evet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Evet Butonu
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop(); // Onay pop-up'ını kapat
                          Navigator.of(context).pop(); // Ana pop-up'ı kapat
                        },
                        style: ElevatedButton.styleFrom(
                          // ignore: deprecated_member_use
                          backgroundColor: Colors.white.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Hayır',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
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
