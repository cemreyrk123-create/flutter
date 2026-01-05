// lib/widgets/blood_pressure_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/health_record.dart';

class BloodPressureChart extends StatelessWidget {
  final List<HealthRecord> records;

  const BloodPressureChart({super.key, required this.records});

  @override
  Widget build(BuildContext context) {
    // 1. Verileri Tarihe Göre Sırala (Eskiden Yeniye)
    // Grafikte zaman soldan sağa akar.
    final sortedRecords = List<HealthRecord>.from(records)
      ..sort((a, b) => a.date.compareTo(b.date));

    // 2. Sadece Son 10 Veriyi Göster (Grafik çok sıkışmasın)
    final displayList = sortedRecords.length > 10 
        ? sortedRecords.sublist(sortedRecords.length - 10) 
        : sortedRecords;

    // Veri yoksa veya azsa boş göster
    if (displayList.length < 2) {
      return Container(
        height: 200,
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: const Center(child: Text("Grafik için en az 2 kayıt gerekli.", style: TextStyle(color: Colors.grey))),
      );
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Tansiyon Analizi (Son 10 Ölçüm)", 
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal)),
            const SizedBox(height: 5),
            const Row(
              children: [
                Icon(Icons.circle, size: 10, color: Colors.redAccent),
                SizedBox(width: 5), Text("Büyük", style: TextStyle(fontSize: 12)),
                SizedBox(width: 15),
                Icon(Icons.circle, size: 10, color: Colors.blueAccent),
                SizedBox(width: 5), Text("Küçük", style: TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 20),
            
            // --- GRAFİK ALANI ---
            AspectRatio(
              aspectRatio: 1.5, // Genişlik/Yükseklik oranı
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    
                    // Alt Kısım (Tarihler)
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < displayList.length) {
                            // Sadece günü yaz (Örn: 22)
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                DateFormat('d').format(displayList[index].date),
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            );
                          }
                          return const Text('');
                        },
                        interval: 1, // Her noktada bir yazı
                      ),
                    ),
                    
                    // Sol Kısım (Değerler)
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 40, // 40, 80, 120, 160 diye gitsin
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.shade200)),
                  
                  // Çizgilerin Tanımı
                  lineBarsData: [
                    // Çizgi 1: Büyük Tansiyon (Kırmızı)
                    LineChartBarData(
                      spots: displayList.asMap().entries.map((e) {
                        return FlSpot(e.key.toDouble(), e.value.systolic.toDouble());
                      }).toList(),
                      isCurved: true, // Yumuşak dönüşler
                      color: Colors.redAccent,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: Colors.red.withOpacity(0.1)),
                    ),
                    
                    // Çizgi 2: Küçük Tansiyon (Mavi)
                    LineChartBarData(
                      spots: displayList.asMap().entries.map((e) {
                        return FlSpot(e.key.toDouble(), e.value.diastolic.toDouble());
                      }).toList(),
                      isCurved: true,
                      color: Colors.blueAccent,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: Colors.blue.withOpacity(0.1)),
                    ),
                  ],
                  
                  // Min/Max değerleri (Grafik düzgün dursun diye)
                  minY: 40, 
                  maxY: 200, 
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}