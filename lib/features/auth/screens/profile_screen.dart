import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../core/widgets/status_badge.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _fcmRapat = true;
  bool _fcmKas = true;

  void _forceSync() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sinkronisasi SQLite ⇌ Firestore berhasil! 48 data tersinkron.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Profil Dan Pengaturan'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. User Profile Header Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: AppColors.primary,
                                child: Text(
                                  state.currentUser.name.split(' ').map((e) => e[0]).take(2).join(),
                                  style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(color: Color(0xFFF59E0B), shape: BoxShape.circle),
                                child: const Icon(Icons.star_rounded, size: 14, color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      state.currentUser.name,
                                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.verified_rounded, size: 16, color: AppColors.primary),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text('NIM: ${state.currentUser.nim}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    StatusBadge.blue(state.currentUser.role),
                                    StatusBadge.gray(state.currentUser.division),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Hak Akses Resmi Box
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.security_rounded, size: 18, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('HAK AKSES RESMI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.primary)),
                                  Text(state.currentUser.accessLevel, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Arsitektur Offline-First Sync Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8)),
                                child: const Icon(Icons.sync_alt_rounded, color: AppColors.primary, size: 18),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text('Arsitektur Offline-First', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                                  Text('SQLite Lokal ke Firebase Cloud', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                          StatusBadge.blue('Tersinkron Penuh'),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.schedule_rounded, size: 13, color: AppColors.textSecondary),
                              SizedBox(width: 4),
                              Text('Baru saja (09:42 WIB) • 48 Catatan', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: _forceSync,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 14),
                            label: const Text('Paksa Sinkron', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Ringkasan Keaktifan Saya
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Ringkasan Keaktifan Saya', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                    Text('Evaluasi Tengah Periode', style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    _buildActivityStat('Rapat', '92%', '12/13 Hadir', Icons.meeting_room_outlined, const Color(0xFFEFF6FF), AppColors.primary),
                    const SizedBox(width: 8),
                    _buildActivityStat('Iuran Kas', 'Lunas ✓', 'Nov 2025', Icons.payments_outlined, const Color(0xFFDCFCE7), const Color(0xFF16A34A)),
                    const SizedBox(width: 8),
                    _buildActivityStat('Aset', '1 Unit', 'Epson EB-X', Icons.devices_other_rounded, const Color(0xFFEFF6FF), AppColors.primary),
                  ],
                ),
                const SizedBox(height: 16),

                // 4. Divisi PSDM Member List
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.diversity_3_rounded, size: 18, color: AppColors.primary),
                              SizedBox(width: 8),
                              Text('Divisi PSDM', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                            ],
                          ),
                          OutlinedButton.icon(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFEFF6FF),
                              side: BorderSide.none,
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            icon: const Icon(Icons.share_outlined, size: 12, color: AppColors.primary),
                            label: const Text('Undang', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                          ),
                        ],
                      ),
                      const Text('Total 8 Pengurus Aktif', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 12),

                      _buildMemberRow('DF', 'Dhede Febrian P.', 'Anda', 'Ketua Pelaksana LDKM', true),
                      const SizedBox(height: 8),
                      _buildMemberRow('FL', 'Fasha Luthfi', null, 'Sekretaris Divisi', false),
                      const SizedBox(height: 8),
                      _buildMemberRow('AF', 'Affan Maulana', null, 'Bendahara Divisi', false),
                      const SizedBox(height: 8),
                      _buildMemberRow('AJ', 'Ahmad Jaiz', null, 'Koordinator Lapangan', false),
                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(backgroundColor: const Color(0xFFEFF6FF), side: BorderSide.none),
                          icon: const Icon(Icons.group_add_outlined, size: 16, color: AppColors.primary),
                          label: const Text('Kelola Semua Anggota (8 Orang)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 5. Preferensi & Notifikasi FCM
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Preferensi & Notifikasi FCM', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),

                      SwitchListTile(
                        value: _fcmRapat,
                        onChanged: (v) => setState(() => _fcmRapat = v),
                        title: const Text('Notifikasi Rapat Mendadak', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        subtitle: const Text('Push notification H-2 jam sebelum rapat', style: TextStyle(fontSize: 11)),
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: _fcmKas,
                        onChanged: (v) => setState(() => _fcmKas = v),
                        title: const Text('Pengingat Kas & LPJ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        subtitle: const Text('Pemberitahuan tenggat iuran dan draf laporan', style: TextStyle(fontSize: 11)),
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.account_balance_rounded, size: 16, color: AppColors.primary),
                                SizedBox(width: 8),
                                Text('Organisasi Aktif: BEM FT 2025', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                              ],
                            ),
                            const Text('Ganti', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 6. Log Aktivitas Terakhir (Audit UM-10)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('Log Aktivitas Terakhir (Audit UM-10)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                          Text('Riwayat', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          CircleAvatar(radius: 3, backgroundColor: AppColors.primary),
                          SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Menyetujui draf proposal LDKM 2025', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                                Text('Hari ini, 08:30 WIB • ID Transaksi #LDKM-091', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          CircleAvatar(radius: 3, backgroundColor: Color(0xFFF59E0B)),
                          SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Presensi Rapat Koordinasi PSDM', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                                Text('Kemarin, 19:15 WIB • Ruang Rapat 2', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 7. Logout Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB91C1C),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Keluar dari Akun ORVIAN', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 14),

                const Center(
                  child: Text('ORVIAN v1.0.0', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                ),
                const Center(
                  child: Text('Build Final Kelompok 1 - Pemrograman Mobile', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivityStat(String title, String val, String subtitle, IconData icon, Color bg, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(val, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
            Text(subtitle, style: const TextStyle(fontSize: 9.5, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberRow(String initials, String name, String? badge, String role, bool isCurrentUser) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isCurrentUser ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primary,
            child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    if (badge != null) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(color: const Color(0xFFDBEAFE), borderRadius: BorderRadius.circular(4)),
                        child: Text(badge, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ),
                    ],
                  ],
                ),
                Text(role, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (isCurrentUser)
            const Icon(Icons.shield_rounded, size: 16, color: AppColors.primary)
          else
            StatusBadge.gray('Aktif'),
        ],
      ),
    );
  }
}

