import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingOne extends StatelessWidget {
  const OnboardingOne({super.key});

  @override
  Widget build(BuildContext context) {
    // MediaQuery ile ekran boyutlarını alın
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(25),
            bottomRight: Radius.circular(25),
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        width: screenWidth,
        height: screenHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Stack(
          children: [
            // Görsel
            Positioned(
              left: screenWidth * 0.08,
              top: screenHeight * 0.1,
              child: Container(
                width: screenWidth * 0.75,
                height: screenHeight * 0.4,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("lib/assets/image/onboarding.jpg"),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            // Metin
            const Center(
              child: Text(
                "\n\nDouMeet'e hoş geldiniz,\nşimdi fakültenizle tanışın",
                style: TextStyle(
                  color: Colors.black,
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            // Sonraki buton arka planı
            Positioned(
              left: screenWidth * 0.05,
              top: screenHeight * 0.75,
              child: GestureDetector(
                onTap: () {
                  Get.toNamed('/onboarding_two');
                },
                child: Container(
                  width: screenWidth * 0.9,
                  height: screenHeight * 0.07,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE73232),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Center(
                    child: Text(
                      'Sonraki',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
