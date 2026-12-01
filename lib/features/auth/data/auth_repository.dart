import '../domain/app_user.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class _Account {
  const _Account(this.user, this.password);
  final AppUser user;
  final String password;
}

/// Autentikasi SEMENTARA (disimpan di memori, hilang saat aplikasi ditutup).
/// Nanti ganti isinya dengan Firebase / API, tanpa mengubah layar Masuk & Daftar.
class AuthRepository {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();

  // Akun demo bawaan, bisa langsung dipakai untuk Masuk
  final Map<String, _Account> _accounts = {
    'rina@stride.com': const _Account(
      AppUser(name: 'Rina', email: 'rina@stride.com'),
      'password123',
    ),
  };

  AppUser? currentUser;

  String _key(String email) => email.trim().toLowerCase();

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final key = _key(email);
    if (_accounts.containsKey(key)) {
      throw const AuthException('Email sudah terdaftar. Silakan masuk.');
    }
    final user = AppUser(name: name.trim(), email: key);
    _accounts[key] = _Account(user, password);
    currentUser = user;
    return user;
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final account = _accounts[_key(email)];
    if (account == null || account.password != password) {
      throw const AuthException('Email atau password salah.');
    }
    currentUser = account.user;
    return account.user;
  }

  void logout() => currentUser = null;
}