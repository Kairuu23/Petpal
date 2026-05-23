import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/petpal_logo.dart';
import 'admin/admin_dashboard_screen.dart';
import 'appointments/appointment_list_screen.dart';
import 'history/history_screen.dart';
import 'notifications/reminder_list_screen.dart';
import 'pets/pet_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.initialTab});

  final int? initialTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _didSetInitial = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final items = appState.isAdmin
            ? <_NavItem>[
                const _NavItem(
                  label: 'Admin',
                  icon: Icons.admin_panel_settings,
                  child: AdminDashboardScreen(),
                ),
              ]
            : <_NavItem>[
                const _NavItem(label: 'Pets', icon: Icons.pets, child: PetListScreen()),
                const _NavItem(
                  label: 'Appointments',
                  icon: Icons.event,
                  child: AppointmentListScreen(),
                ),
                const _NavItem(label: 'History', icon: Icons.history, child: HistoryScreen()),
                const _NavItem(
                  label: 'Reminders',
                  icon: Icons.notifications,
                  child: ReminderListScreen(),
                ),
              ];

        if (!_didSetInitial && widget.initialTab != null) {
          final maxIndex = items.length - 1;
          _selectedIndex = widget.initialTab!.clamp(0, maxIndex);
          _didSetInitial = true;
        }

        if (_selectedIndex >= items.length) {
          _selectedIndex = 0;
        }

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: PetPalColors.navy,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.pets, size: 18, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Text(items[_selectedIndex].label),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout),
                tooltip: 'Logout',
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                if (!appState.isAdmin && _selectedIndex == 0)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: PetPalLogo(size: 88, showTitle: false),
                  ),
                Expanded(child: items[_selectedIndex].child),
              ],
            ),
          ),
          bottomNavigationBar: items.length < 2
              ? null
              : BottomNavigationBar(
                  currentIndex: _selectedIndex,
                  onTap: (index) => setState(() => _selectedIndex = index),
                  type: BottomNavigationBarType.fixed,
                  items: items
                      .map(
                        (item) => BottomNavigationBarItem(
                          icon: Icon(item.icon),
                          label: item.label,
                        ),
                      )
                      .toList(),
                ),
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await context.read<AppState>().logout();
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }
}

class _NavItem {
  const _NavItem({required this.label, required this.icon, required this.child});

  final String label;
  final IconData icon;
  final Widget child;
}
