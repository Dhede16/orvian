import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../beranda/screens/beranda_screen.dart';
import '../../event/screens/event_list_screen.dart';
import '../../kas/screens/kas_screen.dart';
import '../../operasional/screens/operasional_screen.dart';
import '../../auth/screens/profile_screen.dart';
import '../../broadcast/screens/broadcast_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final int initialIndex;

  const MainNavigationShell({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  void _openNotifications() {
    final state = AppState();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pusat Notifikasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                if (state.unreadNotificationCount > 0)
                  TextButton(
                    onPressed: () {
                      state.markAllNotificationsRead();
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Tandai dibaca'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (state.notifications.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('Belum ada notifikasi.'),
              )
            else
              ...state.notifications.take(5).map(
                  (notif) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: notif.isRead ? const Color(0xFFF1F5F9) : AppColors.primaryLight,
                      child: Icon(
                        notif.category == 'aset'
                            ? Icons.inventory_2_outlined
                            : notif.category == 'tenggat'
                                ? Icons.schedule_rounded
                                : Icons.notifications_active_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(notif.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    subtitle: Text('${notif.body}\n${notif.timeText}', style: const TextStyle(fontSize: 11.5)),
                  ),
                ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BroadcastScreen()),
                  );
                },
                icon: const Icon(Icons.campaign_rounded, size: 18),
                label: const Text('Buka Broadcast Pengumuman'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final screens = [
      BerandaScreen(onNavigateTab: _onTabSelected),
      const EventListScreen(),
      const KasScreen(),
      const OperasionalScreen(),
    ];

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppHeader(
            onProfileTap: _openProfile,
            onNotificationTap: _openNotifications,
          ),
          body: Column(
            children: [
              if (!state.isOnline)
                Container(
                  width: double.infinity,
                  color: const Color(0xFFFEF3C7),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 15, color: Color(0xFF92400E)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Anda sedang offline • Belum tersinkronisasi (${state.pendingSyncCount} data menunggu)',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: screens,
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border, width: 1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: _onTabSelected,
              elevation: 0,
              backgroundColor: Colors.white,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textSecondary,
              selectedLabelStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_rounded),
                  activeIcon: Icon(Icons.grid_view_rounded, color: AppColors.primary),
                  label: 'Beranda',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_month_outlined),
                  activeIcon: Icon(Icons.calendar_month_rounded, color: AppColors.primary),
                  label: 'Event',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  activeIcon: Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary),
                  label: 'Kas',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.inventory_2_outlined),
                  activeIcon: Icon(Icons.inventory_2_rounded, color: AppColors.primary),
                  label: 'Operasional',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
