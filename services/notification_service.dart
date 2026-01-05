// lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Web kontrolü için

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  // 1. Kurulum (Init)
  Future<void> init() async {
    // Android Ayarları
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // iOS (Darwin) Ayarları
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      // Bildirime tıklandığında ne olacağını buraya ekleyebiliriz (Şimdilik boş)
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Tıklama işlemleri
      },
    );
  }

  // 2. Bildirim Gönderme Fonksiyonu
  Future<void> showNotification(BuildContext context, {required String title, required String body}) async {
    
    // EĞER WEB İSE (Chrome'da test için yukarıdan inen bar)
    if (kIsWeb) {
      _showWebNotification(context, title, body);
      return;
    }

    // MOBİL İSE (Gerçek Bildirim - Android/iOS)
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'health_channel', // Kanal ID
      'Sağlık Hatırlatıcıları', // Kanal Adı
      channelDescription: 'Su ve Yürüyüş hatırlatmaları',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF009688), // Teal rengi
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // İşte burası düzeltildi: Sadece .show kullanıyoruz, hatalı parametre yok.
    await _notificationsPlugin.show(
      0, // Bildirim ID
      title,
      body,
      platformDetails,
    );
  }

  // 3. Web İçin "Yukarıdan İnen" Simülasyon Bildirim
  void _showWebNotification(BuildContext context, String title, String body) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating, // Yüzen tip
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 150, // Ekranın en tepesine çıkar
          left: 20,
          right: 20,
        ),
        backgroundColor: Colors.teal.shade700,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Row(
          children: [
            const Icon(Icons.notifications_active, color: Colors.white),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(body, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}