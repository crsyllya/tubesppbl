import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../theme.dart';
import '../constans.dart';
import 'admin_dashboard.dart';
import 'verify_event_page.dart' hide AdminDashboardScreen;
import 'manage_user_page.dart';
import 'admin_event_page.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;

  final _navItems = const [
    _NavItem(icon: Icons.dashboard_outlined,     activeIcon: Icons.dashboard,        label: 'Dashboard'),
    _NavItem(icon: Icons.verified_outlined,      activeIcon: Icons.verified,         label: 'Verification'),
    _NavItem(icon: Icons.people_outline,         activeIcon: Icons.people,           label: 'Users'),
    _NavItem(icon: Icons.event_outlined,         activeIcon: Icons.event,            label: 'Events'),
  ];

  final _pages = [
    const AdminDashboardScreen(),
    const VerifyEventPage(),
    const ManageUserPage(),
    const AdminEventsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    return Scaffold(
      body: Row(
        children: [
          // ── Sidebar ──────────────────────────────────────────────────────
          Container(
            width: 200,
            decoration: AppDecorations.sidebar,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Brand
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                    child: Text('EventEast', style: AppTextStyles.brandLogo),
                  ),

                  // Nav items
                  ..._navItems.asMap().entries.map((e) {
                    final isActive = e.key == _selectedIndex;
                    return _SidebarItem(
                      item: e.value,
                      isActive: isActive,
                      onTap: () => setState(() => _selectedIndex = e.key),
                    );
                  }),

                  const Spacer(),

                  // User info + logout
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Divider(color: Colors.white12),
                        const SizedBox(height: 8),
                        Row(children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.primaryLight,
                            child: Text(
                              (user?.name ?? 'A')[0].toUpperCase(),
                              style: AppTextStyles.labelSmall
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user?.name ?? 'Admin',
                                    style: AppTextStyles.label
                                        .copyWith(color: Colors.white),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                Text('Administrator',
                                    style: AppTextStyles.caption
                                        .copyWith(color: AppColors.navItemDefault)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.logout,
                                color: AppColors.navItemDefault, size: 18),
                            onPressed: _logout,
                            tooltip: 'Logout',
                          ),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Main content ─────────────────────────────────────────────────
          Expanded(
            child: _pages[_selectedIndex],
          ),
        ],
      ),
    );
  }

  void _logout() async {
    await context.read<UserProvider>().logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem(
      {required this.icon,
      required this.activeIcon,
      required this.label});
}

class _SidebarItem extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;
  const _SidebarItem(
      {required this.item, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.12) : Colors.transparent,
          borderRadius: AppRadius.mdBorderRadius,
          border: isActive
              ? Border(
                  left: BorderSide(color: AppColors.primaryLight, width: 3))
              : null,
        ),
        child: Row(children: [
          Icon(
            isActive ? item.activeIcon : item.icon,
            color: isActive ? Colors.white : AppColors.navItemDefault,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            item.label,
            style: isActive
                ? AppTextStyles.navLabelActive.copyWith(fontSize: 14)
                : AppTextStyles.navLabel.copyWith(fontSize: 14),
          ),
        ]),
      ),
    );
  }
}