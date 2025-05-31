// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NavigationBarWidget extends StatelessWidget {
  final double screenWidth;
  final double screenHeight;
  final int selectedIndex; // Hangi sekmenin aktif olduğunu tutuyor
  final Function(int) onTap; // Sekme tıklama fonksiyonu

  const NavigationBarWidget({
    super.key,
    required this.screenWidth,
    required this.screenHeight,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: screenHeight * 0.1,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FFFF),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.chat, 'Anasayfa', screenWidth, 0, '/homepage'),
          _buildNavItem(Icons.notifications, 'Bildirimler', screenWidth, 1,
              '/notifications'),
          _buildNavItem(Icons.people, 'Kişiler', screenWidth, 2, '/contacts'),
          _buildNavItem(Icons.settings, 'Ayarlar', screenWidth, 3, '/settings'),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, double screenWidth,
      int index, String route) {
    return GestureDetector(
      onTap: () {
        onTap(index); // Tıklandığında onTap fonksiyonu çağrılır
        Get.toNamed(route); // Yönlendirme yapılır
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: selectedIndex == index
                ? const Color(0xFFE73232)
                : Colors.grey, // Active tab color red
            size: screenWidth * 0.08,
          ),
          Text(
            label,
            style: TextStyle(
              color: selectedIndex == index
                  ? const Color(0xFFE73232)
                  : Colors.grey, // Active tab color red
              fontSize: screenWidth * 0.035,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
