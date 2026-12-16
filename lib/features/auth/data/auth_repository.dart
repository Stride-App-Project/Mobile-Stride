import 'dart:async';
import '../../../core/services/api_service.dart';
import '../domain/app_user.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();

  AppUser? currentUser;

  bool get isAuthenticated =>
      currentUser != null && ApiService.instance.authToken != null;

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final data = await ApiService.instance.register(
        name: name,
        email: email,
        password: password,
      );

      final userJson = data['user'] as Map<String, dynamic>? ?? {};
      final user = AppUser.fromJson(userJson);
      currentUser = user;
      return user;
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw AuthException('Gagal terhubung ke server. Periksa koneksi internet backend.');
    }
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final data = await ApiService.instance.login(
        email: email,
        password: password,
      );

      final userJson = data['user'] as Map<String, dynamic>? ?? {};
      var user = AppUser.fromJson(userJson);

      // Ambil data profil lengkap dari GET /me
      try {
        final meData = await ApiService.instance.getMe();
        user = AppUser.fromJson(meData);
      } catch (_) {}

      currentUser = user;
      return user;
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw AuthException('Gagal terhubung ke server. Periksa koneksi internet backend.');
    }
  }

  Future<AppUser?> fetchProfile() async {
    if (ApiService.instance.authToken == null) return null;
    try {
      final meData = await ApiService.instance.getMe();
      currentUser = AppUser.fromJson(meData);
      return currentUser;
    } catch (_) {
      return currentUser;
    }
  }

  void logout() {
    currentUser = null;
    ApiService.instance.authToken = null;
  }
}
