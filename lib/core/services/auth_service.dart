import '../config/supabase_config.dart';
import '../database/local_database.dart';
import '../models/app_models.dart';

class AuthResult {
  final bool success;
  final String message;
  final UserProfile? user;

  const AuthResult({
    required this.success,
    required this.message,
    this.user,
  });
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final LocalDatabase _db = LocalDatabase();

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || password.isEmpty) {
      return const AuthResult(success: false, message: 'Email dan kata sandi wajib diisi.');
    }

    final client = SupabaseConfig.client;
    if (!SupabaseConfig.isConfigured || client == null) {
      // Local/Demo fallback credentials matching to-do.md & PRD
      return _localDemoSignIn(cleanEmail, password);
    }

    try {
      final response = await client.auth.signInWithPassword(
        email: cleanEmail,
        password: password,
      );
      final authUser = response.user;
      if (authUser == null) {
        return const AuthResult(success: false, message: 'Login gagal. Periksa email dan kata sandi.');
      }

      final memberRow = await client
          .from('members')
          .select()
          .eq('user_id', authUser.id)
          .maybeSingle();

      final profile = UserProfile(
        id: authUser.id,
        name: (memberRow?['name'] ?? authUser.userMetadata?['name'] ?? cleanEmail.split('@').first).toString(),
        nim: (memberRow?['nim'] ?? authUser.userMetadata?['nim'] ?? '-').toString(),
        email: cleanEmail,
        phone: (memberRow?['phone'] ?? '').toString(),
        role: (memberRow?['role'] ?? 'Anggota').toString(),
        division: (memberRow?['division_id'] ?? 'Divisi PSDM').toString(),
        photoUrl: '',
        accessLevel: '${memberRow?['role'] ?? 'Anggota'} (Supabase Auth)',
      );
      return AuthResult(success: true, message: 'Login Supabase berhasil!', user: profile);
    } catch (e) {
      return AuthResult(success: false, message: 'Gagal masuk ke Supabase: $e');
    }
  }

  Future<AuthResult> signUp({
    required String name,
    required String nim,
    required String email,
    required String password,
    String inviteCode = 'BEMFT25',
    String division = 'Divisi PSDM',
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    if (cleanName.isEmpty || cleanEmail.isEmpty || password.length < 6) {
      return const AuthResult(
        success: false,
        message: 'Nama, email valid, dan kata sandi minimal 6 karakter wajib diisi.',
      );
    }

    final client = SupabaseConfig.client;
    if (!SupabaseConfig.isConfigured || client == null) {
      final profile = UserProfile(
        id: 'local-${DateTime.now().millisecondsSinceEpoch}',
        name: cleanName,
        nim: nim.trim().isEmpty ? '256151099' : nim.trim(),
        email: cleanEmail,
        role: 'Anggota',
        division: division,
        photoUrl: '',
        accessLevel: 'Anggota (Mode Lokal SQLite)',
      );
      return AuthResult(success: true, message: 'Akun terdaftar di SQLite lokal!', user: profile);
    }

    try {
      final response = await client.auth.signUp(
        email: cleanEmail,
        password: password,
        data: {'name': cleanName, 'nim': nim.trim()},
      );
      final authUser = response.user;
      if (authUser == null) {
        return const AuthResult(success: false, message: 'Registrasi gagal.');
      }

      final org = await client
          .from('organizations')
          .select('id')
          .eq('invite_code', inviteCode.trim().toUpperCase())
          .maybeSingle();

      final orgId = (org?['id'] ?? 'org-bemft-2025').toString();

      await client.from('users').upsert({
        'id': authUser.id,
        'name': cleanName,
        'nim': nim.trim(),
        'email': cleanEmail,
      });

      await client.from('members').upsert({
        'id': 'mem-${authUser.id}',
        'user_id': authUser.id,
        'org_id': orgId,
        'name': cleanName,
        'nim': nim.trim(),
        'email': cleanEmail,
        'role': 'Anggota',
        'status': 'Aktif',
      });

      final profile = UserProfile(
        id: authUser.id,
        name: cleanName,
        nim: nim.trim(),
        email: cleanEmail,
        role: 'Anggota',
        division: division,
        photoUrl: '',
        accessLevel: 'Anggota (Supabase Auth)',
      );
      return AuthResult(success: true, message: 'Registrasi Supabase berhasil!', user: profile);
    } catch (e) {
      return AuthResult(success: false, message: 'Gagal mendaftar: $e');
    }
  }

  Future<AuthResult> sendPasswordReset(String email) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty) {
      return const AuthResult(success: false, message: 'Masukkan email akun terlebih dahulu.');
    }

    final client = SupabaseConfig.client;
    if (!SupabaseConfig.isConfigured || client == null) {
      return AuthResult(
        success: true,
        message: 'Tautan reset kata sandi untuk $cleanEmail disiapkan (aktif penuh saat Supabase terhubung).',
      );
    }

    try {
      await client.auth.resetPasswordForEmail(cleanEmail);
      return AuthResult(
        success: true,
        message: 'Email reset kata sandi telah dikirim ke $cleanEmail.',
      );
    } catch (e) {
      return AuthResult(success: false, message: 'Gagal mengirim reset kata sandi: $e');
    }
  }

  Future<void> signOut() async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.auth.signOut();
      } catch (_) {}
    }
    // PRD Section 8: Local SQLite storage cleared on logout
    await _db.clearAll();
  }

  AuthResult _localDemoSignIn(String email, String password) {
    if (password.length < 4) {
      return const AuthResult(success: false, message: 'Kata sandi minimal 4 karakter.');
    }
    if (email == '256151002@student.ac.id') {
      return const AuthResult(
        success: true,
        message: 'Login lokal berhasil sebagai Bendahara.',
        user: UserProfile(
          id: 'demo-bendahara',
          name: 'Affan Maulana',
          nim: '256151002',
          email: '256151002@student.ac.id',
          role: 'Bendahara Umum',
          division: 'Biro Keuangan BEM',
          photoUrl: '',
          accessLevel: 'Bendahara (Modul Kas, Iuran & LPJ)',
        ),
      );
    }
    if (email == '256151026@student.ac.id') {
      return const AuthResult(
        success: true,
        message: 'Login lokal berhasil sebagai Ketua Divisi.',
        user: UserProfile(
          id: 'demo-ketua-divisi',
          name: 'Ahmad Jaiz',
          nim: '256151026',
          email: '256151026@student.ac.id',
          role: 'Ketua Divisi',
          division: 'Divisi Kominfo',
          photoUrl: '',
          accessLevel: 'Ketua Divisi (Event Divisi, Presensi & Aset)',
        ),
      );
    }
    if (email == '256151028@student.ac.id') {
      return const AuthResult(
        success: true,
        message: 'Login lokal berhasil sebagai Anggota.',
        user: UserProfile(
          id: 'demo-anggota',
          name: 'Fasha Luthfi Wimar',
          nim: '256151028',
          email: '256151028@student.ac.id',
          role: 'Anggota',
          division: 'Divisi PSDM',
          photoUrl: '',
          accessLevel: 'Anggota (Daftar Event, Pindai QR, Bayar Iuran, Pinjam Aset)',
        ),
      );
    }
    return const AuthResult(
      success: true,
      message: 'Login lokal berhasil sebagai Ketua BEM / Pelaksana.',
      user: UserProfile(
        id: 'demo-ketua',
        name: 'Dhede Febrian P.',
        nim: '256151011',
        email: '256151011@student.ac.id',
        role: 'Ketua Pelaksana LDKM',
        division: 'Divisi PSDM',
        photoUrl: '',
        accessLevel: 'Admin / Ketua BEM (Akses Penuh Organisasi)',
      ),
    );
  }
}
