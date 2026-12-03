import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/app_models.dart';
import '../../../core/state/app_state.dart';

class LoanFormScreen extends StatefulWidget {
  final InventoryItem? initialAsset;

  const LoanFormScreen({super.key, this.initialAsset});

  @override
  State<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends State<LoanFormScreen> {
  int _units = 1;
  int _borrowerType = 0; // 0: Divisi Internal, 1: Panitia / Eksternal
  String? _selectedCode;
  bool _check1 = true;
  bool _check2 = true;
  bool _check3 = true;
  bool _check4 = false;

  final TextEditingController _pjController = TextEditingController(text: 'Ahmad Jaiz (Koord Lapangan)');
  final TextEditingController _angkatanController = TextEditingController(text: '2022');
  final TextEditingController _waController = TextEditingController(text: '081298457721');
  final TextEditingController _locationController = TextEditingController(text: 'Auditorium Gd. A Lt. 3');

  InventoryItem? get _asset {
    final inventory = AppState().inventory;
    final code = _selectedCode ?? widget.initialAsset?.code;
    if (code == null) return inventory.isEmpty ? null : inventory.first;
    for (final item in inventory) {
      if (item.code == code) return item;
    }
    return inventory.isEmpty ? null : inventory.first;
  }

  @override
  void dispose() {
    _pjController.dispose();
    _angkatanController.dispose();
    _waController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submitLoan() {
    final asset = _asset;
    if (asset == null || asset.isLocked || asset.availableUnits == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aset ini tidak tersedia untuk dipinjam.')),
      );
      return;
    }
    if (!_check4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap setujui pernyataan tanggung jawab peminjaman.')),
      );
      return;
    }

    final units = _units > asset.availableUnits ? asset.availableUnits : _units;
    AppState().borrowAsset(
      asset.code,
      units,
      borrower: _pjController.text.trim().isEmpty ? 'Peminjam' : _pjController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Peminjaman ${asset.name} diajukan! Stok berkurang $units unit.'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.of(context).pop();
  }

  void _showAssetPicker() {
    final options = AppState()
        .inventory
        .where((item) => !item.isLocked && item.availableUnits > 0)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: options
              .map(
                (item) => ListTile(
                  leading: const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
                  title: Text(item.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  subtitle: Text('${item.code} • Tersedia ${item.availableUnits} unit', style: const TextStyle(fontSize: 11)),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    setState(() {
                      _selectedCode = item.code;
                      _units = 1;
                    });
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asset = _asset;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Peminjaman Inventaris'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert_rounded), onPressed: () {}),
          IconButton(icon: const Icon(Icons.account_circle_outlined, size: 26), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Protokol Logistik Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.shield_rounded, color: Colors.white, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('PROTOKOL LOGISTIK', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.primary)),
                        const SizedBox(height: 2),
                        const Text(
                          'Verifikasi fisik wajib dilakukan sebelum & sesudah peminjaman. Stok berkurang otomatis secara real-time di sistem.',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Aset Pilihan Card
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
                      const Row(
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 16, color: AppColors.primary),
                          SizedBox(width: 6),
                          Text('Aset Pilihan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      GestureDetector(
                        onTap: _showAssetPicker,
                        child: const Text('⇄ Ganti', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.videocam_rounded, color: AppColors.primary, size: 28),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                asset?.name ?? 'Aset tidak ditemukan',
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      asset?.location ?? '-',
                                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const CircleAvatar(radius: 2.5, backgroundColor: Color(0xFF16A34A)),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Tersedia: ${asset?.availableUnits ?? 0} Unit',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF16A34A)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Jumlah Dipinjam', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                          Text(
                            'Maksimal ${asset?.availableUnits ?? 0} unit',
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF4FA),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 16),
                              onPressed: () {
                                if (_units > 1) setState(() => _units--);
                              },
                              splashRadius: 16,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text('$_units', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 16),
                              onPressed: () {
                                final maxUnits = asset?.availableUnits ?? 0;
                                if (_units < maxUnits) setState(() => _units++);
                              },
                              splashRadius: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Entitas Peminjam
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
                  const Text('Entitas Peminjam', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  const Text('TIPE ORGANISASI', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _borrowerType = 0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: _borrowerType == 0 ? AppColors.primary : const Color(0xFFEFF4FA),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                'Divisi Internal',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _borrowerType == 0 ? Colors.white : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _borrowerType = 1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: _borrowerType == 1 ? AppColors.primary : const Color(0xFFEFF4FA),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                'Panitia / Eksternal',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _borrowerType == 1 ? Colors.white : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  const Text('Unit Pelaksana / Acara', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Divisi Internal (${AppState().currentOrg})', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                        const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text('Penanggung Jawab (PJ)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _pjController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Angkatan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _angkatanController,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.school_outlined, size: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('No. WhatsApp', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _waController,
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.call_outlined, size: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Jadwal & Penempatan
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
                  const Text('Jadwal & Penempatan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 18),
                        SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('WAKTU PENGAMBILAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary)),
                            Text('14 Nov 2025 • Pukul 09:00 WIB', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.event_repeat_rounded, color: Color(0xFFD97706), size: 18),
                        SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('BATAS PENGEMBALIAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB45309))),
                            Text('15 Nov 2025 • Pukul 17:00 WIB', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF92400E))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(Icons.notifications_active_outlined, size: 16, color: Color(0xFFD97706)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Pengembalian lewat batas waktu akan memicu notifikasi reminder otomatis ke nomor WA penanggung jawab & pembina.',
                            style: TextStyle(fontSize: 10.5, color: Color(0xFF92400E), height: 1.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text('Ruang / Lokasi Pemakaian', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 5. Pemeriksaan Fisik Logistik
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
                  const Text('Pemeriksaan Fisik Logistik', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),

                  _buildCheckTile(
                    'Kondisi Fisik 100% Baik',
                    'Lensa bersih, lampu proyektor normal tanpa noda.',
                    _check1,
                    (v) => setState(() => _check1 = v!),
                  ),
                  _buildCheckTile(
                    'Kelengkapan Kabel HDMI & Power',
                    '1x Kabel HDMI 1.5m, 1x Kabel Daya 3-pin standard.',
                    _check2,
                    (v) => setState(() => _check2 = v!),
                  ),
                  _buildCheckTile(
                    'Tas & Remote Kontrol Aman',
                    'Pouch original Epson beserta baterai terpasang aktif.',
                    _check3,
                    (v) => setState(() => _check3 = v!),
                  ),
                  const SizedBox(height: 6),
                  Material(
                    color: Colors.transparent,
                    child: CheckboxListTile(
                      value: _check4,
                      onChanged: (v) => setState(() => _check4 = v!),
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Saya menyatakan bertanggung jawab penuh atas keutuhan aset selama periode peminjaman dan bersedia mengganti kerusakan sesuai SOP organisasi.',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.35),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Instant verification card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Icon(Icons.qr_code_2_rounded, size: 24, color: AppColors.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Verifikasi Instan', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        Text('Tunjukkan barcode saat handover fisik', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Submit Buttons
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _submitLoan,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                icon: const Icon(Icons.print_rounded, size: 18),
                label: const Text('Ajukan & Cetak Bukti Pinjam', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(backgroundColor: const Color(0xFFEFF6FF), side: BorderSide.none),
                icon: const Icon(Icons.bookmark_border_rounded, size: 16, color: AppColors.primary),
                label: const Text('Simpan Draf Peminjaman', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckTile(String title, String subtitle, bool value, Function(bool?) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Material(
        color: Colors.transparent,
        child: CheckboxListTile(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.primary,
          contentPadding: EdgeInsets.zero,
          title: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
        ),
      ),
    );
  }
}

