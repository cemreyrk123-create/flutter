// lib/widgets/health_summary_card.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/profile_screen.dart';

class HealthSummaryCard extends StatelessWidget {
  final DocumentSnapshot? snapshot;

  const HealthSummaryCard({super.key, required this.snapshot});

  // --- HESAPLAMA MANTIĞI (React'teki helper functionlar gibi) ---
  double _calculateBMI(int heightCm, int weightKg) {
    if (heightCm == 0) return 0;
    double heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  Map<String, dynamic> _getBMIStatus(double bmi) {
    if (bmi < 18.5) return {'text': 'Zayıf', 'color': Colors.blue, 'msg': 'Biraz kilo almalısın.'};
    if (bmi < 25) return {'text': 'İdeal Kilo', 'color': Colors.green, 'msg': 'Süper! Formunu koru.'};
    if (bmi < 30) return {'text': 'Fazla Kilolu', 'color': Colors.orange, 'msg': 'Dikkat! Egzersiz yapmalısın.'};
    return {'text': 'Obezite', 'color': Colors.red, 'msg': 'Lütfen bir uzmana danış.'};
  }

  double _calculateWater(int weightKg) {
    return weightKg * 0.033;
  }

  @override
  Widget build(BuildContext context) {
    // 1. Veri Yoksa Uyarı Göster
    if (snapshot == null || !snapshot!.exists) {
      return _buildWarning(context);
    }

    final data = snapshot!.data() as Map<String, dynamic>;
    final height = data['height'] ?? 0;
    final weight = data['weight'] ?? 0;

    if (height == 0 || weight == 0) return _buildWarning(context);

    // 2. Veri Varsa Kartı Çiz
    final bmi = _calculateBMI(height, weight);
    final bmiStatus = _getBMIStatus(bmi);
    final waterNeed = _calculateWater(weight);

    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // BMI Satırı
            Row(
              children: [
                Icon(Icons.accessibility_new, size: 40, color: bmiStatus['color']),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Vücut: ${bmiStatus['text']}", 
                          style: TextStyle(fontWeight: FontWeight.bold, color: bmiStatus['color'], fontSize: 16)),
                      Text("BMI: ${bmi.toStringAsFixed(1)} - ${bmiStatus['msg']}", 
                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                )
              ],
            ),
            const Divider(height: 20),
            // Su Satırı
            Row(
              children: [
                const Icon(Icons.water_drop, size: 40, color: Colors.blueAccent),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Günlük Su Hedefi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("${weight}kg için önerilen:", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                Text("${waterNeed.toStringAsFixed(1)} Lt", 
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent))
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarning(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          const Icon(Icons.info, color: Colors.blue),
          const SizedBox(width: 10),
          const Expanded(child: Text("Analiz için profilden Boy/Kilo giriniz.")),
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
            child: const Text("GİR"),
          )
        ],
      ),
    );
  }
}