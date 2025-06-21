import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:ui';

class ViewProfile extends StatefulWidget {
  const ViewProfile({super.key});

  @override
  _ViewProfileState createState() => _ViewProfileState();
}

class _ViewProfileState extends State<ViewProfile> {
  bool isExpanded = false;
  Map<String, dynamic>? userData;

  @override
  void initState() {
    super.initState();
    userData = Get.arguments;
    print('View Profile - Gelen Kullanıcı Verileri: $userData');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Profili Görüntüle',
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
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => _showProfilePopup(context),
                child: CircleAvatar(
                  radius: 75,
                  backgroundImage:
                      userData != null && userData!['profileImageUrl'] != null
                          ? NetworkImage(userData!['profileImageUrl'])
                          : const AssetImage('lib/assets/image/ben.jpg')
                              as ImageProvider,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                userData?['fullName'] ?? 'Yükleniyor...',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildInfoBox(
                        userData?['bolum']?.toString() ?? 'Bölüm bilgisi yok'),
                    const SizedBox(height: 10),
                    _buildInfoBox(
                        userData?['sinif']?.toString() ?? 'Sınıf bilgisi yok'),
                    const SizedBox(height: 10),
                    _buildInfoBox(
                        userData?['email']?.toString() ?? 'Email bilgisi yok'),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE73232),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 50, vertical: 12),
                      ),
                      onPressed: () {
                        Get.toNamed('/chatP', arguments: {
                          'userId': userData!['id'],
                          'name': userData!['fullName'],
                          'profileImage': userData!['profileImageUrl'],
                        });
                      },
                      child: const Text(
                        'Mesaj Gönder',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showProfilePopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            alignment: Alignment.center,
            children: [
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(color: Colors.black.withOpacity(0.0)),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 140,
                    backgroundImage:
                        userData != null && userData!['profileImageUrl'] != null
                            ? NetworkImage(userData!['profileImageUrl'])
                            : const AssetImage('lib/assets/image/ben.jpg')
                                as ImageProvider,
                  ),
                  const SizedBox(height: 20),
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

  Widget _buildInfoBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
    );
  }
}
