import '../../../core/services/api_client.dart';
import '../../../core/services/api_service.dart' show ApiService;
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

  final _api = ApiClient.instance;
  AppUser? currentUser;

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _api.post('/auth/register', body: {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      }) as Map<String, dynamic>;

      final token = res['token']?.toString() ?? '';
      final userMap = (res['user'] as Map<String, dynamic>?) ?? {};
      _api.setToken(token);
      ApiService.instance.authToken = token;

      final user = AppUser(
        name: userMap['name']?.toString() ?? name.trim(),
        email: userMap['email']?.toString() ?? email.trim().toLowerCase(),
      );
      currentUser = user;
      return user;
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } catch (_) {
      throw const AuthException('Gagal terhubung ke server.');
    }
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _api.post('/auth/login', body: {
        'email': email.trim().toLowerCase(),
        'password': password,
      }) as Map<String, dynamic>;

      final token = res['token']?.toString() ?? '';
      final userMap = (res['user'] as Map<String, dynamic>?) ?? {};
      _api.setToken(token);
      ApiService.instance.authToken = token;

      final user = AppUser(
        name: userMap['name']?.toString() ?? 'Pengguna',
        email: userMap['email']?.toString() ?? email.trim().toLowerCase(),
      );
      currentUser = user;
      return user;
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } catch (_) {
      throw const AuthException('Gagal terhubung ke server.');
    }
  }

  void logout() {
    currentUser = null;
    _api.setToken(null);
    ApiService.instance.authToken = null;
  }
}