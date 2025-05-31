import 'dart:io';
import 'package:dou_meet/routes/routes.dart'; // Rota dosyanızı içe aktarın
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() async {
  HttpOverrides.global = MyHttpOverrides();
  runApp(const MyApp());
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash, // Başlangıç rotası
      getPages: AppRoutes.routes, // Rotalar routes.dart'dan geliyor
    );
  }
}
