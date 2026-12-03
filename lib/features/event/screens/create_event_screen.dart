import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../core/models/app_models.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final TextEditingController _titleController =
      TextEditingController(text: 'Latihan Dasar Kepemimpinan Mahasiswa (LDKM 2025)');
  final TextEditingController _locationController =
      TextEditingController(text: 'Villa Bukit Pinus, Bogor');
  final TextEditingController _capacityController = TextEditingController(text: '100');
  final TextEditingController _budgetController = TextEditingController(text: '18500000');
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  DateTime _startDate = DateTime(2025, 11, 22);
  DateTime _endDate = DateTime(2025, 11, 24);
  String _selectedDivision = 'PSDM';
  bool _isPriority = true;
  bool _reminderProposal = true;
  bool _reminderLpj = true;

  final List<String> _divisions = ['PSDM', 'Kominfo', 'Minat Bakat', 'Pengmas', 'BPH Inti'];
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  @override
  void initState() {
    super.initState();
    _startDateController.text = _formatDate(_startDate);
    _endDateController.text = _formatDate(_endDate);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    _budgetController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')} ${_months[date.month - 1]} ${date.year}';

  int _parseNumber(String text) =>
      int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) _endDate = _startDate;
        _startDateController.text = _formatDate(_startDate);
        _endDateController.text = _formatDate(_endDate);
      } else {
        _endDate = picked.isBefore(_startDate) ? _startDate : picked;
        _endDateController.text = _formatDate(_endDate);
      }
    });
  }

  void _saveEvent() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul event wajib diisi.')),
      );
      return;
    }

    final newEvent = EventItem(
      id: 'EV-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: 'Divisi $_selectedDivision',
      dateText: '${_formatDate(_startDate)} – ${_formatDate(_endDate)}',
      location: _locationController.text.trim().isEmpty
          ? 'Lokasi belum ditentukan'
          : _locationController.text.trim(),
      capacity: _parseNumber(_capacityController.text),
      registered: 0,
      budgetTarget: _parseNumber(_budgetController.text),
      budgetRealized: 0,
      isPriority: _isPriority,
      status: 'Mendatang',
      readinessPercent: 50,
    );

    AppState().addEvent(newEvent);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Event berhasil dibuat dan disinkronkan ke kalender organisasi!'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Buat Event & Kegiatan Baru'),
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
            // Subtitle Description
            const Text(
              'Data agenda akan otomatis disinkronkan ke kalender organisasi, sistem presensi, dan modul kas organisasi.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 12),

            // Modul Terhubung Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.hub_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Modul Terhubung Aktif •', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary)),
                        SizedBox(height: 2),
                        Text(
                          'Proposal & Buku Besar RAB Kas otomatis terbuat dan diverifikasi saat event diterbitkan.',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 1: Informasi Pokok Event
            _buildCardContainer(
              title: 'Informasi Pokok Event',
              badge: 'Wajib diisi',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Judul / Nama Event', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(hintText: 'Nama Kegiatan'),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Divisi Penanggung Jawab', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      Text('Terpilih: $_selectedDivision', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _divisions.map((div) {
                      final isSelected = _selectedDivision == div;
                      return ChoiceChip(
                        label: Text(div),
                        selected: isSelected,
                        onSelected: (val) => setState(() => _selectedDivision = div),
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
                  const SizedBox(height: 14),

                  // Event Prioritas Switch
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: Color(0xFFF59E0B), shape: BoxShape.circle),
                          child: const Icon(Icons.star_rounded, color: Colors.white, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Event Prioritas Organisasi  (EV-04)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF92400E))),
                              Text('Prioritaskan notifikasi & persetujuan Dekanat', style: TextStyle(fontSize: 10.5, color: Color(0xFFB45309))),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isPriority,
                          onChanged: (val) => setState(() => _isPriority = val),
                          activeThumbColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 2: Waktu & Tempat
            _buildCardContainer(
              title: 'Waktu & Tempat Pelaksanaan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Mulai Kegiatan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            TextField(
                              readOnly: true,
                              controller: _startDateController,
                              onTap: () => _pickDate(isStart: true),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.calendar_today_rounded, size: 16),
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
                            const Text('Selesai Kegiatan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            TextField(
                              readOnly: true,
                              controller: _endDateController,
                              onTap: () => _pickDate(isStart: false),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.calendar_today_rounded, size: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.schedule_rounded, size: 13, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text(
                          'Durasi kegiatan: ${_endDate.difference(_startDate).inDays + 1} Hari',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text('Lokasi / Venue', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                      hintText: 'Nama Tempat / Alamat',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 3: Target Partisipasi & Anggaran
            _buildCardContainer(
              title: 'Target Partisipasi & Anggaran',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kapasitas Maksimal Peserta', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _capacityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.groups_rounded, size: 18),
                      suffixText: 'Mahasiswa',
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Pendaftaran online otomatis ditutup jika kuota tercapai.',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),

                  const Text('Rencana Anggaran Biaya (RAB)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _budgetController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      prefixText: 'Rp  ',
                      suffixText: 'IDR',
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Plafon anggaran organisasi akan dialokasikan ke nomor akun divisi terkait.',
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 4: Dokumen & Tenggat
            _buildCardContainer(
              title: 'Dokumen & Tenggat (EV-09)',
              badge: 'Otomatisasi Bot',
              child: Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: CheckboxListTile(
                      value: _reminderProposal,
                      onChanged: (val) => setState(() => _reminderProposal = val ?? true),
                      title: const Text('Pengingat Tenggat Proposal Dekanat (H-3)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      subtitle: const Text('Kirim alarm berkala ke Sekretaris & PIC untuk approval ruang.', style: TextStyle(fontSize: 11)),
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: CheckboxListTile(
                      value: _reminderLpj,
                      onChanged: (val) => setState(() => _reminderLpj = val ?? true),
                      title: const Text('Tenggat Laporan Pertanggungjawaban (LPJ) (H+7)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                      subtitle: const Text('Sistem kas akan mengunci pembukuan jika LPJ belum terunggah.', style: TextStyle(fontSize: 11)),
                      activeColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Submit Buttons
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _saveEvent,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                icon: const Icon(Icons.rocket_launch_rounded, size: 18),
                label: const Text('Buat & Terbitkan Event', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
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
                icon: const Icon(Icons.bookmark_border_rounded, size: 16, color: AppColors.primary),
                label: const Text('Simpan sebagai Draf Kegiatan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCardContainer({required String title, String? badge, required Widget child}) {
    return Container(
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
              Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(badge, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

