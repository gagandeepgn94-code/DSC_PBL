// lib/screens/main_navigation_scaffold.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'unit1_logic_screen.dart';
import 'unit2_combinatorics_screen.dart';
import 'unit3_relations_screen.dart';
import 'unit4_recurrence_screen.dart';
import 'unit5_graph_screen.dart';
import 'unit6_optimization_screen.dart';

class MainNavigationScaffold extends StatelessWidget {
  const MainNavigationScaffold({super.key});

  static const List<NavEntry> _allEntries = [
    NavEntry(
      screen: DashboardScreen(),
      destination: NavDestinationItem(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, label: "Dashboard", title: "Library Overview"),
      librarianOnly: false,
    ),
    NavEntry(
      screen: Unit1LogicScreen(),
      destination: NavDestinationItem(icon: Icons.alt_route_outlined, selectedIcon: Icons.alt_route, label: "Unit 1: Logic", title: "Propositional Logic & Inference"),
      librarianOnly: false,
    ),
    NavEntry(
      screen: Unit2CombinatoricsScreen(),
      destination: NavDestinationItem(icon: Icons.calculate_outlined, selectedIcon: Icons.calculate, label: "Unit 2: Counting", title: "Counting, Combinatorics & Induction"),
      librarianOnly: true,
    ),
    NavEntry(
      screen: Unit3RelationsScreen(),
      destination: NavDestinationItem(icon: Icons.account_tree_outlined, selectedIcon: Icons.account_tree, label: "Unit 3: Relations", title: "Relations, Functions & Hasse Poset"),
      librarianOnly: true,
    ),
    NavEntry(
      screen: Unit4RecurrenceScreen(),
      destination: NavDestinationItem(icon: Icons.trending_up, selectedIcon: Icons.trending_up, label: "Unit 4: Recurrences", title: "Recurrence Forecasting"),
      librarianOnly: true,
    ),
    NavEntry(
      screen: Unit5GraphScreen(),
      destination: NavDestinationItem(icon: Icons.hub_outlined, selectedIcon: Icons.hub, label: "Unit 5: Graphs", title: "Graph Theory & Huffman Coding"),
      librarianOnly: true,
    ),
    NavEntry(
      screen: Unit6OptimizationScreen(),
      destination: NavDestinationItem(icon: Icons.auto_awesome_outlined, selectedIcon: Icons.auto_awesome, label: "Unit 6: AI Math", title: "Math for AI & Optimization"),
      librarianOnly: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<LibraryProvider>(context);

    if (!prov.isAuthenticated) {
      return const LoginScreen();
    }

    final visibleEntries = prov.isLibrarian
        ? _allEntries
        : _allEntries.where((e) => !e.librarianOnly).toList();

    final safeIndex = prov.currentScreenIndex < visibleEntries.length ? prov.currentScreenIndex : 0;
    final activeEntry = visibleEntries[safeIndex];
    final user = prov.currentUser!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= 900;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.primary),
                  ),
                  child: const Text(
                    "UE25CS2301 PBL",
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    activeEntry.destination.title,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: (prov.isLibrarian ? AppTheme.primary : AppTheme.secondary).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: (prov.isLibrarian ? AppTheme.primary : AppTheme.secondary).withOpacity(0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: prov.isLibrarian ? AppTheme.primary : AppTheme.secondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${user.fullName} · ${user.role.toUpperCase()}",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        color: prov.isLibrarian ? AppTheme.primary : AppTheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings_ethernet, color: Color(0xFF94A3B8)),
                tooltip: "Configure API BaseURL",
                onPressed: () => _showBaseUrlDialog(context, prov),
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: AppTheme.error),
                tooltip: "Sign Out",
                onPressed: () => prov.logout(),
              ),
              const SizedBox(width: 8),
            ],
          ),
          drawer: isWideScreen ? null : _buildDrawer(context, prov, visibleEntries, safeIndex),
          body: Row(
            children: [
              if (isWideScreen)
                NavigationRail(
                  selectedIndex: safeIndex,
                  onDestinationSelected: (idx) => prov.setScreenIndex(idx),
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppTheme.primary.withOpacity(0.15),
                          child: const Icon(Icons.menu_book, color: AppTheme.primary),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "PBL-LMS",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  destinations: visibleEntries.map((e) {
                    final d = e.destination;
                    return NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    );
                  }).toList(),
                ),
              Expanded(
                child: activeEntry.screen,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDrawer(BuildContext context, LibraryProvider prov, List<NavEntry> visibleEntries, int currentIndex) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.menu_book, color: AppTheme.primary, size: 36),
                const SizedBox(height: 10),
                const Text(
                  "Intelligent Library System",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  "Signed in as ${prov.currentUser?.fullName ?? ''}",
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                ),
              ],
            ),
          ),
          ...List.generate(visibleEntries.length, (idx) {
            final d = visibleEntries[idx].destination;
            final isSelected = idx == currentIndex;
            return ListTile(
              leading: Icon(
                isSelected ? d.selectedIcon : d.icon,
                color: isSelected ? AppTheme.primary : const Color(0xFF94A3B8),
              ),
              title: Text(
                d.label,
                style: TextStyle(
                  color: isSelected ? AppTheme.primary : Colors.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              onTap: () {
                prov.setScreenIndex(idx);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }

  void _showBaseUrlDialog(BuildContext context, LibraryProvider prov) {
    final ctrl = TextEditingController(text: prov.apiService.baseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("Configure Backend BaseURL", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Default: http://127.0.0.1:8000\nFor Android Emulator, use: http://10.0.2.2:8000\nFor AWS EC2, enter EC2 Public IP.",
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(labelText: "FastAPI URL"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              prov.apiService.updateBaseUrl(ctrl.text.trim());
              prov.loadOverview();
              Navigator.pop(ctx);
            },
            child: const Text("Save & Refresh"),
          ),
        ],
      ),
    );
  }
}

class NavEntry {
  final Widget screen;
  final NavDestinationItem destination;
  final bool librarianOnly;

  const NavEntry({
    required this.screen,
    required this.destination,
    required this.librarianOnly,
  });
}

class NavDestinationItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String title;

  const NavDestinationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.title,
  });
}
