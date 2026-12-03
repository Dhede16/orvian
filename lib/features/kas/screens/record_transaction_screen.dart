import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/services/rbac_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../core/models/app_models.dart';

class RecordTransactionScreen extends StatefulWidget {
  final int initialTab; // 0: Pemasukan, 1: Pengeluaran, 2: Reimburse

  const RecordTransactionScreen({super.key, this.initialTab = 1});

  @override
  State<RecordTransactionScreen> createState() => _RecordTransactionScreenState();
}

class _RecordTransactionScreenState extends State<RecordTransactionScreen> {
  late int _selectedType; // 0: Pemasukan, 1: Pengeluaran, 2: Reimburse
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _selectedCategory = 'Konsumsi Rapat';
  String _selectedAccount = 'Bank Mandiri (137-00-xxxx)';
  String? _selectedEvent;
  String _receiptFilename = '';
  String? _receiptPath;

  final List<String> _categories = [
    'Konsumsi Rapat',
    'Logistik & Perlengkapan',
    'Sewa Tempat',
    'Publikasi & Dokumentasi',
    'Operasional Sekretariat',
  ];

  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialTab;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addQuickAmount(int delta) {
    int current = int.tryParse(_amountController.text) ?? 0;
    setState(() {
      _amountController.text = (current + delta).toString();
    });
  }

