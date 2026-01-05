// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/health_record.dart';
import 'package:intl/intl.dart'; // Tarih formatı için

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Şu anki kullanıcının ID'sini al
  String? get _userId => _auth.currentUser?.uid;

  // 1. Veri Ekleme
  Future<void> addRecord(int sys, int dia, int pul) async {
    if (_userId == null) return;

    await _db.collection('users').doc(_userId).collection('records').add({
      'systolic': sys,
      'diastolic': dia,
      'pulse': pul,
      'date': FieldValue.serverTimestamp(), // Sunucu saati
    });
  }

  // 2. Verileri Getirme (Canlı Akış - Stream)
  Stream<List<HealthRecord>> getRecords() {
    if (_userId == null) return const Stream.empty();

    return _db
        .collection('users')
        .doc(_userId)
        .collection('records')
        .orderBy('date', descending: true) // En yenisi en üstte
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => HealthRecord.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // 3. Veri Silme (Opsiyonel ama iyi olur)
  Future<void> deleteRecord(String docId) async {
    if (_userId == null) return;
    await _db
        .collection('users')
        .doc(_userId)
        .collection('records')
        .doc(docId)
        .delete();
  }

  // lib/services/firestore_service.dart dosyasının içine, diğer metodların altına ekle:

  // 4. Kullanıcı Profil Bilgilerini Güncelle (Gelişmiş)
  Future<void> updateUserProfile({
    required int height,
    required int weight,
    String? bloodType,
    String? diseases,
    String? medications,
  }) async {
    if (_userId == null) return;

    // Verileri hazırlayalım
    final data = {
      'height': height,
      'weight': weight,
      'bloodType': bloodType, // Yeni: Kan Grubu
      'diseases': diseases, // Yeni: Hastalıklar
      'medications': medications, // Yeni: İlaçlar
    };

    // null olmayanları temizlemeye gerek yok, Firestore null gönderirse alanı silmez,
    // ama biz yine de var olanları güncelleyelim.
    await _db
        .collection('users')
        .doc(_userId)
        .set(data, SetOptions(merge: true));
  }

  // 5. Kullanıcı Profil Verisini Anlık Dinle
  Stream<DocumentSnapshot> getUserProfile() {
    if (_userId == null) return const Stream.empty();
    return _db.collection('users').doc(_userId).snapshots();
  }

  String get _todayDocId => DateFormat('yyyy-MM-dd').format(DateTime.now());

  // 6. Günlük İstatistikleri Getir (Su ve Adım)
  Stream<DocumentSnapshot> getDailyStats() {
    if (_userId == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(_userId)
        .collection('daily_stats')
        .doc(_todayDocId)
        .snapshots();
  }

  // 7. Su Ekleme / Çıkarma
  Future<void> updateWater(int amountML) async {
    if (_userId == null) return;
    final docRef = _db
        .collection('users')
        .doc(_userId)
        .collection('daily_stats')
        .doc(_todayDocId);

    // increment(amount) -> Mevcut değerin üzerine ekler (Atomik işlem)
    // set(..., SetOptions(merge: true)) -> Döküman yoksa oluşturur, varsa günceller
    await docRef.set({
      'water': FieldValue.increment(amountML),
      'last_updated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // 8. Adım Sayısını Güncelle
  Future<void> updateSteps(int steps) async {
    if (_userId == null) return;
    // Adım sayısını direkt yazıyoruz (sensörden gelen toplam değeri)
    await _db
        .collection('users')
        .doc(_userId)
        .collection('daily_stats')
        .doc(_todayDocId)
        .set({
          'steps': steps,
          'last_updated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  // 9. Adım Hedefini Güncelle
  Future<void> updateStepGoal(int goal) async {
    if (_userId == null) return;
    await _db.collection('users').doc(_userId).set({
      'step_goal': goal,
    }, SetOptions(merge: true));
  }
}
