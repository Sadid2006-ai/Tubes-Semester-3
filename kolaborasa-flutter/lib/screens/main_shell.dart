import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/dev_account_switcher.dart';
import 'home_page.dart';
import 'idea_list_page.dart';
import 'placeholder_page.dart';

class _ShellTab {
  final String id;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Widget page;

  const _ShellTab({
    required this.id,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.page,
  });
}

/// Satu shell utama dengan BottomNavigationBar yang menjaga posisi scroll tiap tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTabIndex;
  }

  void _switchToTabId(String tabId, AuthProvider auth) {
    final tabs = _buildTabs(auth);
    final idx = tabs.indexWhere((t) => t.id == tabId);
    if (idx != -1) {
      setState(() => _currentIndex = idx);
    }
  }

  List<_ShellTab> _buildTabs(AuthProvider auth) {
    final homeTab = _ShellTab(
      id: 'home',
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      page: HomePage(
        key: const PageStorageKey('tab_home'),
        onNavigateToIdeas: () => _switchToTabId('ideas', auth),
      ),
    );

    final dashboardTab = _ShellTab(
      id: 'dashboard',
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      page: const PlaceholderPage(
        key: PageStorageKey('tab_dashboard'),
        title: 'Dashboard Admin',
        subtitle: 'Halaman dashboard admin akan diisi oleh modul teman tim.',
        routeLabel: AppRoutes.dashboard,
        icon: Icons.dashboard_rounded,
        showAppBar: false,
      ),
    );

    final ideasTab = _ShellTab(
      id: 'ideas',
      label: 'Ide',
      icon: Icons.lightbulb_outline_rounded,
      activeIcon: Icons.lightbulb_rounded,
      page: const IdeaListPage(
        key: PageStorageKey('tab_ideas'),
      ),
    );

    final profileTab = _ShellTab(
      id: 'profile',
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      page: PlaceholderPage(
        key: const PageStorageKey('tab_profile'),
        title: 'Profil Pengguna',
        subtitle: auth.isGuest
            ? 'Anda sedang berada di mode Tamu. Silakan masuk untuk mengakses profil Anda.'
            : 'Halo ${auth.user?.name ?? ''}! Halaman profil lengkap akan diisi oleh modul teman tim.',
        routeLabel: AppRoutes.profile,
        icon: Icons.person_rounded,
        showAppBar: false,
        actionLabel: auth.isGuest ? 'Masuk ke Akun' : null,
        onAction: auth.isGuest
            ? () => Navigator.of(context).pushNamed(AppRoutes.login)
            : null,
      ),
    );

    if (auth.isAdmin) {
      return [homeTab, dashboardTab, ideasTab, profileTab];
    }
    return [homeTab, ideasTab, profileTab];
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tabs = _buildTabs(auth);
    final safeIndex = _currentIndex.clamp(0, tabs.length - 1);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const DevAccountSwitcher(),
            Expanded(
              child: IndexedStack(
                index: safeIndex,
                children: tabs.map((t) => t.page).toList(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _KolaborasaBottomBar(
        tabs: tabs,
        currentIndex: safeIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

class _KolaborasaBottomBar extends StatelessWidget {
  const _KolaborasaBottomBar({
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
  });

  final List<_ShellTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppTheme.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(tabs.length, (index) {
              final tab = tabs[index];
              final active = index == currentIndex;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: active ? 28 : 0,
                        height: 3,
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: active ? AppTheme.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Icon(
                        active ? tab.activeIcon : tab.icon,
                        size: 22,
                        color: active ? AppTheme.primary : AppTheme.textSecondary,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tab.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                          color:
                              active ? AppTheme.primary : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
