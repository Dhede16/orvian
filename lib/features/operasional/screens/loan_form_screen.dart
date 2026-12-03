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
  String? _selectedCode;
  bool _check4 = false;

  final TextEditingController _pjController = TextEditingController();

  InventoryItem? get _asset {
    final inventory = AppState().inventory;
    final code = _selectedCode ?? widget.initialAsset?.code;
    if (code == null) return inventory.isEmpty ? null : inventory.first;
    for (final item in inventory) {
      if (item.code == code) return item;
    }
    return null;
  }

  @override
  void dispose() {
    _pjController.dispose();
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
    if (_pjController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama penanggung jawab wajib diisi.')),
      );
      return;
    }

    final borrowed = AppState().borrowAsset(
      asset.code,
      _units,
      borrower: _pjController.text.trim(),
    );
    if (!borrowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aset sudah tidak tersedia. Perbarui pilihan aset.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Peminjaman ${asset.name} dicatat.'),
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
          children: options.isEmpty
              ? const [ListTile(title: Text('Tidak ada aset yang tersedia.'))]
              : options.map(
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
                      TextButton(
                        onPressed: _showAssetPicker,
                        child: const Text('Ganti aset'),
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
                              tooltip: 'Kurangi jumlah',
                              icon: const Icon(Icons.remove, size: 16),
                              onPressed: _units > 1 ? () {
                                if (_units > 1) setState(() => _units--);
                              } : null,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text('$_units', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                            ),
                            IconButton(
                              tooltip: 'Tambah jumlah',
                              icon: const Icon(Icons.add, size: 16),
                              onPressed: _units < (asset?.availableUnits ?? 0)
                                  ? () => setState(() => _units++)
                                  : null,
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
                  TextField(
                    controller: _pjController,
                    decoration: const InputDecoration(
                      labelText: 'Nama penanggung jawab',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                ],
              ),
            ),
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

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _submitLoan,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Ajukan peminjaman', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

}

