class Validators {
  Validators._();

  static String? required(String? v, {String label = 'Kolom ini'}) {
    if (v == null || v.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  /// Backend: min=2, max=100
  static String? name(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Nama wajib diisi';
    if (t.length < 2) return 'Nama minimal 2 karakter';
    if (t.length > 100) return 'Nama maksimal 100 karakter';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Format email tidak valid';
  }

  /// Backend: min=6, max=72 (batas bcrypt). Di aplikasi minimal 8.
  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password wajib diisi';
    if (v.length < 8) return 'Password minimal 8 karakter';
    if (v.length > 72) return 'Password maksimal 72 karakter';
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Konfirmasi password wajib diisi';
    if (v != original) return 'Password tidak sama';
    return null;
  }


  /// Angka desimal (boleh koma atau titik) dalam rentang [min, max]
  static String? number(
      String? v, {
        required String label,
        required double min,
        required double max,
      }) {
    final t = (v ?? '').trim().replaceAll(',', '.');
    if (t.isEmpty) return '$label wajib diisi';
    final n = double.tryParse(t);
    if (n == null) return '$label tidak valid';
    if (n < min || n > max) {
      return '$label harus antara ${min.toStringAsFixed(0)} dan ${max.toStringAsFixed(0)}';
    }
    return null;
  }
}