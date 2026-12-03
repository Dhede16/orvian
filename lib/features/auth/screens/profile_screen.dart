import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/rbac_service.dart';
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
  Future<void> _forceSync() async {
    final result = await AppState().syncNow();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success ? AppColors.success : AppColors.error,
      ),
    );
  }

  Future<void> _logout() async {
    await AppState().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showManageMembersSheet(AppState state) {
    final canManage = RbacService.canManageOrg(state.currentUser.role);
    final nameCtrl = TextEditingController();
    final nimCtrl = TextEditingController();
    final divCtrl = TextEditingController();
    String selectedDiv = state.divisions.isNotEmpty ? state.divisions.first.name : 'Divisi PSDM';
    String selectedRole = 'Anggota';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          maxChildSize: 0.92,
          builder: (_, scrollCtrl) => ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Kelola Anggota & Divisi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  StatusBadge.blue('Kode: ${state.currentInviteCode}'),
                ],
              ),
              const SizedBox(height: 12),
              if (!canManage)
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Hanya Admin / Ketua UKM OLAHRAGA yang dapat mengubah peran anggota atau menambah divisi.',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF92400E)),
                  ),
                ),
              const Text('Daftar Divisi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: state.divisions
                    .map(
                      (d) => Chip(
                        label: Text(d.name, style: const TextStyle(fontSize: 11.5)),
                        onDeleted: canManage ? () {
                          state.removeDivision(d.id);
                          setSheetState(() {});
                        } : null,
                      ),
                    )
                    .toList(),
              ),
              if (canManage) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: divCtrl,
                        decoration: const InputDecoration(hintText: 'Nama divisi baru...', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (divCtrl.text.trim().isNotEmpty) {
                          state.addDivision(divCtrl.text);
                          divCtrl.clear();
                          setSheetState(() {});
                        }
                      },
                      child: const Text('Tambah'),
                    ),
                  ],
                ),
              ],
              const Divider(height: 24),
              const Text('Anggota Organisasi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              ...state.members.map(
                (m) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(m.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  subtitle: Text('${m.nim} • ${m.division} • ${m.role}', style: const TextStyle(fontSize: 11.5)),
                  trailing: canManage
                      ? PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'remove') {
                              state.removeMember(m.id);
                            } else {
                              state.updateMemberRole(m.id, role: value);
                            }
                            setSheetState(() {});
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'Admin / Ketua UKM OLAHRAGA', child: Text('Jadikan Admin / Ketua UKM OLAHRAGA')),
                            PopupMenuItem(value: 'Bendahara', child: Text('Jadikan Bendahara')),
                            PopupMenuItem(value: 'Ketua Divisi', child: Text('Jadikan Ketua Divisi')),
                            PopupMenuItem(value: 'Anggota', child: Text('Jadikan Anggota')),
                            PopupMenuItem(value: 'remove', child: Text('Keluarkan Anggota')),
                          ],
                        )
                      : null,
                ),
              ),
              if (canManage) ...[
                const Divider(height: 24),
                const Text('Tambah Anggota Baru', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Lengkap', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: nimCtrl, decoration: const InputDecoration(labelText: 'NIM', isDense: true)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedDiv,
                  items: state.divisions.map((d) => DropdownMenuItem(value: d.name, child: Text(d.name))).toList(),
                  onChanged: (v) => setSheetState(() => selectedDiv = v ?? selectedDiv),
                  decoration: const InputDecoration(labelText: 'Divisi', isDense: true),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  items: const [
                    DropdownMenuItem(value: 'Admin / Ketua UKM OLAHRAGA', child: Text('Admin / Ketua UKM OLAHRAGA')),
                    DropdownMenuItem(value: 'Bendahara', child: Text('Bendahara')),
                    DropdownMenuItem(value: 'Ketua Divisi', child: Text('Ketua Divisi')),
                    DropdownMenuItem(value: 'Anggota', child: Text('Anggota')),
                  ],
                  onChanged: (v) => setSheetState(() => selectedRole = v ?? 'Anggota'),
                  decoration: const InputDecoration(labelText: 'Peran', isDense: true),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    state.addMember(
                      name: nameCtrl.text,
                      nim: nimCtrl.text,
                      division: selectedDiv,
                      role: selectedRole,
                    );
                    nameCtrl.clear();
                    nimCtrl.clear();
                    setSheetState(() {});
                  },
                  child: const Text('Simpan Anggota'),
                ),
              ],
            ],
          ),
        ),
      ),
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
                                  Text('Status Sinkronisasi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                                  Text('Sinkronisasi Data Organisasi', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                          StatusBadge.blue(state.syncStatusLabel),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.schedule_rounded, size: 13, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                '${state.lastSync} • ${state.pendingSyncCount} Pending',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            onPressed: state.isSyncing ? null : _forceSync,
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
                    _buildActivityStat(
                      'Rapat',
                      '${(state.attendancePercent * 100).round()}%',
                      '${state.attendancePresent}/${state.attendanceTotal} Hadir',
                      Icons.meeting_room_outlined,
                      const Color(0xFFEFF6FF),
                      AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    _buildActivityStat(
                      'Iuran Kas',
                      state.duesList.isEmpty ? '-' : '${state.duesList.where((d) => d.status == 'Lunas').length}/${state.duesList.length}',
                      state.duesPeriod,
                      Icons.payments_outlined,
                      const Color(0xFFDCFCE7),
                      const Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 8),
                    _buildActivityStat(
                      'Aset',
                      '${state.inventory.fold<int>(0, (s, i) => s + i.borrowedUnits)} Unit',
                      'Dipinjam',
                      Icons.devices_other_rounded,
                      const Color(0xFFEFF6FF),
                      AppColors.primary,
                    ),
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
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: state.currentInviteCode));
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Kode undangan ${state.currentInviteCode} disalin ke clipboard.'),
                                ),
                              );
                            },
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
                      Text('Total ${state.members.length} Pengurus Aktif', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 12),

                      if (state.members.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Text('Belum ada data anggota tersinkron.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        )
                      else
                        ...state.members.take(4).map((m) {
                          final initials = m.name.split(' ').where((e) => e.isNotEmpty).map((e) => e[0]).take(2).join();
                          final isMe = m.name == state.currentUser.name;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildMemberRow(initials, m.name, isMe ? 'Anda' : null, m.role, isMe),
                          );
                        }),
                      const SizedBox(height: 4),

                      SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: OutlinedButton.icon(
                          onPressed: () => _showManageMembersSheet(state),
                          style: OutlinedButton.styleFrom(backgroundColor: const Color(0xFFEFF6FF), side: BorderSide.none),
                          icon: const Icon(Icons.group_add_outlined, size: 16, color: AppColors.primary),
                          label: Text(
                            'Kelola Semua Anggota (${state.members.length} Orang)',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 5. Preferensi & Notifikasi Realtime Supabase
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Preferensi & Notifikasi Aplikasi', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),

                      SwitchListTile(
                        value: state.notifRapatEnabled,
                        onChanged: (v) => state.setNotificationPrefs(rapat: v),
                        title: const Text('Notifikasi Rapat Mendadak', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        subtitle: const Text('Pengingat H-2 jam sebelum rapat dimulai', style: TextStyle(fontSize: 11)),
                        activeThumbColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: state.notifKasEnabled,
                        onChanged: (v) => state.setNotificationPrefs(kas: v),
                        title: const Text('Pengingat Kas & LPJ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        subtitle: const Text('Pemberitahuan tenggat iuran dan draf laporan', style: TextStyle(fontSize: 11)),
                        activeThumbColor: AppColors.primary,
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
                              children: [
                                const Icon(Icons.account_balance_rounded, size: 16, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Text(
                                  'Organisasi Aktif: ${state.currentOrg}',
                                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () {
                                final nextOrg = state.organizations.firstWhere(
                                  (o) => o.id != state.currentOrgId,
                                  orElse: () => state.organizations.first,
                                );
                                state.switchOrganization(nextOrg);
                              },
                              child: const Text('Ganti', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                        children: [
                          const Text('Log Aktivitas Terakhir (Audit UM-10)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                          Text('${state.activityLogs.length} Catatan', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (state.activityLogs.isEmpty)
                        const Text('Belum ada aktivitas tercatat.', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary))
                      else
                        ...state.activityLogs.take(4).map(
                        (log) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 5),
                                child: CircleAvatar(radius: 3, backgroundColor: AppColors.primary),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${log.actorName}: ${log.action}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                                    Text('${log.timeText} • ${log.detail}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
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

