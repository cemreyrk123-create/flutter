// lib/widgets/water_tracking_card.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:percent_indicator/linear_percent_indicator.dart'; // Şık bar için
import '../services/firestore_service.dart';

class WaterTrackingCard extends StatelessWidget {
  final double targetLiters; // Hedef (Profil'den gelecek)

  const WaterTrackingCard({super.key, required this.targetLiters});

  @override
  Widget build(BuildContext context) {
    final FirestoreService service = FirestoreService();

    return StreamBuilder<DocumentSnapshot>(
      stream: service.getDailyStats(),
      builder: (context, snapshot) {
        // Veri yoksa (Günün ilk açılışı) 0 kabul et
        int currentWaterML = 0;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          currentWaterML = data['water'] ?? 0;
        }

        // Hesaplamalar
        double currentLiters = currentWaterML / 1000;
        double percent = (currentLiters / targetLiters).clamp(0.0, 1.0); // 0 ile 1 arası
        
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.local_drink, color: Colors.blue),
                        SizedBox(width: 8),
                        Text("Su Takibi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    Text(
                      "${currentLiters.toStringAsFixed(1)} / ${targetLiters.toStringAsFixed(1)} L",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blueAccent),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                // İlerleme Çubuğu
                LinearPercentIndicator(
                  lineHeight: 20.0,
                  percent: percent,
                  center: Text("${(percent * 100).toInt()}%", style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                  barRadius: const Radius.circular(10),
                  progressColor: Colors.blue,
                  backgroundColor: Colors.blue.shade50,
                  animation: true,
                ),
                const SizedBox(height: 15),
                // Butonlar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildButton(context, Icons.remove, -200, service),
                    const Text("200 ml", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    _buildButton(context, Icons.add, 200, service),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildButton(BuildContext context, IconData icon, int amount, FirestoreService service) {
    return Container(
      decoration: BoxDecoration(
        color: amount > 0 ? Colors.blue : Colors.red.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconButton(
        icon: Icon(icon, color: amount > 0 ? Colors.white : Colors.red),
        onPressed: () {
          service.updateWater(amount);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(amount > 0 ? "Su içildi! 💧" : "Düzeltme yapıldı."),
              duration: const Duration(milliseconds: 500),
              backgroundColor: Colors.blue,
            ),
          );
        },
      ),
    );
  }
}