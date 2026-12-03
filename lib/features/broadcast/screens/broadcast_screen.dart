import 'package:flutter/material.dart';
import '../../../core/services/rbac_service.dart';
import '../../../core/services/wa_launcher_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_badge.dart';

class BroadcastScreen extends StatefulWidget {
  const BroadcastScreen({super.key});

  @override
  State<BroadcastScreen> createState() => _BroadcastScreenState();
}

class _BroadcastScreenState extends State<BroadcastScreen> {
  int _selectedTarget = 2; // 0: Semua Anggota, 1: Pengurus & BPH, 2: Panitia LDKM '25, 3: Per Divisi
  int _selectedPriority = 0; // 0: Urgent, 1: Agenda, 2: Umum

  final TextEditingController _titleController = TextEditingController(
    text: 'Pengingat Rundown & Gladi Bersih LDKM 2025 Besok Sore',
  );
  final TextEditingController _contentController = TextEditingController(
    text:
        'Diberitahukan kepada seluruh koordinator divisi panitia LDKM 2025, gladi kotor dan finalisasi perlengkapan logistik akan diadakan pada: Hari: Jumat, 14 Nov 2025, Pukul: 16.00 WIB.',
  );

  bool _pushEnabled = true;
  bool _waBotEnabled = true;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _sendBroadcast() async {
    final state = AppState();
    if (!RbacService.canSendBroadcast(state.currentUser.role)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya Admin atau Ketua Divisi yang dapat mengirim broadcast.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    const targets = ['Semua Anggota', 'Pengurus & BPH', "Panitia LDKM '25", 'Per Divisi Khusus'];
    const priorities = ['Urgent', 'Agenda', 'Umum'];
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan isi pengumuman wajib diisi.')),
      );
      return;
    }

    state.sendBroadcast(
      title: title,
      content: content,
      target: targets[_selectedTarget],
      priority: priorities[_selectedPriority],
      pushEnabled: _pushEnabled,
      waEnabled: _waBotEnabled,
    );

