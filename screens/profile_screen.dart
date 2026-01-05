// lib/screens/profile_screen.dart

import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ... Controllerlar aynı ...
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _diseasesController = TextEditingController();
  final TextEditingController _medsController = TextEditingController();
  String? _selectedBloodType; 
  final List<String> _bloodTypes = ['A Rh+', 'A Rh-', 'B Rh+', 'B Rh-', 'AB Rh+', 'AB Rh-', '0 Rh+', '0 Rh-'];
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final stream = _firestoreService.getUserProfile();
    final snapshot = await stream.first;
    if (snapshot.exists) {
      final data = snapshot.data() as Map<String, dynamic>?;
      if (data != null) {
        if (data.containsKey('height')) _heightController.text = data['height'].toString();
        if (data.containsKey('weight')) _weightController.text = data['weight'].toString();
        if (data.containsKey('diseases')) _diseasesController.text = data['diseases'];
        if (data.containsKey('medications')) _medsController.text = data['medications'];
        if (data.containsKey('bloodType')) setState(() => _selectedBloodType = data['bloodType']);
      }
    }
  }

  Future<void> _saveProfile() async {
    // ... Kayıt mantığı aynı ...
    if (_heightController.text.isEmpty || _weightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen boy ve kilo giriniz.")));
      return;
    }
    setState(() => _isLoading = true);
    try {
      await _firestoreService.updateUserProfile(
        height: int.parse(_heightController.text),
        weight: int.parse(_weightController.text),
        bloodType: _selectedBloodType,
        diseases: _diseasesController.text.trim(),
        medications: _medsController.text.trim(),
      );
      if (_passwordController.text.isNotEmpty) {
        if (_passwordController.text.length < 6) throw Exception("Şifre en az 6 karakter olmalı.");
        await _authService.currentUser?.updatePassword(_passwordController.text.trim());
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bilgiler güncellendi!"), backgroundColor: Colors.green));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: ${e.toString()}"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF3949AB), // Indigo
      appBar: AppBar(
        title: const Text("VitalFit Kimlik"), // Başlık değişti
        backgroundColor: const Color(0xFF3949AB),
        elevation: 0,
      ),
      body: Container(
        height: height, 
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF3949AB), // Indigo (Koyu)
              Color(0xFFC5CAE9), // Indigo (Açık)
            ],
            stops: [0.0, 0.7],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // --- AVATAR DEĞİŞİKLİĞİ: Karemsi ve Altın Kenarlı ---
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle, // Yuvarlak değil kare
                  borderRadius: BorderRadius.circular(25), // Köşeleri yumuşatılmış
                  border: Border.all(color: Colors.amber, width: 3), // ALTIN RENGİ ÇERÇEVE
                  color: const Color(0xFF3949AB),
                ),
                padding: const EdgeInsets.all(5),
                child: const Icon(Icons.account_box, size: 70, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                _authService.currentUser?.email ?? "", 
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)
              ),
              
              const SizedBox(height: 30),
              
              const Align(alignment: Alignment.centerLeft, child: Text("Vücut Analizi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: _heightController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Boy (cm)", suffixText: "cm"))),
                  const SizedBox(width: 15),
                  Expanded(child: TextField(controller: _weightController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Kilo (kg)", suffixText: "kg"))),
                ],
              ),

              const SizedBox(height: 30),

              // Acil Durum Kartı (Kırmızı kalabilir, uluslararası renk)
              Card(
                color: Colors.red.shade50,
                elevation: 5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.red.shade200)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: Colors.red), // Farklı İkon
                          SizedBox(width: 10),
                          Text("Acil Durum & Sağlık", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        value: _selectedBloodType,
                        decoration: const InputDecoration(labelText: "Kan Grubu", fillColor: Colors.white, filled: true),
                        items: _bloodTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                        onChanged: (val) => setState(() => _selectedBloodType = val),
                      ),
                      const SizedBox(height: 15),
                      TextField(controller: _diseasesController, maxLines: 2, decoration: const InputDecoration(labelText: "Hastalıklar", fillColor: Colors.white, filled: true)),
                      const SizedBox(height: 15),
                      TextField(controller: _medsController, maxLines: 2, decoration: const InputDecoration(labelText: "İlaçlar", fillColor: Colors.white, filled: true)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Align(alignment: Alignment.centerLeft, child: Text("Hesap Ayarları", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54))),
              const SizedBox(height: 10),
              TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Yeni Şifre", prefixIcon: Icon(Icons.password))),

              const SizedBox(height: 30),
              
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _saveProfile, child: const Text("PROFİLİ KAYDET"))),
              const SizedBox(height: 20),
              TextButton.icon(
                onPressed: () { _authService.signOut(); Navigator.pop(context); },
                icon: const Icon(Icons.exit_to_app, color: Colors.red), // Farklı çıkış ikonu
                label: const Text("Oturumu Kapat", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}