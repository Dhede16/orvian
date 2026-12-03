import 'package:flutter/material.dart';
import '../../../core/services/rbac_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../core/models/app_models.dart';
import '../../../core/widgets/status_badge.dart';
import '../widgets/qr_attendance_sheet.dart';
import 'loan_form_screen.dart';
import 'qr_scanner_screen.dart';

class OperasionalScreen extends StatefulWidget {
  const OperasionalScreen({super.key});

  @override
  State<OperasionalScreen> createState() => _OperasionalScreenState();
}

class _OperasionalScreenState extends State<OperasionalScreen> {
  int _selectedSubTab = 0; // 0: Presensi & Absensi, 1: Inventaris & Logistik
  int _selectedInvCategory = 0; // 0: Semua, 1: Elektronik, 2: Sound System
  final TextEditingController _invSearchController = TextEditingController();

  @override
  void dispose() {
    _invSearchController.dispose();
    super.dispose();
  }

  void _showQrSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const QrAttendanceSheet(),
    );
  }

  Future<void> _scanPresenceQr(AppState state) async {
    final active = state.activeAttendanceSession;
    if (active == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada sesi presensi yang sedang berlangsung.')),
      );
      return;
    }
    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => QrScannerScreen(
          title: 'Pindai QR Presensi',
          demoValue: active.qrToken,
        ),
      ),
    );
    if (scanned == null || !mounted) return;
    state.recordAttendance(state.currentUser.name, state.currentUser.division);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Presensi QR ($scanned) berhasil terekam untuk ${state.currentUser.name}!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _showPermitDialog(AppState state) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajukan Izin Tidak Hadir (PR-07)'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(hintText: 'Masukkan alasan izin sebelum rapat...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (reasonCtrl.text.trim().isEmpty) return;
              state.submitAttendancePermit(
                memberName: state.currentUser.name,
                division: state.currentUser.division,
                reason: reasonCtrl.text.trim(),
              );
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pengajuan izin berhasil dicatat!')),
              );
            },
            child: const Text('Kirim Izin'),
          ),
        ],
      ),
    );
  }

  void _showNewSessionDialog(AppState state) {
    if (!RbacService.canOpenAttendance(state.currentUser.role)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hanya Admin atau Ketua Divisi yang dapat membuka sesi presensi.'), backgroundColor: AppColors.error),
      );
      return;
    }
    final titleCtrl = TextEditingController();
    final roomCtrl = TextEditingController(text: 'Ruang Rapat UKM OLAHRAGA');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buka Sesi Presensi Baru (PR-01)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Nama Rapat / Kegiatan')),
            const SizedBox(height: 8),
            TextField(controller: roomCtrl, decoration: const InputDecoration(labelText: 'Ruang / Lokasi')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              state.openAttendanceSession(title: titleCtrl.text, room: roomCtrl.text);
              Navigator.of(ctx).pop();
            },
            child: const Text('Buka Sesi'),
          ),
        ],
      ),
    );
  }

  void _showArchiveSheet(AppState state) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Arsip Sesi Presensi (PR-06)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...state.attendanceSessions.map(
              (s) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history_rounded, color: AppColors.primary),
                title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                subtitle: Text('${s.scheduleText} • ${s.room}', style: const TextStyle(fontSize: 11.5)),
                trailing: StatusBadge.blue(s.status),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReturnVerifyDialog(AppState state, InventoryItem item) {
    if (!RbacService.canVerifyLoanReturn(state.currentUser.role)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hanya Admin / Ketua Divisi yang dapat memverifikasi pengembalian.'), backgroundColor: AppColors.error),
      );
      return;
    }
    String selectedCondition = 'Baik';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text('Cek Form Pengembalian • ${item.code}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Aset: ${item.name} (${item.borrowedUnits} unit)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedCondition,
                items: const [
                  DropdownMenuItem(value: 'Baik', child: Text('Baik (Siap Dipinjam)')),
                  DropdownMenuItem(value: 'Rusak ringan', child: Text('Rusak ringan')),
                  DropdownMenuItem(value: 'Rusak berat', child: Text('Rusak berat (Kunci Aset)')),
                  DropdownMenuItem(value: 'Hilang', child: Text('Hilang (Kunci Aset)')),
                ],
                onChanged: (v) => setDlg(() => selectedCondition = v ?? 'Baik'),
                decoration: const InputDecoration(labelText: 'Kondisi Fisik Saat Kembali (IN-05)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                state.returnAsset(item.code, returnCondition: selectedCondition);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Pengembalian ${item.name} ($selectedCondition) terverifikasi!')),
                );
              },
              child: const Text('Verifikasi'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAllLoansSheet(AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Riwayat & Peminjaman Aktif (IN-07)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...state.loanRecords.map(
              (loan) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${loan.itemName} (${loan.units} unit)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                subtitle: Text('${loan.borrowerName} • ${loan.division} • Tenggat: ${loan.deadline}', style: const TextStyle(fontSize: 11.5)),
                trailing: StatusBadge(
                  label: loan.status,
                  backgroundColor: loan.status == 'Dikembalikan'
                      ? const Color(0xFFDCFCE7)
                      : (loan.status == 'Perlu ditinjau' ? const Color(0xFFFEE2E2) : const Color(0xFFFEF3C7)),
                  textColor: loan.status == 'Dikembalikan'
                      ? const Color(0xFF166534)
                      : (loan.status == 'Perlu ditinjau' ? const Color(0xFF991B1B) : const Color(0xFF92400E)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddAssetDialog(AppState state) {
    final codeCtrl = TextEditingController(text: 'IN-0${state.inventory.length + 1}');
    final nameCtrl = TextEditingController();
    final unitsCtrl = TextEditingController(text: '2');
    final locCtrl = TextEditingController(text: 'Gudang UKM OLAHRAGA');
    String selectedCat = 'Elektronik';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Tambah Aset Inventaris (IN-01)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Kode Aset')),
                const SizedBox(height: 8),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama & Model Aset')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedCat,
                  items: const [
                    DropdownMenuItem(value: 'Elektronik', child: Text('Elektronik')),
                    DropdownMenuItem(value: 'Sound System', child: Text('Sound System')),
                    DropdownMenuItem(value: 'Komunikasi', child: Text('Komunikasi')),
                    DropdownMenuItem(value: 'Dokumentasi', child: Text('Dokumentasi')),
                    DropdownMenuItem(value: 'Kelistrikan', child: Text('Kelistrikan')),
                  ],
                  onChanged: (v) => setDlg(() => selectedCat = v ?? 'Elektronik'),
                  decoration: const InputDecoration(labelText: 'Kategori'),
                ),
                const SizedBox(height: 8),
                TextField(controller: unitsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Jumlah Unit')),
                const SizedBox(height: 8),
                TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Lokasi Penyimpanan')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final total = int.tryParse(unitsCtrl.text) ?? 1;
                state.addInventoryItem(
                  InventoryItem(
                    code: codeCtrl.text.trim(),
                    name: nameCtrl.text.trim(),
                    category: selectedCat,
                    totalUnits: total,
                    availableUnits: total,
                    condition: 'Baik',
                    location: locCtrl.text.trim(),
                  ),
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('Simpan Aset'),
            ),
          ],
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
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top SubTab Toggle: Presensi & Absensi vs Inventaris & Logistik
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FA),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedSubTab = 0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedSubTab == 0 ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _selectedSubTab == 0
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.badge_outlined,
                                  size: 16,
                                  color: _selectedSubTab == 0 ? AppColors.primary : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                  'Presensi & Absensi',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: _selectedSubTab == 0 ? AppColors.primary : AppColors.textSecondary,
                                  ),
                                ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedSubTab = 1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _selectedSubTab == 1 ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: _selectedSubTab == 1
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.06),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: 16,
                                  color: _selectedSubTab == 1 ? AppColors.primary : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Inventaris & Logistik',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: _selectedSubTab == 1 ? AppColors.primary : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Render SubTab View
                if (_selectedSubTab == 0) _buildPresensiView(state) else _buildInventarisView(state),
              ],
            ),
          ),
        );
      },
    );
  }

  // SUBTAB 1: PRESENSI & ABSENSI
  Widget _buildPresensiView(AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Live Session Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusBadge.amber(
                    state.activeAttendanceSession == null ? 'Belum Ada Sesi' : 'Sedang Berlangsung',
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.groups_rounded, color: AppColors.primary, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Text(
                state.activeAttendanceSession?.title ?? 'Belum ada sesi presensi aktif',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),

              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Icon(Icons.schedule_rounded, size: 14, color: AppColors.textSecondary),
                  Text(state.activeAttendanceSession?.scheduleText ?? '-', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const Text('•', style: TextStyle(color: AppColors.textSecondary)),
                  const Icon(Icons.meeting_room_outlined, size: 14, color: AppColors.textSecondary),
                  Text(state.activeAttendanceSession?.room ?? '-', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 14),

              // Progress Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Tingkat Kehadiran Anggota',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${(state.attendancePercent * 100).round()}%',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: state.attendancePercent,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              const SizedBox(height: 14),

              // 3 Status metrics
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              CircleAvatar(radius: 3, backgroundColor: AppColors.primary),
                              SizedBox(width: 4),
                              Text('Hadir', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text('${state.attendancePresent}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              CircleAvatar(radius: 3, backgroundColor: Color(0xFFF59E0B)),
                              SizedBox(width: 4),
                              Text('Izin', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text('${state.attendancePermit}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              CircleAvatar(radius: 3, backgroundColor: Color(0xFFDC2626)),
                              SizedBox(width: 4),
                              Text('Alpha', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text('${state.attendanceAlpha}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 2 Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: state.activeAttendanceSession == null ? null : _showQrSheet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                      label: const Text('Buka QR Presensi', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _scanPresenceQr(state),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                      label: const Text('Pindai QR Hadir', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showPermitDialog(state),
                      icon: const Icon(Icons.edit_note_rounded, size: 16),
                      label: const Text('Ajukan Izin', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showNewSessionDialog(state),
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                      label: const Text('Sesi Baru', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Riwayat Presensi Terakhir Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Riwayat Presensi Terakhir',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            GestureDetector(
              onTap: () => _showArchiveSheet(state),
              child: const Text('Lihat Arsip', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (state.archivedAttendanceSessions.isEmpty)
          const Text('Belum ada arsip presensi.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary))
        else
          ...state.archivedAttendanceSessions.map(
          (ses) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildHistoryCard(
              icon: Icons.event_note_rounded,
              iconBg: const Color(0xFFEFF6FF),
              iconColor: AppColors.primary,
              title: ses.title,
              subtitle: '${ses.scheduleText} • ${ses.room}',
              badgeText: ses.status,
              badgeBg: const Color(0xFFEFF6FF),
              badgeColor: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // SUBTAB 2: INVENTARIS & LOGISTIK
  Widget _buildInventarisView(AppState state) {
    final query = _invSearchController.text.trim().toLowerCase();
    final filteredItems = state.inventory.where((item) {
      final matchesCategory = _selectedInvCategory == 0 ||
          (_selectedInvCategory == 1 && item.category == 'Elektronik') ||
          (_selectedInvCategory == 2 && item.category == 'Sound System');
      final matchesQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.code.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
    final totalUnits = state.inventory.fold<int>(0, (sum, item) => sum + item.totalUnits);
    final availableUnits = state.inventory.fold<int>(0, (sum, item) => sum + item.availableUnits);
    final borrowedUnits = state.inventory.fold<int>(0, (sum, item) => sum + item.borrowedUnits);
    final serviceUnits = state.inventory.where((item) => item.isLocked).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Offline-Ready Status Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 3.5,
                    backgroundColor: state.syncStatusLabel == 'Sudah tersinkronisasi'
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    state.syncStatusLabel,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.sync_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(state.lastSync, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Section Ringkasan Status Aset
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(Icons.bar_chart_rounded, size: 18, color: AppColors.primary),
                SizedBox(width: 6),
                Text('Ringkasan Status Aset', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800)),
              ],
            ),
            StatusBadge.gray('Regulasi IN-01/07'),
          ],
        ),
        const SizedBox(height: 12),

        // 4 Grid Stats (2x2)
        Row(
          children: [
            _buildStatCard('Total Aset', '$totalUnits', 'Unit', Icons.inventory_2_outlined, const Color(0xFFEFF6FF), AppColors.primary),
            const SizedBox(width: 10),
            _buildStatCard('Tersedia', '$availableUnits', 'Unit', Icons.check_circle_outline_rounded, const Color(0xFFDCFCE7), const Color(0xFF16A34A)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildStatCard('Dipinjam', '$borrowedUnits', 'Unit', Icons.schedule_rounded, const Color(0xFFFEF3C7), const Color(0xFFD97706)),
            const SizedBox(width: 10),
            _buildStatCard('Perlu Servis', '$serviceUnits', 'Unit', Icons.build_outlined, const Color(0xFFFEE2E2), const Color(0xFFDC2626)),
          ],
        ),
        const SizedBox(height: 16),

        // 2 Action Cards: Form Pinjam Aset & Cek Pengembalian
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoanFormScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Icon(Icons.assignment_add, color: Colors.white, size: 20),
                      SizedBox(height: 10),
                      Text('LAYANAN IN-02', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white70)),
                      SizedBox(height: 2),
                      Text('Form Pinjam Aset', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () => _showAllLoansSheet(state),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Icon(Icons.fact_check_outlined, color: Colors.white, size: 20),
                      SizedBox(height: 10),
                      Text('INSPEKSI IN-04', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white70)),
                      SizedBox(height: 2),
                      Text('Cek Pengembalian', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Search Bar + Aset Baru
        Row(
          children: [
            Expanded(
              child: Container(
                height: 42,
                decoration: BoxDecoration(color: const Color(0xFFEFF4FA), borderRadius: BorderRadius.circular(12)),
                child: TextField(
                  controller: _invSearchController,
                  style: const TextStyle(fontSize: 13),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.textSecondary),
                    hintText: 'Cari nama alat / ID aset...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Pindai QR Aset (IN-09)',
              icon: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.primary),
              onPressed: () async {
                final code = await Navigator.of(context).push<String>(
                  MaterialPageRoute(
                    builder: (_) => const QrScannerScreen(
                      title: 'Pindai Barcode / QR Aset',
                      demoValue: 'IN-04',
                    ),
                  ),
                );
                if (code == null || !mounted) return;
                final found = state.inventory.where((i) => i.code == code).toList();
                if (found.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Aset $code tidak ditemukan.')));
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => LoanFormScreen(initialAsset: found.first)),
                  );
                }
              },
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddAssetDialog(state),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                foregroundColor: AppColors.primary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Aset Baru', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildInvFilterChip(0, 'Semua (${state.inventory.length})'),
              const SizedBox(width: 8),
              _buildInvFilterChip(1, 'Elektronik (${state.inventory.where((item) => item.category == 'Elektronik').length})'),
              const SizedBox(width: 8),
              _buildInvFilterChip(2, 'Sound System (${state.inventory.where((item) => item.category == 'Sound System').length})'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // List Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('DAFTAR INVENTARIS UNIT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
            Text('Menampilkan ${filteredItems.length} Item', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 10),

        // Inventory Items List
        if (filteredItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: const [
                Icon(Icons.inventory_2_outlined, size: 28, color: AppColors.textSecondary),
                SizedBox(height: 8),
                Text('Aset tidak ditemukan', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
              ],
            ),
          )
        else
          ...filteredItems.map((item) => _buildInventoryItemCard(item)),
        const SizedBox(height: 16),

        // Floating Action button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoanFormScreen()),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            icon: const Icon(Icons.add_task_rounded, size: 18),
            label: const Text('+ Ajukan Peminjaman Aset Baru', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, String unit, IconData icon, Color bg, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                Icon(icon, size: 16, color: iconColor),
              ],
            ),
            const SizedBox(height: 6),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: '$value ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                  TextSpan(text: unit, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvFilterChip(int index, String label) {
    final isSelected = _selectedInvCategory == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) => setState(() => _selectedInvCategory = index),
      selectedColor: AppColors.primary,
      backgroundColor: const Color(0xFFEFF4FA),
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: isSelected ? Colors.white : AppColors.textSecondary,
      ),
    );
  }

  Widget _buildInventoryItemCard(InventoryItem item) {
    final isBorrowed = item.borrowedUnits > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
              Text('${item.code} • ${item.category}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
              if (item.isLocked)
                StatusBadge.red('Perlu Servis')
              else if (isBorrowed)
                StatusBadge.amber('Dipinjam')
              else
                StatusBadge.blue('Tersedia'),
            ],
          ),
          const SizedBox(height: 6),

          Text(item.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),

          if (isBorrowed) ...[
            Text('Peminjam: ${item.borrower ?? "Divisi UKM OLAHRAGA"}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded, size: 13, color: AppColors.error),
                    const SizedBox(width: 4),
                    Text('Tenggat: ${item.deadline ?? "Besok"}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.error)),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => _showReturnVerifyDialog(AppState(), item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Verifikasi Kembali', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ] else if (item.isLocked) ...[
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: const [
                  Icon(Icons.lock_rounded, size: 14, color: Color(0xFFDC2626)),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Terkunci sesuai Klausul IN-08: Aset dalam perbaikan tidak dapat dipinjam.',
                      style: TextStyle(fontSize: 10.5, color: Color(0xFF991B1B)),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 13, color: Color(0xFF16A34A)),
                    const SizedBox(width: 4),
                    Text('Stok: ${item.availableUnits} Unit Siap Pakai', style: const TextStyle(fontSize: 11, color: Color(0xFF16A34A), fontWeight: FontWeight.w600)),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => LoanFormScreen(initialAsset: item)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('+ Pinjam Aset', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHistoryCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeBg,
    required Color badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)),
                child: Text(badgeText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: badgeColor)),
              ),
              const SizedBox(height: 2),
              const Text('Selesai', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