    if (_waBotEnabled) {
      await WaLauncherService.openWhatsApp(message: '*[$title]*\n\n$content');
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Broadcast tersimpan & dikirim melalui notifikasi aplikasi serta WhatsApp!'),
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
        title: const Text('Broadcast Pengumuman'),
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
            // 1. Pusat Komunikasi Top Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.campaign_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Pusat Komunikasi', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.primary)),
                        Text('BEM Fakultas Teknik 2025', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                    child: const Text('Kuota: 98/100', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Pratinjau Layar Anggota (Live preview)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    CircleAvatar(radius: 3.5, backgroundColor: Color(0xFFF59E0B)),
                    SizedBox(width: 6),
                    Text('PRATINJAU LAYAR ANGGOTA', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
                  ],
                ),
                const Text('Baru Saja', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                            child: const Text('B', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                          const SizedBox(width: 8),
                          const Text('BEM FT Official', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      StatusBadge.red('Urgent / Penting'),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Text(
                    _titleController.text,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _contentController.text,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.35),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          children: const [
                            Icon(Icons.notifications_active_outlined, size: 12, color: AppColors.primary),
                            SizedBox(width: 4),
                            Text('Push App', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          children: const [
                            Icon(Icons.chat_outlined, size: 12, color: Color(0xFF16A34A)),
                            SizedBox(width: 4),
                            Text('WhatsApp Bot', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF16A34A))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 3. Target Penerima Broadcast
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.groups_rounded, size: 16, color: AppColors.primary),
                    SizedBox(width: 6),
                    Text('Target Penerima Broadcast', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                  ],
                ),
                StatusBadge.blue('24 Penerima'),
              ],
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                _buildTargetCard(0, 'Semua Anggota', '50 Anggota'),
                const SizedBox(width: 8),
                _buildTargetCard(1, 'Pengurus & BPH', '8 Orang'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildTargetCard(2, 'Panitia LDKM \'25', '24 Panitia'),
                const SizedBox(width: 8),
                _buildTargetCard(3, 'Per Divisi Khusus', 'PSDM / Kominfo'),
              ],
            ),
            const SizedBox(height: 10),

            // Note warning
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.bolt_rounded, size: 16, color: Color(0xFFD97706)),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Terkirim langsung via Notifikasi Aplikasi & WhatsApp BEM FT.',
                      style: TextStyle(fontSize: 10.5, color: Color(0xFF92400E)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 4. Prioritas & Sifat Pengumuman
            const Text('Prioritas & Sifat Pengumuman', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),

            Row(
              children: [
                _buildPriorityCard(0, 'Urgent', 'Badge Merah', Icons.warning_amber_rounded, const Color(0xFFB91C1C)),
                const SizedBox(width: 8),
                _buildPriorityCard(1, 'Agenda', 'Badge Biru', Icons.calendar_month_rounded, AppColors.primary),
                const SizedBox(width: 8),
                _buildPriorityCard(2, 'Umum', 'Badge Netral', Icons.info_outline_rounded, const Color(0xFF475569)),
              ],
            ),
            const SizedBox(height: 18),

            // 5. Subjek & Teks Pengumuman Form
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Subjek & Teks Pengumuman', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                Text('284 Karakter', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),

            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Judul Pengumuman'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _contentController,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Detail Pesan'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),

            // Quick formatting pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFormatPill('*Bold*'),
                  const SizedBox(width: 6),
                  _buildFormatPill('+ Lokasi'),
                  const SizedBox(width: 6),
                  _buildFormatPill('+ Tenggat'),
                  const SizedBox(width: 6),
                  _buildFormatPill('✨ Template LDKM'),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 6. Lampiran Terkait
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Lampiran Terkait (Opsional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                Text('+ Tambah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFDC2626), size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rundown_Acara_LDKM_v3.pdf', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        Text('Dokumen PDF • 2.4 MB', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 7. Saluran Pengiriman Notifikasi
            const Text('Saluran Pengiriman Notifikasi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Material(
                color: Colors.transparent,
                child: Column(
                children: [
                  SwitchListTile(
                    value: _pushEnabled,
                    onChanged: (v) => setState(() => _pushEnabled = v),
                    title: const Text('Push Notification Aplikasi', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    subtitle: const Text('Layar kunci & banner pop-up', style: TextStyle(fontSize: 11)),
                    activeThumbColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _waBotEnabled,
                    onChanged: (v) => setState(() => _waBotEnabled = v),
                    title: const Text('Salinan ke Grup WhatsApp', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    subtitle: const Text('Forward via bot ke room grup', style: TextStyle(fontSize: 11)),
                    activeThumbColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
              ),
            ),
            const SizedBox(height: 18),

            // Submit Buttons
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _sendBroadcast,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Kirim Broadcast Sekarang', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(backgroundColor: const Color(0xFFEFF6FF), side: BorderSide.none),
                icon: const Icon(Icons.schedule_rounded, size: 16, color: AppColors.primary),
                label: const Text('Jadwalkan Pengiriman', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ),
            ),
            const SizedBox(height: 10),

            const Center(
              child: Text(
                'Pesan broadcast tersimpan di arsip dokumen notifikasi kepengurusan.',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTargetCard(int index, String title, String subtitle) {
    final isSelected = _selectedTarget == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTarget = index),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  if (isSelected) const Icon(Icons.check_circle_rounded, color: Colors.white, size: 14),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10.5,
                  color: isSelected ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityCard(int index, String title, String subtitle, IconData icon, Color color) {
    final isSelected = _selectedPriority == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPriority = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color : const Color(0xFFEFF4FA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: isSelected ? Colors.white : color),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 9.5,
                  color: isSelected ? Colors.white70 : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormatPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
    );
  }
}

