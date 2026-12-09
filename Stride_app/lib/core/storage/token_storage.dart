import '../../features/auth/domain/app_user.dart';

/// SEMENTARA: disimpan di memori (hilang saat aplikasi ditutup) supaya
/// tidak butuh plugin native. Nanti dikembalikan ke penyimpanan terenkripsi
/// (flutter_secure_storage) saat backend dipasang.
class TokenStorage {
  TokenStorage._();
  static final TokenStorage instance = TokenStorage._();

  String? _token;
  AppUser? _user;

  Future<void> save({required String token, required AppUser user}) async {
    _token = token;
    _user = user;
  }

  Future<String?> readToken() async => _token;

  Future<AppUser?> readUser() async => _user;

  Future<void> clear() async {
    _token = null;
    _user = null;
  }
}