import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/services/rbac_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../../event/screens/create_event_screen.dart';
import '../../event/screens/event_detail_screen.dart';
import '../../kas/screens/record_transaction_screen.dart';
import '../../kas/screens/dues_monitoring_screen.dart';
import '../../operasional/screens/loan_form_screen.dart';
import '../../operasional/widgets/qr_attendance_sheet.dart';
import '../../proposal/screens/proposal_tracking_screen.dart';
import '../../broadcast/screens/broadcast_screen.dart';

class BerandaScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const BerandaScreen({super.key, this.onNavigateTab});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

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
                // 1. User Greeting & Role Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Halo, ${state.currentUser.name.split(' ').first} ',
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const Text('👋', style: TextStyle(fontSize: 18)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Siap memimpin koordinasi organisasi hari ini?',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: state.currentUser.division,
                      backgroundColor: const Color(0xFFEFF6FF),
                      textColor: const Color(0xFF1E40AF),
                      dotColor: AppColors.accent,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 2. TOTAL SALDO KAS AKTIF CARD (Gradient Navy)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F3E99), Color(0xFF0A296D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F3E99).withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.account_balance_wallet_rounded, color: Colors.white70, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'TOTAL SALDO KAS AKTIF',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.trending_up_rounded, size: 13, color: Colors.white),
                                SizedBox(width: 4),
                                Text(
                                  '+12% bln ini',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Nominal
                      Text(
                        currencyFormat.format(state.totalKas),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Diperbarui: ${state.lastSync}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Income & Expense Sub-Boxes
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.arrow_downward_rounded, size: 14, color: Colors.white),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Pemasukan',
                                          style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: 0.8)),
                                        ),
                                        Text(
                                          currencyFormat.format(state.monthlyIncome),
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.arrow_upward_rounded, size: 14, color: Colors.white),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Pengeluaran',
                                          style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: 0.8)),
                                        ),
                                        Text(
                                          currencyFormat.format(state.monthlyExpense),
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // 3 Action Buttons (Catat Kas, Reimburse, Bayar Iuran)
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                if (!RbacService.canRecordCash(state.currentUser.role)) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Hanya Bendahara yang dapat menambah atau mengubah transaksi kas.'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const RecordTransactionScreen(initialTab: 0),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.add_circle_outline_rounded, size: 15, color: AppColors.primary),
                                    SizedBox(width: 6),
                                    Text(
                                      'Catat Kas',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const RecordTransactionScreen(initialTab: 2),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.receipt_long_rounded, size: 15, color: Colors.white),
                                    SizedBox(width: 6),
                                    Text(
                                      'Reimburse',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const DuesMonitoringScreen(),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.payments_outlined, size: 15, color: Colors.white),
                                    SizedBox(width: 6),
                                    Text(
                                      'Bayar Iuran',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // 3. AKSI CEPAT SECTION
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Aksi Cepat',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: (ctx) => Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Semua Fitur ORVIAN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    ActionChip(
                                      avatar: const Icon(Icons.event_available_rounded, size: 16),
                                      label: const Text('Buat Event'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CreateEventScreen()));
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.payments_outlined, size: 16),
                                      label: const Text('Monitoring Iuran'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DuesMonitoringScreen()));
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.qr_code_2_rounded, size: 16),
                                      label: const Text('Presensi QR'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        widget.onNavigateTab?.call(3);
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.inventory_2_outlined, size: 16),
                                      label: const Text('Inventaris & Pinjam'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoanFormScreen()));
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.description_outlined, size: 16),
                                      label: const Text('Proposal & LPJ'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProposalTrackingScreen()));
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.campaign_outlined, size: 16),
                                      label: const Text('Broadcast'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BroadcastScreen()));
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: const [
                          Text(
                            'Semua Fitur',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 4 Grid Action Cards
                Row(
                  children: [
                    _buildActionItem(
                      icon: Icons.qr_code_scanner_rounded,
                      label: 'Presensi\nRapat',
                      bgColor: const Color(0xFFFEF3C7),
                      iconColor: const Color(0xFFD97706),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const QrAttendanceSheet(),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    _buildActionItem(
                      icon: Icons.build_rounded,
                      label: 'Pinjam\nAset',
                      bgColor: const Color(0xFFDBEAFE),
                      iconColor: const Color(0xFF2563EB),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LoanFormScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    _buildActionItem(
                      icon: Icons.description_rounded,
                      label: 'Buat\nProposal',
                      bgColor: const Color(0xFFEDE9FE),
                      iconColor: const Color(0xFF7C3AED),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ProposalTrackingScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    _buildActionItem(
                      icon: Icons.campaign_rounded,
                      label: 'Broadcast',
                      bgColor: const Color(0xFFFEE2E2),
                      iconColor: const Color(0xFFDC2626),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const BroadcastScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // 4. LIVE RAPAT HARI INI CARD
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              CircleAvatar(radius: 4, backgroundColor: AppColors.error),
                              SizedBox(width: 6),
                              Text(
                                'LIVE RAPAT HARI INI',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              '14:00 – Selesai',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.activeAttendanceSession?.title ?? 'Belum ada sesi rapat aktif',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        state.activeAttendanceSession?.room ?? 'Buka sesi presensi di tab Operasional',
                                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Circular Gauge
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 48,
                                height: 48,
                                child: CircularProgressIndicator(
                                  value: state.attendancePercent,
                                  strokeWidth: 5,
                                  backgroundColor: const Color(0xFFE2E8F0),
                                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
                                ),
                              ),
                              Text(
                                '${(state.attendancePercent * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Attendance Progress Bar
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
                            '${state.attendancePresent} dari ${state.attendanceTotal} Hadir',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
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
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Scanner Button
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: state.activeAttendanceSession == null
                              ? () => widget.onNavigateTab?.call(3)
                              : () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => const QrAttendanceSheet(),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF59E0B),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.qr_code_scanner_rounded, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Buka Scanner Presensi',
                                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // 5. AGENDA UTAMA TERDEKAT
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Agenda Utama Terdekat',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    StatusBadge.amber(state.events.isEmpty ? 'Belum Ada Agenda' : '${state.events.length} Agenda'),
                  ],
                ),
                const SizedBox(height: 12),

                if (state.events.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.event_note_outlined, size: 32, color: AppColors.textSecondary),
                        const SizedBox(height: 8),
                        const Text(
                          'Belum ada event tersinkron',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Hubungkan ke Supabase atau buat event baru di tab Event.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const CreateEventScreen()),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: const Text('Buat Event Baru'),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Builder(
                    builder: (context) {
                      final featuredEvent = state.events.firstWhere(
                        (e) => e.isPriority,
                        orElse: () => state.events.first,
                      );
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  StatusBadge.blue(featuredEvent.category),
                                  StatusBadge.amber(featuredEvent.status),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                featuredEvent.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (featuredEvent.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  featuredEvent.description,
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.35),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.borderLight),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.schedule_rounded, size: 15, color: AppColors.primary),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(featuredEvent.dateText, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.meeting_room_outlined, size: 15, color: AppColors.primary),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(featuredEvent.location, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Kesiapan Panitia & Berkas', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                  Text('${featuredEvent.readinessPercent}% Siap', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: featuredEvent.readinessPercent / 100,
                                  minHeight: 6,
                                  backgroundColor: const Color(0xFFE2E8F0),
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                                ),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                height: 44,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => EventDetailScreen(event: featuredEvent),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Lihat Detail & Rundown', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                                      SizedBox(width: 6),
                                      Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 22),

                // 6. LOGISTIK & ASET SECTION
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Logistik & Aset',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: const BoxDecoration(
                            color: Color(0xFFDC2626),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${state.inventory.where((i) => i.borrowedUnits > 0).length}',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: (ctx) => Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Semua Fitur ORVIAN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    ActionChip(
                                      avatar: const Icon(Icons.event_available_rounded, size: 16),
                                      label: const Text('Buat Event'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CreateEventScreen()));
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.payments_outlined, size: 16),
                                      label: const Text('Monitoring Iuran'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DuesMonitoringScreen()));
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.qr_code_2_rounded, size: 16),
                                      label: const Text('Presensi QR'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        widget.onNavigateTab?.call(3);
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.inventory_2_outlined, size: 16),
                                      label: const Text('Inventaris & Pinjam'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoanFormScreen()));
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.description_outlined, size: 16),
                                      label: const Text('Proposal & LPJ'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProposalTrackingScreen()));
                                      },
                                    ),
                                    ActionChip(
                                      avatar: const Icon(Icons.campaign_outlined, size: 16),
                                      label: const Text('Broadcast'),
                                      onPressed: () {
                                        Navigator.of(ctx).pop();
                                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BroadcastScreen()));
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Kelola Semua',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sub Header with Warning Badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.inventory_2_outlined, color: AppColors.primary, size: 18),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${state.inventory.fold<int>(0, (sum, i) => sum + i.borrowedUnits)} Unit Sedang Dipinjam',
                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                                  ),
                                  const Text(
                                    'Departemen & Panitia',
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          StatusBadge.red('Tenggat Hari Ini', icon: Icons.warning_amber_rounded),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Borrowed items chips (dynamic from state)
                      ...state.inventory.where((i) => i.borrowedUnits > 0).take(3).map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _buildBorrowedItemChip(
                                icon: Icons.inventory_2_outlined,
                                title: '${item.name} (${item.borrowedUnits} Unit)',
                                badgeText: item.borrower ?? 'Dipinjam',
                                badgeBg: const Color(0xFFEFF6FF),
                                badgeColor: const Color(0xFF1E40AF),
                              ),
                            ),
                          ),
                      const SizedBox(height: 6),

                      // Bottom action row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'Harap verifikasi pengembalian fisik sebelum 17:00 WIB',
                              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const LoanFormScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              'Cek Form',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ],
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

  Widget _buildActionItem({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBorrowedItemChip({
    required IconData icon,
    required String title,
    required String badgeText,
    required Color badgeBg,
    required Color badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badgeText,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: badgeColor),
            ),
          ),
        ],
      ),
    );
  }
}

