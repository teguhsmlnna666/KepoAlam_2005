import 'package:firebase_auth/firebase_auth.dart';

/// Kontrak masuk dan daftar akun; widget hanya mengenal kontrak ini.
abstract interface class AuthService {
  Stream<String?> authStateChanges();

  String? get currentEmail;
  String? get currentUid;

  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> signOut();
}

/// Error masuk atau daftar dengan pesan siap tampil.
class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Mengubah kode error Firebase menjadi pesan Indonesia.
String authMessageFor(String code) => switch (code) {
      'invalid-email' => 'Format email tidak valid.',
      'user-disabled' => 'Akun ini dinonaktifkan.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Email atau password salah.',
      'email-already-in-use' => 'Email sudah terdaftar.',
      'weak-password' => 'Password minimal 6 karakter.',
      'network-request-failed' => 'Tidak ada koneksi internet.',
      'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
      'operation-not-allowed' =>
        'Login email/password belum diaktifkan di Firebase Console.',
      _ => 'Terjadi kesalahan ($code).',
    };

/// Masuk dan daftar akun memakai Firebase.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth])
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<String?> authStateChanges() =>
      _auth.authStateChanges().map((user) => user?.email);

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw AuthException(authMessageFor(e.code));
    }
  }

  @override
  Future<void> register(String email, String password) async {
    try {
      // Setelah akun dibuat, Firebase otomatis menganggap user sudah login
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(authMessageFor(e.code));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}