  Future<void> _pickReceiptPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() {
          _receiptFilename = picked.name;
          _receiptPath = picked.path;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Menggunakan berkas nota lokal sementara.')),
      );
    }
  }

  void _saveTransaction() {
    final state = AppState();
    final amt = int.tryParse(_amountController.text) ?? 450000;
    final accountLabel = _selectedAccount.contains('Mandiri') ? 'Bank Mandiri' : 'Kas Tunai';

    if (_selectedType == 2) {
      state.submitReimbursement(
        title: _notesController.text.isNotEmpty ? _notesController.text : 'Pengajuan Reimburse',
        amount: amt,
        account: accountLabel,
        eventName: _selectedEvent,
        receiptPath: _receiptPath ?? _receiptFilename,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengajuan reimburse berhasil dikirim untuk persetujuan Ketua/Bendahara!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
      return;
    }

    if (!RbacService.canRecordCash(state.currentUser.role)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya Bendahara yang dapat membukukan transaksi kas langsung.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final typeStr = _selectedType == 0 ? 'in' : 'out';

    final item = TransactionItem(
      id: 'TX-${DateTime.now().millisecondsSinceEpoch}',
      title: _notesController.text.isNotEmpty ? _notesController.text : 'Transaksi Baru',
      type: typeStr,
      amount: amt,
      category: _selectedCategory,
      date: 'Hari ini',
      account: accountLabel,
      eventName: _selectedEvent,
      receiptPath: _receiptPath ?? _receiptFilename,
    );

    state.addTransaction(item);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaksi berhasil dibukukan secara append-only!'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final amt = int.tryParse(_amountController.text) ?? 450000;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Catat Transaksi Kas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, size: 28),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Type Tabs (Pemasukan, Pengeluaran, Reimburse)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildTypeTab(0, '↓ Pemasukan'),
                  _buildTypeTab(1, '↑ Pengeluaran'),
                  _buildTypeTab(2, '📄 Reimburse'),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Integritas Keuangan Notice Banner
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
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'INTEGRITAS KEUANGAN BEM •',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.primary),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Sistem mencatat transaksi secara append-only. Jejak audit tersimpan permanen dan otomatis disinkronkan ke basis data SQLite-Supabase.',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Nominal Input Card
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
                      Text(
                        _selectedType == 0
                            ? 'Nominal Pemasukan *'
                            : (_selectedType == 1 ? 'Nominal Pengeluaran *' : 'Nominal Reimburse *'),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('IDR (Rupiah)', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Text(
                        'Rp ',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Quick amount buttons
                  Row(
                    children: [
                      _buildQuickPill('+50.000', () => _addQuickAmount(50000)),
                      const SizedBox(width: 8),
                      _buildQuickPill('+100.000', () => _addQuickAmount(100000)),
                      const SizedBox(width: 8),
                      _buildQuickPill('+250.000', () => _addQuickAmount(250000)),
                      const SizedBox(width: 8),
                      _buildQuickPill('Pas', () {}),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Kategori Anggaran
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
                      Text('Kategori Anggaran', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                      Text('Pos Belanja', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: isSelected,
                        onSelected: (val) => setState(() => _selectedCategory = cat),
                        selectedColor: AppColors.primary,
                        backgroundColor: const Color(0xFFF1F5F9),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 5. Sumber Rekening / Kas Buku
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
                      Text('Sumber Rekening / Kas Buku', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                      Text('Pilih Saldo', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _buildAccountRadio(
                    title: 'Bank Mandiri (137-00-xxxx)',
                    balance: 'Tersedia: ${currencyFormat.format(state.mandiriBalance)}',
                    icon: Icons.account_balance_rounded,
                  ),
                  const SizedBox(height: 8),
                  _buildAccountRadio(
                    title: 'Kas Tunai Bendahara',
                    balance: 'Tersedia: ${currencyFormat.format(state.cashBalance)}',
                    icon: Icons.money_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 6. Program Kerja & Keterangan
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
                      Text('Terkait Program Kerja / Event', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      Text('(Opsional)', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (state.events.isEmpty)
                    const Text('Belum ada event terdaftar', style: TextStyle(fontSize: 12, color: AppColors.textSecondary))
                  else
                    DropdownButtonFormField<String>(
                      initialValue: state.events.any((e) => e.title == _selectedEvent)
                          ? _selectedEvent
                          : state.events.first.title,
                      isExpanded: true,
                      items: state.events
                          .map((e) => DropdownMenuItem(value: e.title, child: Text(e.title, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedEvent = val);
                      },
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primary),
                        isDense: true,
                      ),
                    ),
                  const SizedBox(height: 14),

                  const Text('Keterangan / Keperluan Transaksi', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Pembelian snack rapat panitia...',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // PIC Locked Box
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.badge_outlined, size: 16, color: AppColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Penanggung Jawab / Pemohon', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                              Text(
                                '${state.currentUser.name} (${state.currentUser.division})',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 7. Bukti Nota / Kwitansi Fisik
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
                      const Text('Bukti Nota / Kwitansi Fisik *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('Maks 5 MB', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.receipt_long_rounded, color: AppColors.textSecondary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _receiptFilename.isEmpty ? 'Belum ada nota dipilih' : _receiptFilename,
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _receiptPath != null ? 'Foto terlampir • Siap sinkron Supabase' : 'Pilih foto nota dari galeri',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 20),
                        const SizedBox(width: 8),
                        const Icon(Icons.delete_outline_rounded, color: AppColors.textSecondary, size: 20),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: const [
                        CircleAvatar(radius: 3, backgroundColor: Color(0xFFF59E0B)),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Siap diunggah offline/online (Antrean sinkronisasi aktif)',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: _pickReceiptPhoto,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFFEFF6FF),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.camera_alt_outlined, size: 16, color: AppColors.primary),
                      label: const Text('Pilih / Foto Ulang Nota', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 8. Total Summary Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.account_balance_wallet_outlined, size: 18, color: AppColors.primary),
                      SizedBox(width: 8),
                      Text(
                        'Total Pengurangan Kas',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  Text(
                    '- ${currencyFormat.format(amt)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFFDC2626)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Submit Buttons
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _saveTransaction,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                icon: const Icon(Icons.save_rounded, size: 18),
                label: const Text('Simpan & Bukukan Transaksi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF6FF),
                  side: BorderSide.none,
                ),
                icon: const Icon(Icons.mail_outline_rounded, size: 16, color: AppColors.primary),
                label: const Text('Simpan sebagai Draf Sementara', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeTab(int index, String label) {
    final isSelected = _selectedType == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickPill(String text, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4FA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              text,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountRadio({required String title, required String balance, required IconData icon}) {
    final isSelected = _selectedAccount == title;
    return InkWell(
      onTap: () => setState(() => _selectedAccount = title),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryLight : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  Text(balance, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

