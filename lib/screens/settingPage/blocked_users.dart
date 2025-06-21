import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

class BlockedUsers extends StatefulWidget {
  const BlockedUsers({super.key});

  @override
  State<BlockedUsers> createState() => _BlockedUsersState();
}

class _BlockedUsersState extends State<BlockedUsers> {
  List<dynamic> blockedUsers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBlockedUsers();
  }

  Future<void> fetchBlockedUsers() async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Kullanici/engellenenler';
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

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
          blockedUsers = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception("Veri alınamadı: ${response.body}");
      }
    } catch (e) {
      print("Hata: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> engeliKaldir(int userId) async {
    const String apiUrl = 'https://10.0.2.2:7171/api/Kullanici/engeli-kaldir';
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: userId.toString(), // int gönderiliyor
      );

      if (response.statusCode == 200) {
        Get.snackbar("Başarılı", "Engel kaldırıldı",
            backgroundColor: Colors.green, colorText: Colors.white);

        // Listeden engeli kaldırılan kullanıcıyı çıkar
        setState(() {
          blockedUsers.removeWhere((user) => user['kullaniciID'] == userId);
        });
      } else {
        Get.snackbar("Hata", "Engel kaldırılamadı: ${response.body}",
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Hata", "İstek başarısız: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Engellenen Kullanıcılar',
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
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : blockedUsers.isEmpty
              ? Center(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.block,
                          size: screenWidth * 0.25,
                          color: const Color(0xFFE73232),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          'Engellenen kullanıcı şu anda yok',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: screenWidth * 0.045,
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: blockedUsers.length,
                  itemBuilder: (context, index) {
                    final user = blockedUsers[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(user['profilImageUrl']),
                      ),
                      title: Text(user['adSoyad']),
                      trailing: TextButton.icon(
                        icon: const Icon(Icons.lock_open, color: Colors.red),
                        label: const Text(
                          "Kaldır",
                          style: TextStyle(color: Colors.red),
                        ),
                        onPressed: () => engeliKaldir(user['kullaniciID']),
                      ),
                    );
                  },
                ),
    );
  }
}
