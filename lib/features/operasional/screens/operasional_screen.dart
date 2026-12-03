import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../core/models/app_models.dart';
import '../../../core/widgets/status_badge.dart';
import '../widgets/qr_attendance_sheet.dart';
import 'loan_form_screen.dart';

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

  void _simulateScanPresence() {
    AppState().recordAttendance('Dhede Febrian P.', 'Divisi PSDM');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Presensi QR berhasil terekam ke sistem lokal & sinkronisasi! (Hadir)'),
        backgroundColor: AppColors.success,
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
                                        color: Colors.black.withOpacity(0.06),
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
                                Text(
                                  'Presensi & Absensi',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: _selectedSubTab == 0 ? AppColors.primary : AppColors.textSecondary,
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
                                        color: Colors.black.withOpacity(0.06),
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
                                Text(
                                  'Inventaris & Logistik',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: _selectedSubTab == 1 ? AppColors.primary : AppColors.textSecondary,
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
            color: const Color(0xFFFFFBEB).withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusBadge.amber('Sedang Berlangsung'),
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

              const Text(
                'Rapat Pleno Tengah Semester',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),

              Row(
                children: const [
                  Icon(Icons.schedule_rounded, size: 14, color: AppColors.textSecondary),
                  SizedBox(width: 4),
                  Text('16:00 – 18:30 WIB', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  SizedBox(width: 8),
                  Text('•', style: TextStyle(color: AppColors.textSecondary)),
                  SizedBox(width: 8),
                  Icon(Icons.meeting_room_outlined, size: 14, color: AppColors.textSecondary),
                  SizedBox(width: 4),
                  Text('Ruang Sidang 201', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: 14),

              // Progress Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Tingkat Kehadiran Anggota', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  Text('84%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(
                  value: 0.84,
                  minHeight: 6,
                  backgroundColor: Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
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
                      onPressed: _showQrSheet,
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
                      onPressed: _simulateScanPresence,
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
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Riwayat Presensi Terakhir Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text('Riwayat Presensi Terakhir', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            Text('Lihat Arsip', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
          ],
        ),
        const SizedBox(height: 12),

        _buildHistoryCard(
          icon: Icons.lightbulb_outline_rounded,
          iconBg: const Color(0xFFEFF6FF),
          iconColor: AppColors.primary,
          title: 'Rapat Divisi PSDM',
          subtitle: '10 Nov 2025 • 28 Hadir',
          badgeText: '100% Hadir',
          badgeBg: const Color(0xFFEFF6FF),
          badgeColor: AppColors.primary,
        ),
        const SizedBox(height: 8),
        _buildHistoryCard(
          icon: Icons.campaign_outlined,
          iconBg: const Color(0xFFFFFBEB),
          iconColor: const Color(0xFFD97706),
          title: 'Briefing Panitia MUBES',
          subtitle: '06 Nov 2025 • 45 Hadir',
          badgeText: '90% Hadir',
          badgeBg: const Color(0xFFFEF3C7),
          badgeColor: const Color(0xFFB45309),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  // SUBTAB 2: INVENTARIS & LOGISTIK
  Widget _buildInventarisView(AppState state) {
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
                children: const [
                  CircleAvatar(radius: 3.5, backgroundColor: Color(0xFFD97706)),
                  SizedBox(width: 6),
                  Text('Offline-Ready  •  SQLite ⇌ Firestore', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ],
              ),
              Row(
                children: const [
                  Icon(Icons.sync_rounded, size: 14, color: AppColors.primary),
                  SizedBox(width: 4),
                  Text('2 mnt lalu', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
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
            _buildStatCard('Total Aset', '48', 'Unit', Icons.inventory_2_outlined, const Color(0xFFEFF6FF), AppColors.primary),
            const SizedBox(width: 10),
            _buildStatCard('Tersedia', '41', 'Unit', Icons.check_circle_outline_rounded, const Color(0xFFDCFCE7), const Color(0xFF16A34A)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildStatCard('Dipinjam', '5', 'Unit', Icons.schedule_rounded, const Color(0xFFFEF3C7), const Color(0xFFD97706)),
            const SizedBox(width: 10),
            _buildStatCard('Perlu Servis', '2', 'Unit', Icons.build_outlined, const Color(0xFFFEE2E2), const Color(0xFFDC2626)),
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
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Inspeksi fisik dan cek pengembalian dibuka')),
                  );
                },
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
            ElevatedButton.icon(
              onPressed: () {},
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
              _buildInvFilterChip(0, 'Semua (48)'),
              const SizedBox(width: 8),
              _buildInvFilterChip(1, 'Elektronik (18)'),
              const SizedBox(width: 8),
              _buildInvFilterChip(2, 'Sound System (8)'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // List Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text('DAFTAR INVENTARIS UNIT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
            Text('Menampilkan 6 Item', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 10),

        // Inventory Items List
        ...state.inventory.map((item) => _buildInventoryItemCard(item)),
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
            Text('Peminjam: ${item.borrower ?? "Divisi BEM"}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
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
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Verifikasi fisik pengembalian ${item.name} berhasil!')),
                    );
                  },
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
                      MaterialPageRoute(builder: (_) => const LoanFormScreen()),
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

