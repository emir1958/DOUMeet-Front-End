import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/notification_controller.dart';

class NavigationBarWidget extends StatelessWidget {
  final double screenWidth;
  final double screenHeight;
  final int selectedIndex;
  final Function(int) onTap;

  const NavigationBarWidget({
    super.key,
    required this.screenWidth,
    required this.screenHeight,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final notificationController = Get.find<NotificationController>();

    return Container(
      height: screenHeight * 0.1,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FFFF),
        boxShadow: [
          BoxShadow(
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
          Obx(() {
            int count = notificationController.notificationCount.value;
            return Stack(
              alignment: Alignment.topRight,
              children: [
                _buildNavItem(Icons.notifications, 'Bildirimler', screenWidth,
                    1, '/notifications'),
                if (count > 0)
                  Positioned(
                    right: screenWidth * 0.015,
                    top: screenHeight * 0.01,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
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
        onTap(index);
        Get.toNamed(route);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color:
                selectedIndex == index ? const Color(0xFFE73232) : Colors.grey,
            size: screenWidth * 0.08,
          ),
          Text(
            label,
            style: TextStyle(
              color: selectedIndex == index
                  ? const Color(0xFFE73232)
                  : Colors.grey,
              fontSize: screenWidth * 0.035,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
