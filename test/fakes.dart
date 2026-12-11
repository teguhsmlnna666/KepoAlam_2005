import 'dart:async';

import 'package:kepoalam_2005/services/auth_service.dart';

/// Pengganti AuthService untuk tes: tanpa Firebase dan tanpa internet.
/// Password yang benar: "benar123".
class FakeAuthService implements AuthService {
  FakeAuthService({String? initialEmail}) : _email = initialEmail;

  String? _email;
  final _controller = StreamController<String?>.broadcast();

  @override
  Stream<String?> authStateChanges() async* {
    yield _email;
    yield* _controller.stream;
  }

  @override
  String? get currentEmail => _email;

  @override
  String? get currentUid => _email;

  @override
  Future<void> signIn(String email, String password) async {
    if (password != 'benar123') {
      throw AuthException('Email atau password salah.');
    }
    _email = email;
    _controller.add(email);
  }

  @override
  Future<void> register(String email, String password) async {
    _email = email;
    _controller.add(email);
  }

  @override
  Future<void> signOut() async {
    _email = null;
    _controller.add(null);
  }
}