// lib/screens/history_screen.dart

import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/health_record.dart';
import '../widgets/health_record_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, FirestoreService service, String docId) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Kaydı Sil"),
        content: const Text("Bu veriyi silmek istediğine emin misin?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Vazgeç")),
          TextButton(
            onPressed: () { service.deleteRecord(docId); Navigator.pop(context); },
            child: const Text("EVET, SİL", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFF3949AB),
      
      appBar: AppBar(
        title: const Text("Kayıt Günlüğü"), // Başlık değişti
        backgroundColor: const Color(0xFF3949AB),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3949AB), Color(0xFFC5CAE9)],
            stops: [0.0, 0.8],
          ),
        ),
        child: StreamBuilder<List<HealthRecord>>(
          stream: firestoreService.getRecords(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Henüz bir kayıt bulunamadı.", style: TextStyle(color: Colors.white)));
            }

            final records = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                return HealthRecordCard(
                  record: record,
                  onDelete: () => _confirmDelete(context, firestoreService, record.id),
                );
              },
            );
          },
        ),
      ),
    );
  }
}