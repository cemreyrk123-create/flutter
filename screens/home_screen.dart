// lib/screens/home_screen.dart

import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import '../models/health_record.dart';
import 'profile_screen.dart';
import 'history_screen.dart';

// Widget'lar (Grafik widget'ını sildik, import etmiyoruz)
import '../widgets/health_summary_card.dart';
import '../widgets/health_record_card.dart';
import '../widgets/water_tracking_card.dart';
import '../widgets/step_counter_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NotificationService _notificationService = NotificationService();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _notificationService.init();
    _startHealthCheckTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startHealthCheckTimer() {
    _timer = Timer.periodic(const Duration(minutes: 30), (timer) {
      final now = DateTime.now();
      if (now.hour >= 10 && now.hour <= 23) {
        bool isWater = now.minute % 2 == 0;
        if (isWater) {
           _notificationService.showNotification(
            context, 
            title: "Su Hatırlatıcısı 💧", 
            body: "Sağlıklı kalmak için bir bardak su içmeyi unutma."
          );
        } else {
           _notificationService.showNotification(
            context, 
            title: "Hafif Yürüyüş Zamanı 👟", 
            body: "Uzun süre oturdun, biraz hareket etmeye ne dersin?"
          );
        }
      }
    });
  }

  Future<void> _confirmDelete(BuildContext context, FirestoreService service, String docId) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Kayıt Silinsin mi?"),
        content: const Text("Bu işlem geri alınamaz."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
          TextButton(
            onPressed: () { 
              service.deleteRecord(docId); 
              Navigator.pop(context); 
            },
            child: const Text("SİL", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      // YENİ RENK: Indigo
      backgroundColor: const Color(0xFF3949AB),
      
      appBar: AppBar(
        title: const Text("HealthFinalApp"), // Yeni İsim
        backgroundColor: const Color(0xFF3949AB), // Indigo
        elevation: 0, 
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active),
            tooltip: "Bildirim Test",
            onPressed: () {
              _notificationService.showNotification(
                context,
                title: "Deneme Bildirimi 🔔",
                body: "Uygulama başarıyla çalışıyor!",
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context, 
              MaterialPageRoute(builder: (_) => const ProfileScreen())
            ),
          )
        ],
      ),
      // GÖVDE: Indigo Gradient
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF3949AB), // Indigo (Koyu)
              Color(0xFFC5CAE9), // Indigo (Açık - Mora çalan beyaz)
            ],
            stops: [0.0, 0.6],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: [
            // 1. KISIM: Profil Verileri
            StreamBuilder<DocumentSnapshot>(
              stream: firestoreService.getUserProfile(),
              builder: (context, snapshot) {
                // ... Veri çekme mantığı aynı ...
                double waterTarget = 2.5;
                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  final weight = data['weight'] ?? 0;
                  if (weight > 0) waterTarget = weight * 0.033;
                }
                
                // DİKKAT: Burada sıralamayı değiştirdik
                return Column(
                  children: [
                    // En üstte Özet Kartı
                    HealthSummaryCard(snapshot: snapshot.data),
                    
                    // İkinci sırada ADIM SAYAR (Eskiden suydu)
                    const StepCounterCard(),

                    // Üçüncü sırada SU TAKİBİ (Eskiden adımdı)
                    WaterTrackingCard(targetLiters: waterTarget),
                  ],
                );
              },
            ),

            // 4. KISIM: Veriler (Grafik YOK)
            StreamBuilder<List<HealthRecord>>(
              stream: firestoreService.getRecords(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: Colors.white)));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("Kayıt bulunamadı.", style: TextStyle(color: Colors.white))));
                }

                final allRecords = snapshot.data!;
                final displayRecords = allRecords.take(5).toList();
                final hasMore = allRecords.length > 5;

                return Column(
                  children: [
                    // BURADA ARTIK GRAFİK YOK :)
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Son Kayıtlar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54)),
                          if (hasMore)
                            GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                              child: const Text("Tümünü Gör", style: TextStyle(color: Color(0xFF3949AB), fontWeight: FontWeight.bold)),
                            )
                        ],
                      ),
                    ),
                    ...displayRecords.map((record) {
                      return HealthRecordCard(
                        record: record,
                        onDelete: () => _confirmDelete(context, firestoreService, record.id),
                      );
                    }),
                    if (hasMore)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                          icon: const Icon(Icons.history, color: Color(0xFF3949AB)),
                          label: Text("Daha Fazla Gör (+${allRecords.length - 5})", style: const TextStyle(color: Color(0xFF3949AB))),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.8),
                            side: const BorderSide(color: Color(0xFF3949AB)),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        backgroundColor: const Color(0xFF3949AB), // Buton rengi de Indigo
        onPressed: () => _showAddDialog(context, firestoreService),
      ),
    );
  }

  void _showAddDialog(BuildContext context, FirestoreService service) {
    // ... Burası (Ekleme Modalı) aynı kalabilir ...
    final sysController = TextEditingController();
    final diaController = TextEditingController();
    final pulController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20, top: 20, left: 20, right: 20),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Ölçüm Ekle", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              TextFormField(controller: sysController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Büyük Tansiyon", border: OutlineInputBorder()), validator: (v) => (v!.isEmpty) ? 'Gerekli' : null),
              const SizedBox(height: 10),
              TextFormField(controller: diaController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Küçük Tansiyon", border: OutlineInputBorder()), validator: (v) => (v!.isEmpty) ? 'Gerekli' : null),
              const SizedBox(height: 10),
              TextFormField(controller: pulController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Nabız", border: OutlineInputBorder()), validator: (v) => (v!.isEmpty) ? 'Gerekli' : null),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () { if (formKey.currentState!.validate()) { service.addRecord(int.parse(sysController.text), int.parse(diaController.text), int.parse(pulController.text)); Navigator.pop(context); }}, child: const Text("KAYDET"))),
            ],
          ),
        ),
      ),
    );
  }
}