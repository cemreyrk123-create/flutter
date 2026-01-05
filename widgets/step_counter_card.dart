// lib/widgets/step_counter_card.dart

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Web kontrolü için
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:percent_indicator/linear_percent_indicator.dart'; // Bar için
import 'package:cloud_firestore/cloud_firestore.dart'; // Hedefi çekmek için
import '../services/firestore_service.dart';

class StepCounterCard extends StatefulWidget {
  const StepCounterCard({super.key});

  @override
  State<StepCounterCard> createState() => _StepCounterCardState();
}

class _StepCounterCardState extends State<StepCounterCard> {
  String _stepStatus = "Başlatılıyor...";
  int _steps = 0;
  final FirestoreService _service = FirestoreService();

  @override
  void initState() {
    super.initState();
    _initPedometer();
  }

  void _initPedometer() async {
    // 1. WEB KONTROLÜ
    if (kIsWeb) {
      setState(() => _stepStatus = "Web'de sensör çalışmaz.");
      // Web'de test edebilmek için manuel bir değer atayalım (İstersen silebilirsin)
      setState(() => _steps = 1250); 
      return;
    }

    // 2. İZİN İSTEME
    if (await Permission.activityRecognition.request().isGranted) {
      Pedometer.stepCountStream.listen((StepCount event) {
        if (mounted) {
          setState(() {
            _steps = event.steps;
            _stepStatus = "Sayılıyor...";
          });
          _service.updateSteps(_steps);
        }
      }).onError((error) {
        setState(() => _stepStatus = "Sensör Hatası: $error");
      });
    } else {
      setState(() => _stepStatus = "İzin verilmedi.");
    }
  }

  // Hedef Düzenleme Penceresi
  void _showEditGoalDialog(BuildContext context, int currentGoal) {
    final TextEditingController controller = TextEditingController(text: currentGoal.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Günlük Adım Hedefi"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: "Hedef (Örn: 5000)", border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("İptal")),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _service.updateStepGoal(int.parse(controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text("Kaydet"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Firestore'dan Hedefi Dinle
    return StreamBuilder<DocumentSnapshot>(
      stream: _service.getUserProfile(),
      builder: (context, snapshot) {
        int goal = 10000; // Varsayılan hedef
        
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data != null && data.containsKey('step_goal')) {
            goal = data['step_goal'];
          }
        }

        // Hesaplamalar
        double percent = (_steps / goal).clamp(0.0, 1.0);
        int calories = (_steps * 0.04).toInt();
        bool isGoalReached = _steps >= goal;

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // ÜST KISIM (Başlık ve Edit Butonu)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // İkon (Hedefe ulaşınca altın rengi olsun)
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isGoalReached ? Colors.amber.shade100 : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isGoalReached ? Icons.emoji_events : Icons.directions_run, 
                            color: isGoalReached ? Colors.amber[800] : Colors.orange, 
                            size: 28
                          ),
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Adım Sayacı", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(_stepStatus, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                    // Düzenle Butonu
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
                      onPressed: () => _showEditGoalDialog(context, goal),
                      tooltip: "Hedefi Düzenle",
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),

                // ORTA KISIM (Büyük Sayılar)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("$_steps", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
                        Text("/ $goal Adım", style: const TextStyle(fontSize: 14, color: Colors.grey)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text("🔥 $calories kcal", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange)),
                        Text("${(percent * 100).toInt()}% Tamamlandı", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    )
                  ],
                ),

                const SizedBox(height: 15),

                // ALT KISIM (Progress Bar)
                LinearPercentIndicator(
                  lineHeight: 12.0,
                  percent: percent,
                  barRadius: const Radius.circular(10),
                  backgroundColor: Colors.grey.shade200,
                  progressColor: isGoalReached ? Colors.green : Colors.orange,
                  animation: true,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}