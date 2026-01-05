import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // Firebase Auth instance'ı
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Anlık kullanıcıyı getir
  User? get currentUser => _auth.currentUser;

  // Kullanıcı durumunu dinle (Giriş yaptı mı, çıktı mı?)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // 1. Giriş Yap (Login)
  Future<User?> signIn({required String email, required String password}) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      return result.user;
    } catch (e) {
      rethrow; // Hatayı UI'da göstermek için fırlatıyoruz
    }
  }

  // 2. Kayıt Ol (Register)
  Future<User?> signUp({required String email, required String password}) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  // 3. Çıkış Yap (Sign Out)
  Future<void> signOut() async {
    await _auth.signOut();
  }
}