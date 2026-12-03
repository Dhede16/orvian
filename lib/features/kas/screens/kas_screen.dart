import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/services/pdf_report_service.dart';
import '../../../core/services/rbac_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../core/models/app_models.dart';
import '../../../core/widgets/status_badge.dart';
import 'record_transaction_screen.dart';
import 'dues_monitoring_screen.dart';

class KasScreen extends StatefulWidget {
  const KasScreen({super.key});

  @override
  State<KasScreen> createState() => _KasScreenState();
}

class _KasScreenState extends State<KasScreen> {
  int _selectedFilter = 0; // 0: Semua, 1: Pemasukan, 2: Pengeluaran, 3: Iuran
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  Future<void> _exportPdf(AppState state) async {
    String selectedRange = 'November 2025';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Unduh Laporan Kas PDF'),
          content: DropdownButtonFormField<String>(
            initialValue: selectedRange,
            items: const [
              DropdownMenuItem(value: 'November 2025', child: Text('Bulan November 2025')),
              DropdownMenuItem(value: 'Semester Ganjil 2025', child: Text('Semester Ganjil 2025')),
              DropdownMenuItem(value: 'Semua Periode', child: Text('Semua Periode')),
            ],
            onChanged: (v) => setDlg(() => selectedRange = v ?? selectedRange),
            decoration: const InputDecoration(labelText: 'Rentang Tanggal'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
            ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Buat PDF')),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    try {
      await PdfReportService.previewOrSharePdf(
        orgName: state.currentOrg,
        periodLabel: selectedRange,
        totalKas: state.totalKas,
        mandiriBalance: state.mandiriBalance,
        cashBalance: state.cashBalance,
        transactions: state.transactions,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF dibuat (${state.transactions.length} transaksi). Preview: $e')),
      );
    }
  }

  void _showCashflowChart(AppState state) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Grafik Tren Pemasukan & Pengeluaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Perbandingan bulanan dalam jutaan Rupiah (KU-11)', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            SizedBox(
              height: 210,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  barGroups: [
                    _makeBarGroup(0, 4.2, 2.8),
                    _makeBarGroup(1, 5.1, 3.2),
                    _makeBarGroup(2, 3.8, 1.9),
                    _makeBarGroup(3, state.monthlyIncome / 1000000, state.monthlyExpense / 1000000),
                  ],
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          const labels = ['Agu', 'Sep', 'Okt', 'Nov'];
                          final idx = val.toInt();
                          return Text(idx >= 0 && idx < labels.length ? labels[idx] : '', style: const TextStyle(fontSize: 11));
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                CircleAvatar(radius: 5, backgroundColor: AppColors.primary),
                SizedBox(width: 6),
                Text('Pemasukan', style: TextStyle(fontSize: 11.5)),
                SizedBox(width: 16),
                CircleAvatar(radius: 5, backgroundColor: Color(0xFFF59E0B)),
                SizedBox(width: 6),
                Text('Pengeluaran', style: TextStyle(fontSize: 11.5)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _makeBarGroup(int x, double income, double expense) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(toY: income, color: AppColors.primary, width: 12, borderRadius: BorderRadius.circular(4)),
        BarChartRodData(toY: expense, color: const Color(0xFFF59E0B), width: 12, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final filteredTransactions = state.transactions.where((tx) {
          if (_selectedFilter == 1) return tx.type == 'in';
          if (_selectedFilter == 2) return tx.type == 'out';
          if (_selectedFilter == 3) return tx.type == 'dues';
          return true;
        }).toList();
        final totalMembers = state.duesList.length;
        final paidMembers = state.duesList.where((member) => member.status == 'Lunas').length;
        final arrearsMembers = state.duesList.where((member) => member.status != 'Lunas').length;
        final duesProgress = totalMembers == 0 ? 0.0 : paidMembers / totalMembers;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusBadge.amber('KAS ${state.currentOrg.toUpperCase()}'),
                        const SizedBox(height: 4),
                        const Text(
                          'Laporan Kas',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _exportPdf(state),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEFF6FF),
                        foregroundColor: AppColors.primary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.download_rounded, size: 16),
                      label: const Text('Unduh PDF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 1. TOTAL KAS ORGANISASI CARD (Gradient Navy)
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
                        color: const Color(0xFF0F3E99).withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: const [
                                Icon(Icons.account_balance_wallet_rounded, color: Colors.white70, size: 18),
                                SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Total Kas Organisasi',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
                                  '+18.4% bln ini',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Text(
                        currencyFormat.format(state.totalKas),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pembaruan: ${state.lastSync}',
                        style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7)),
                      ),
                      const SizedBox(height: 14),
                      const Divider(color: Colors.white24, height: 1),
                      const SizedBox(height: 12),

                      // Breakdown accounts
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: const [
                                CircleAvatar(radius: 3.5, backgroundColor: Color(0xFFF59E0B)),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Bank Mandiri (137-00-xxxx)',
                                    style: TextStyle(fontSize: 12, color: Colors.white),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            currencyFormat.format(state.mandiriBalance),
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: const [
                                CircleAvatar(radius: 3.5, backgroundColor: Color(0xFF93C5FD)),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Kas Tunai Bendahara',
                                    style: TextStyle(fontSize: 12, color: Colors.white),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            currencyFormat.format(state.cashBalance),
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Summary Boxes (Pemasukan & Pengeluaran)
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.arrow_downward_rounded, size: 14, color: Color(0xFFD97706)),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(6)),
                                  child: const Text('Masuk', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB45309))),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text('Pemasukan Nov', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            const SizedBox(height: 2),
                            Text(
                              '+${currencyFormat.format(state.monthlyIncome)}',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFFB45309)),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            const Text('Iuran + Sponsorship', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDC2626).withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.arrow_upward_rounded, size: 14, color: Color(0xFFDC2626)),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(6)),
                                  child: const Text('Keluar', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF991B1B))),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text('Pengeluaran Nov', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            const SizedBox(height: 2),
                            Text(
                              '-${currencyFormat.format(state.monthlyExpense)}',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFFDC2626)),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            const Text('Operasional & Logistik', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 3. Iuran Wajib Anggota Card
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
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.groups_rounded, color: AppColors.primary, size: 20),
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Iuran Wajib Anggota', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis),
                                      Text('${state.duesPeriod} • Rp ${state.duesMonthlyAmount}/bln', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge.red('$arrearsMembers Belum Bayar'),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            '${(duesProgress * 100).round()}% Terkumpul',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                          Text(
                            '$paidMembers dari $totalMembers Anggota Lunas',
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: duesProgress,
                          minHeight: 6,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const DuesMonitoringScreen()),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFFF0FDF4),
                                side: const BorderSide(color: Color(0xFFBBF7D0)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                              icon: const Icon(Icons.chat_outlined, size: 16, color: Color(0xFF16A34A)),
                              label: const Text('Reminder WA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF16A34A))),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const DuesMonitoringScreen()),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFFEFF6FF),
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                              icon: const Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.primary),
                              label: const Text('Cek Penunggak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 3b. Pengajuan Reimburse (KU-09)
                if (state.reimbursements.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Pengajuan Reimburse (KU-09)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const RecordTransactionScreen(initialTab: 2)),
                          );
                        },
                        child: const Text('+ Ajukan'),
                      ),
                    ],
                  ),
                  ...state.reimbursements.take(3).map((rmb) {
                    final canApprove = RbacService.canApproveReimburse(state.currentUser.role);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(rmb.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                                Text(
                                  '${rmb.requesterName} • ${currencyFormat.format(rmb.amount)}',
                                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (rmb.status == 'Menunggu' && canApprove) ...[
                            IconButton(
                              tooltip: 'Tolak',
                              icon: const Icon(Icons.close_rounded, color: AppColors.error, size: 20),
                              onPressed: () => state.rejectReimbursement(rmb.id),
                            ),
                            ElevatedButton(
                              onPressed: () => state.approveReimbursement(rmb.id),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                backgroundColor: AppColors.success,
                              ),
                              child: const Text('Setujui', style: TextStyle(fontSize: 11)),
                            ),
                          ] else
                            StatusBadge(
                              label: rmb.status,
                              backgroundColor: rmb.status == 'Disetujui'
                                  ? const Color(0xFFDCFCE7)
                                  : (rmb.status == 'Ditolak' ? const Color(0xFFFEE2E2) : const Color(0xFFFEF3C7)),
                              textColor: rmb.status == 'Disetujui'
                                  ? const Color(0xFF166534)
                                  : (rmb.status == 'Ditolak' ? const Color(0xFF991B1B) : const Color(0xFF92400E)),
                            ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                ],

                // 4. Riwayat Transaksi Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Riwayat Transaksi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showCashflowChart(state),
                      child: const Text('Lihat Grafik', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(0, 'Semua'),
                      _buildFilterChip(1, 'Pemasukan'),
                      _buildFilterChip(2, 'Pengeluaran'),
                      _buildFilterChip(3, 'Iuran'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Transaction Items List
                if (filteredTransactions.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Text('Belum ada transaksi kas tercatat', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                    ),
                  )
                else
                  ...filteredTransactions.map((tx) => _buildTransactionCard(tx)),
                const SizedBox(height: 20),

                // Catat Transaksi Baru Fixed / Floating Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (!RbacService.canRecordCash(state.currentUser.role)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Hanya Bendahara yang dapat mencatat transaksi kas. Gunakan menu Reimburse untuk pengajuan dana.'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RecordTransactionScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                    label: const Text('Catat Transaksi Baru', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(int index, String label) {
    final isSelected = _selectedFilter == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (val) => setState(() => _selectedFilter = index),
        selectedColor: AppColors.primary,
        backgroundColor: const Color(0xFFEFF4FA),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isSelected ? Colors.white : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildTransactionCard(TransactionItem tx) {
    final isIncome = tx.type == 'in' || tx.type == 'dues';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isIncome ? const Color(0xFFFEF3C7) : const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: isIncome ? const Color(0xFFD97706) : const Color(0xFFDC2626),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tx.category,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.primary),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        tx.date,
                        style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}${currencyFormat.format(tx.amount)}',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: isIncome ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  CircleAvatar(
                    radius: 3,
                    backgroundColor: tx.account.contains('Mandiri') ? const Color(0xFFF59E0B) : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    tx.account.contains('Mandiri') ? 'Mandiri' : 'Tunai',
                    style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                  ),
                  if (RbacService.canRecordCash(AppState().currentUser.role) && tx.reversalOfId == null) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        AppState().reverseTransaction(tx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Transaksi pembalik dibuat untuk koreksi audit.')),
                        );
                      },
                      child: const Icon(Icons.undo_rounded, size: 15, color: AppColors.primary),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

