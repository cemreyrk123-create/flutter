// lib/screens/login_screen.dart

import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  void _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      await _authService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Hata: ${e.toString()}")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          height: size.height,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, // Soldan sağa bir akış verdik (Farklılık)
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1A237E), // Çok koyu Indigo
                Color(0xFF3949AB), // Normal Indigo
                Color(0xFF7986CB), // Açık Indigo
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- LOGO (Farklı İkon) ---
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2), // Şeffaf beyaz kutu
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.monitor_heart, size: 60, color: Colors.white),
                ),
                const SizedBox(height: 20),
                const Text(
                  "VitalFit", // YENİ İSİM
                  style: TextStyle(
                    fontSize: 32, 
                    fontWeight: FontWeight.w900, // Daha kalın font
                    color: Colors.white, 
                    letterSpacing: 2, // Harf aralığı açıldı
                  ),
                ),
                const Text(
                  "Kişisel Yaşam Koçunuz",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 40),

                // --- FORM KARTI ---
                Card(
                  elevation: 10,
                  shadowColor: const Color(0xFF1A237E).withOpacity(0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        const Text("Hoşgeldiniz", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF3949AB))),
                        const SizedBox(height: 25),
                        
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: "E-Posta Adresi",
                            prefixIcon: Icon(Icons.alternate_email, color: Color(0xFF3949AB)),
                          ),
                        ),
                        const SizedBox(height: 15),
                        
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: "Parola",
                            prefixIcon: Icon(Icons.vpn_key, color: Color(0xFF3949AB)),
                          ),
                        ),
                        const SizedBox(height: 25),
                        
                        _isLoading
                            ? const CircularProgressIndicator(color: Color(0xFF3949AB))
                            : SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF3949AB),
                                    padding: const EdgeInsets.symmetric(vertical: 15),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                  ),
                                  child: const Text("GİRİŞ YAP"),
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                  },
                  child: const Text(
                    "Hesabınız yok mu? Hemen Katılın", 
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, decoration: TextDecoration.underline, decorationColor: Colors.white)
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}