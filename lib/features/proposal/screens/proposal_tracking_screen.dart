import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/models/app_models.dart';
import '../../../core/services/wa_launcher_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_badge.dart';

class ProposalTrackingScreen extends StatefulWidget {
  const ProposalTrackingScreen({super.key});

  @override
  State<ProposalTrackingScreen> createState() => _ProposalTrackingScreenState();
}

class _ProposalTrackingScreenState extends State<ProposalTrackingScreen> {
  void _showNewProposalDialog(AppState state) {
    final titleCtrl = TextEditingController();
    final budgetCtrl = TextEditingController();
    final deadlineCtrl = TextEditingController();
    String docType = 'Proposal';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Ajukan Proposal / LPJ Baru'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: docType,
                items: const [
                  DropdownMenuItem(
                    value: 'Proposal',
                    child: Text('Proposal Kegiatan'),
                  ),
                  DropdownMenuItem(value: 'LPJ', child: Text('LPJ Kegiatan')),
                ],
                onChanged: (v) => setDlg(() => docType = v ?? 'Proposal'),
                decoration: const InputDecoration(labelText: 'Jenis Dokumen'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Judul Dokumen'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: budgetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Anggaran (Rp, opsional)',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: deadlineCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tenggat (opsional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final budget = int.tryParse(budgetCtrl.text.trim());
                if (titleCtrl.text.trim().isEmpty ||
                    (budgetCtrl.text.trim().isNotEmpty &&
                        (budget == null || budget < 0))) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Periksa judul dan nominal anggaran.'),
                    ),
                  );
                  return;
                }
                state.addProposal(
                  ProposalItem(
                    id: 'PROP-${DateTime.now().millisecondsSinceEpoch}',
                    docType: docType,
                    title: titleCtrl.text.trim(),
                    budget: budget ?? 0,
                    deadline: deadlineCtrl.text.trim(),
                    status: 'Draf Divisi',
                    picName: state.currentUser.name,
                  ),
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickRevisionFile(AppState state, ProposalItem item) async {
    String fileName;
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx'],
      );
      if (files.isEmpty) return;
      fileName = files.first.name;
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih berkas revisi: $error')),
      );
      return;
    }
    state.updateProposalFile(item.id, fileName);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Nama berkas $fileName dicatat pada pengajuan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        if (state.proposals.isEmpty) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const Text('Pengajuan Surat & Proposal'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
              actions: [
                IconButton(
                  tooltip: 'Ajukan Proposal/LPJ Baru',
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  onPressed: () => _showNewProposalDialog(state),
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 42,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Belum ada proposal atau LPJ',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Ajukan proposal kegiatan atau LPJ baru untuk melacak tahap pengesahan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => _showNewProposalDialog(state),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Ajukan Proposal / LPJ'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final activeProp = state.proposals.first;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Pengajuan Surat & Proposal'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                tooltip: 'Ajukan Proposal/LPJ Baru',
                icon: const Icon(Icons.add_circle_outline_rounded),
                onPressed: () => _showNewProposalDialog(state),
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
                // 1. Status Alur Pengesahan (Stepper)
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
                          const Text(
                            'Status Alur Pengesahan',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          StatusBadge.amber('Tahap ${activeProp.stage} dari 4'),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          _buildStep(
                            title: 'Draf Divisi',
                            isCompleted: activeProp.stage > 1,
                            isActive: activeProp.stage == 1,
                          ),
                          _buildStepLine(isCompleted: activeProp.stage > 1),
                          _buildStep(
                            title: 'Review Pengurus',
                            isCompleted: activeProp.stage > 2,
                            isActive: activeProp.stage == 2,
                          ),
                          _buildStepLine(isCompleted: activeProp.stage > 2),
                          _buildStep(
                            title: 'Pengesahan',
                            isCompleted: activeProp.stage > 3,
                            isActive: activeProp.stage == 3,
                          ),
                          _buildStepLine(isCompleted: activeProp.stage > 3),
                          _buildStep(
                            title: 'Pencairan',
                            isCompleted: activeProp.stage >= 4,
                            isActive: false,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Batas Pengesahan Dekanat Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFFDC2626),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.schedule_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Batas Pengesahan Dekanat',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF991B1B),
                              ),
                            ),
                          ),
                          StatusBadge.red('H-3 Kritis'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Proposal LDKM 2025 membutuhkan tanda tangan Wakil Dekan III sebelum 15 Nov 2025 agar termin 1 anggaran (Rp 12.000.000) dapat dicairkan oleh Bendahara.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7F1D1D),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 3. Detail Proposal Kegiatan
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
                          Text(
                            'Detail Proposal Kegiatan',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'EV-09 / UM-05',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      const Text(
                        'JUDUL LENGKAP',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        activeProp.title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Entitas Pelaksana',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'LDKM 2025 (PSDM)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Total RAB',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Rp 18.500.000',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: const [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.primaryLight,
                              child: Icon(
                                Icons.person,
                                size: 18,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Penanggung Jawab (PIC)',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    'Dhede Febrian',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Ketua Pelaksana LDKM',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.verified_user_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Berkas & Lampiran Resmi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'Berkas & Lampiran Resmi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '2 Dokumen Tersinkron',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                _buildFileCard(
                  title: 'Proposal_LDKM_Final_v2.pdf',
                  subtitle: '4.2 MB • Diperbarui 3 Nov 2025',
                  tag: 'Telah Ditandatangani Ketua Organisasi & Pembina',
                  tagColor: const Color(0xFF16A34A),
                ),
                const SizedBox(height: 8),
                _buildFileCard(
                  title: 'Lembar_Pengesahan_Dekanat_Scan.pdf',
                  subtitle: '1.1 MB • Diunggah 4 Nov 2025',
                  tag: 'Menunggu Acc Dekanat',
                  tagColor: const Color(0xFFD97706),
                ),
                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _pickRevisionFile(state, activeProp),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFEFF6FF),
                      side: BorderSide.none,
                    ),
                    icon: const Icon(
                      Icons.upload_file_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    label: const Text(
                      'Pilih berkas revisi',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Center(
                  child: Text(
                    'Format PDF / DOCX (Maksimal 10 MB)',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 5. Catatan Reviewer
                Container(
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
                          Row(
                            children: [
                              StatusBadge.blue('Reviewer BPH'),
                              const SizedBox(width: 6),
                              const Text(
                                'Fasha Luthfi (Sekum)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const Text(
                            '02 Nov 2025',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          '"Perbaiki rincian anggaran konsumsi harian hari ke-2 pada lampiran 3."',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontStyle: FontStyle.italic,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: const [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 14,
                            color: Color(0xFF16A34A),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Sudah direvisi & diverifikasi oleh Fasha Luthfi',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 6. Action CTA Buttons
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      state.advanceProposalStage(activeProp.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Status diperbarui ke tahap ${activeProp.stage < 4 ? activeProp.stage + 1 : 4}!',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    icon: const Icon(Icons.mark_email_read_outlined, size: 18),
                    label: const Text(
                      'Naikkan Tahap / Kirim ke Dekanat',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await WaLauncherService.openWhatsApp(
                        message:
                            'Yth. Pembina / WD III, mohon persetujuan ${activeProp.title} (Tenggat: ${activeProp.deadline}). Terima kasih.',
                      );
                      if (!mounted) return;
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Pesan WhatsApp reminder Pembina & WD III disiapkan!',
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFFEF3C7),
                      side: BorderSide.none,
                    ),
                    icon: const Icon(
                      Icons.chat_outlined,
                      size: 16,
                      color: Color(0xFFB45309),
                    ),
                    label: const Text(
                      'Reminder Pembina / WD III via WA',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep({
    required String title,
    required bool isCompleted,
    required bool isActive,
  }) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted
                ? const Color(0xFF16A34A)
                : (isActive
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFFE2E8F0)),
          ),
          child: Icon(
            isCompleted
                ? Icons.check
                : (isActive ? Icons.more_horiz : Icons.circle),
            size: 16,
            color: isCompleted || isActive
                ? Colors.white
                : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isActive || isCompleted
                ? FontWeight.w700
                : FontWeight.w500,
            color: isActive ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine({required bool isCompleted}) {
    return Expanded(
      child: Container(
        height: 2,
        color: isCompleted ? const Color(0xFF16A34A) : const Color(0xFFE2E8F0),
        margin: const EdgeInsets.only(bottom: 16),
      ),
    );
  }

  Widget _buildFileCard({
    required String title,
    required String subtitle,
    required String tag,
    required Color tagColor,
  }) {
    return Container(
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              CircleAvatar(radius: 2.5, backgroundColor: tagColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  tag,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: tagColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pratinjau berkas dibuka.')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFEFF6FF),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                  icon: const Icon(
                    Icons.remove_red_eye_outlined,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  label: const Text(
                    'Pratinjau',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Berkas berhasil diunduh.')),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFEFF6FF),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                  icon: const Icon(
                    Icons.download_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  label: const Text(
                    'Unduh',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
