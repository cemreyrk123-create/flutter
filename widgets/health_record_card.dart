// lib/widgets/health_record_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/health_record.dart';

class HealthRecordCard extends StatelessWidget {
  final HealthRecord record;
  final VoidCallback onDelete; // React'teki "onClick" prop'u gibi

  const HealthRecordCard({
    super.key, 
    required this.record, 
    required this.onDelete
  });

  // Renk mantığı sadece bu componenti ilgilendirir
  Map<String, dynamic> _getStatus(int systolic, int diastolic) {
    if (systolic >= 140 || diastolic >= 90) {
      return {'color': Colors.red.shade100, 'iconColor': Colors.red};
    } else if ((systolic >= 120 && systolic < 140) || (diastolic >= 80 && diastolic < 90)) {
      return {'color': Colors.orange.shade100, 'iconColor': Colors.orange};
    } else {
      return {'color': Colors.green.shade100, 'iconColor': Colors.green};
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusInfo = _getStatus(record.systolic, record.diastolic);

    return Card(
      color: statusInfo['color'],
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(Icons.favorite, color: statusInfo['iconColor']),
        ),
        title: Text(
          "Tansiyon: ${record.systolic}/${record.diastolic}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("Nabız: ${record.pulse} BPM"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormat('dd/MM HH:mm').format(record.date),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: onDelete, // Tıklanınca üstteki fonksiyonu çalıştır
              child: const Icon(Icons.delete, color: Colors.redAccent),
            ),
          ],
        ),
      ),
    );
  }
}