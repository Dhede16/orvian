import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/models/app_models.dart';
import '../../../core/widgets/status_badge.dart';
import '../../broadcast/screens/broadcast_screen.dart';
import '../../proposal/screens/proposal_tracking_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final EventItem event;
  final int initialTabIndex;

  const EventDetailScreen({
    super.key,
    required this.event,
    this.initialTabIndex = 0,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTabIndex;
  }

  String _formatJuta(int value) {
    final juta = value / 1000000;
    return 'Rp ${juta.toStringAsFixed(1).replaceAll('.', ',')} Jt';
  }

  void _showParticipantsSheet(AppState state, EventItem event) {
    final list = state.eventParticipants.where((p) => p.eventId == event.id).toList();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Peserta & Panitia (${event.registered}/${event.capacity})',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                ElevatedButton(
                  onPressed: () {
                    state.registerForEvent(event.id);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Anda berhasil terdaftar pada event ini!'), backgroundColor: AppColors.success),
                    );
                  },
                  child: const Text('Daftar'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (list.isEmpty)
              const Text('Belum ada peserta tercatat secara lokal.', style: TextStyle(fontSize: 12.5))
            else
              ...list.map(
                (p) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(child: Icon(Icons.person, size: 18)),
                  title: Text(p.memberName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: Text(p.committeeRole, style: const TextStyle(fontSize: 11.5)),
                  trailing: StatusBadge.blue(p.registrationStatus),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showAssignCommitteeDialog(AppState state) {
    final roleCtrl = TextEditingController(text: 'Koordinator Acara');
    String selectedMember = state.members.isNotEmpty ? state.members.first.name : state.currentUser.name;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Tunjuk Panitia Event'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedMember,
                items: state.members.map((m) => DropdownMenuItem(value: m.name, child: Text(m.name))).toList(),
                onChanged: (v) => setDlgState(() => selectedMember = v ?? selectedMember),
                decoration: const InputDecoration(labelText: 'Pilih Anggota'),
              ),
              const SizedBox(height: 10),
              TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Peran Kepanitiaan')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                state.assignCommitteeMember(
                  eventId: widget.event.id,
                  memberName: selectedMember,
                  committeeRole: roleCtrl.text.trim().isEmpty ? 'Panitia' : roleCtrl.text.trim(),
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

  void _showAddRundownDialog(AppState state) {
    final timeCtrl = TextEditingController(text: '16:00 – 17:30 WIB');
    final actCtrl = TextEditingController();
    final picCtrl = TextEditingController(text: 'Divisi Acara');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Agenda Rundown'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Waktu')),
            const SizedBox(height: 8),
            TextField(controller: actCtrl, decoration: const InputDecoration(labelText: 'Nama Sesi / Kegiatan')),
            const SizedBox(height: 8),
            TextField(controller: picCtrl, decoration: const InputDecoration(labelText: 'PIC / Lokasi')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (actCtrl.text.trim().isEmpty) return;
              state.addEventRundown(
                eventId: widget.event.id,
                timeSlot: timeCtrl.text.trim(),
                activity: actCtrl.text.trim(),
                pic: picCtrl.text.trim(),
              );
              Navigator.of(ctx).pop();
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final currentEvent = state.events.firstWhere(
          (e) => e.id == widget.event.id,
          orElse: () => widget.event,
        );
        return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Event'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (val) {
              if (val == 'toggle_priority') {
                state.toggleEventPriority(currentEvent.id);
              } else if (val == 'status_live') {
                state.updateEvent(currentEvent.copyWith(status: 'Berlangsung'));
              } else if (val == 'status_done') {
                state.updateEvent(currentEvent.copyWith(status: 'Selesai', readinessPercent: 100));
              } else if (val == 'delete') {
                state.deleteEvent(currentEvent.id);
                Navigator.of(context).pop();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'toggle_priority', child: Text('Tandai / Lepas Prioritas Organisasi')),
              PopupMenuItem(value: 'status_live', child: Text('Set Status: Sedang Berlangsung')),
              PopupMenuItem(value: 'status_done', child: Text('Set Status: Selesai')),
              PopupMenuItem(value: 'delete', child: Text('Hapus / Batalkan Event')),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Big Event Banner
            Container(
              height: 190,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F3E99), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.35,
                      child: Image.network(
                        'https://images.unsplash.com/photo-1511632765486-a01980e01a18?w=800',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: StatusBadge.amber('Pendaftaran Dibuka'),
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: StatusBadge.blue(widget.event.category, icon: Icons.groups_rounded),
                  ),
                  Positioned(
                    bottom: 14,
                    left: 14,
                    right: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_month_rounded, size: 13, color: Colors.white70),
                            const SizedBox(width: 4),
                            Text(widget.event.dateText, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
                            const SizedBox(width: 6),
                            const Text('•', style: TextStyle(color: Colors.white70)),
                            const SizedBox(width: 6),
                            const Icon(Icons.location_on_outlined, size: 13, color: Colors.white70),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.event.location,
                                style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.event.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Kesiapan Panitia & Berkas Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Kesiapan Panitia & Berkas',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Pembaruan otomatis sistem ORVIAN',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${widget.event.readinessPercent}%',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: widget.event.readinessPercent / 100,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('7 dari 9 modul selesai diverifikasi', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                      Text('Status: Optimal', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ],
                  ),
                ],
              ),
            ),
            // 3. Perhatian Tenggat Berkas Banner (EV-09)
            if (widget.event.reminderTag != null || widget.event.revisionTag != null) ...[
              const SizedBox(height: 14),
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
                        child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 16),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Perhatian Tenggat Berkas (EV-09)',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF991B1B)),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF991B1B),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('H-3', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Proposal kegiatan membutuhkan revisi lembar pengesahan Dekanat sebelum verifikasi anggaran dicairkan.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF7F1D1D), height: 1.35),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFCA5A5)),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.schedule_rounded, size: 13, color: Color(0xFFDC2626)),
                            SizedBox(width: 4),
                            Text(
                              'Tenggat Proposal Dekanat H-3',
                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFFDC2626)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFCA5A5)),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.edit_note_rounded, size: 15, color: Color(0xFFDC2626)),
                            SizedBox(width: 4),
                            Text(
                              'Revisi LPJ Dekanat',
                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFFDC2626)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ],
            const SizedBox(height: 14),

            // 4. Two Metric Cards (Peserta & Realisasi Kas)
            Row(
              children: [
                Expanded(
                  child: Container(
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
                          children: const [
                            Text('Peserta Terdaftar', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                            Icon(Icons.person_add_alt_1_outlined, size: 16, color: AppColors.primary),
                          ],
                        ),
                        const SizedBox(height: 8),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${currentEvent.registered} ',
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                              ),
                              TextSpan(
                                text: '/${currentEvent.capacity}',
                                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: currentEvent.capacity == 0
                                ? 0
                                : currentEvent.registered / currentEvent.capacity,
                            minHeight: 4,
                            backgroundColor: const Color(0xFFE2E8F0),
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${currentEvent.capacity == 0 ? 0 : (currentEvent.registered / currentEvent.capacity * 100).round()}% Kuota terisi',
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => _showParticipantsSheet(state, currentEvent),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              backgroundColor: const Color(0xFFEFF6FF),
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Lihat Peserta >', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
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
                          children: const [
                            Text('Realisasi Kas (EV-06)', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            Icon(Icons.payments_outlined, size: 16, color: Color(0xFFD97706)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatJuta(widget.event.budgetRealized),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
                        ),
                        Text(
                          'dari ${_formatJuta(widget.event.budgetTarget)} target',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: widget.event.budgetTarget == 0
                                ? 0
                                : widget.event.budgetRealized / widget.event.budgetTarget,
                            minHeight: 4,
                            backgroundColor: const Color(0xFFE2E8F0),
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.event.budgetTarget == 0 ? 0 : (widget.event.budgetRealized / widget.event.budgetTarget * 100).round()}% Terserap',
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFFD97706)),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: const [
                            CircleAvatar(radius: 3, backgroundColor: AppColors.primary),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Tersinkron Modul Kas',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.primary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 5. Segmented Tabs: Kepanitiaan, Rundown, Proposal & LPJ
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildSubTab(0, 'Kepanitiaan'),
                  _buildSubTab(1, 'Rundown'),
                  _buildSubTab(2, 'Proposal & LPJ'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab Content
            if (_selectedTab == 0) _buildKepanitiaanSection(),
            if (_selectedTab == 1) _buildRundownSection(),
            if (_selectedTab == 2) _buildProposalSection(),

            const SizedBox(height: 20),

            // Bottom CTA Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      if (_selectedTab == 1) {
                        _showAddRundownDialog(state);
                      } else {
                        _showAssignCommitteeDialog(state);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFEFF6FF),
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.tune_rounded, size: 16, color: AppColors.primary),
                    label: const Text('Kelola Panitia\n& Rundown', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const BroadcastScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.campaign_rounded, size: 18),
                    label: const Text('Broadcast ke\nPanitia', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildSubTab(int index, String title) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              title,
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

  Widget _buildKepanitiaanSection() {
    final state = AppState();
    final committee = state.eventParticipants
        .where((p) => p.eventId == widget.event.id && p.registrationStatus == 'Panitia')
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Struktur Inti Organisasi',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                Text(
                  '${committee.length} Pejabat Inti & Koordinator Terdaftar',
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAssignCommitteeDialog(state),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                foregroundColor: AppColors.primary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.person_add_alt, size: 14),
              label: const Text('+ Tunjuk Panitia', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (committee.isEmpty)
          const Text('Belum ada panitia ditunjuk untuk event ini.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary))
        else
          ...committee.map((p) {
            final initials = p.memberName.split(' ').map((e) => e[0]).take(2).join();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildPanitiaCard(
                initials: initials,
                name: p.memberName,
                role: p.committeeRole,
                badgeText: p.registrationStatus,
                badgeBg: const Color(0xFFEFF6FF),
                badgeColor: AppColors.primary,
              ),
            );
          }),
      ],
    );
  }

  Widget _buildPanitiaCard({
    required String initials,
    required String name,
    required String role,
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
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primary,
            child: Text(
              initials,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(role, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              badgeText,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: badgeColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRundownSection() {
    final state = AppState();
    final rundowns = state.eventRundowns.where((r) => r.eventId == widget.event.id).toList();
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
              Text('Rundown ${widget.event.title}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              TextButton(
                onPressed: () => _showAddRundownDialog(state),
                child: const Text('+ Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (rundowns.isEmpty)
            const Text('Belum ada agenda rundown.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary))
          else
            ...rundowns.map((r) => _buildRundownItem(r.timeSlot, r.activity, r.pic)),
        ],
      ),
    );
  }

  Widget _buildRundownItem(String time, String title, String loc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(6)),
            child: Text(time, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                Text(loc, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProposalSection() {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProposalTrackingScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Proposal_LDKM_Final_v2.pdf', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  Text('Status: Menunggu Acc Dekanat (Tahap 3)', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

