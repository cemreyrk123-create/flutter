// lib/models/health_record.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class HealthRecord {
  final String id;
  final int systolic; // Büyük Tansiyon
  final int diastolic; // Küçük Tansiyon
  final int pulse;     // Nabız
  final DateTime date; // Ölçüm Zamanı

  HealthRecord({
    required this.id,
    required this.systolic,
    required this.diastolic,
    required this.pulse,
    required this.date,
  });

  // 1. Firebase'den gelen veriyi (Map) Dart objesine çevir
  factory HealthRecord.fromMap(Map<String, dynamic> map, String docId) {
    return HealthRecord(
      id: docId,
      systolic: map['systolic'] ?? 0,
      diastolic: map['diastolic'] ?? 0,
      pulse: map['pulse'] ?? 0,
      // Firebase Timestamp'i DateTime'a çeviriyoruz
      date: (map['date'] as Timestamp).toDate(),
    );
  }

  // 2. Dart objesini Firebase'e göndermek için Map'e çevir
  Map<String, dynamic> toMap() {
    return {
      'systolic': systolic,
      'diastolic': diastolic,
      'pulse': pulse,
      'date': Timestamp.fromDate(date),
    };
  }
}