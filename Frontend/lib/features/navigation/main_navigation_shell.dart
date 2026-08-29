import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/vistar_tokens.dart';
import '../../core/widgets/vistar_components.dart';
import '../dashboard/dashboard_screen.dart';
import '../warehouse/add_edit_warehouse_screen.dart';
import '../warehouse/warehouse_list_screen.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    final List<Widget> screens = [
      DashboardScreen(onNavigateToTab: _onItemTapped),
      const WarehouseListScreen(),
      const AddEditWarehouseScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;

        if (isDesktop) {
          return Scaffold(
            backgroundColor: VistarTokens.getBg(context),
            body: Row(
              children: [
                // 1) Premium Vistar Sidebar (260px)
                _buildSidebar(user, auth),

                // Vertical hairline divider
                Container(
                  width: 1,
                  color: VistarTokens.getLine(context),
                ),

                // Main content canvas
                Expanded(
                  child: VistarBackground(
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: screens,
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          // Mobile / Tablet layout
          return Scaffold(
            backgroundColor: VistarTokens.getBg(context),
            appBar: AppBar(
              backgroundColor: VistarTokens.getSurface(context),
              elevation: 0,
              title: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: VistarTokens.getSurface2(context),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: VistarTokens.getLine(context)),
                    ),
                    child: Image.asset(VistarTokens.logoMark, fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'ViStar Bank',
                    style: VistarTokens.display(fontSize: 16, fontWeight: FontWeight.w800, color: VistarTokens.getText(context)),
                  ),
                ],
              ),
              actions: const [
                Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child: VistarThemeSwitcher(isCompact: true),
                ),
              ],
            ),
            body: VistarBackground(
              child: IndexedStack(
                index: _selectedIndex,
                children: screens,
              ),
            ),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: VistarTokens.getSurface(context),
                border: Border(
                  top: BorderSide(color: VistarTokens.getLine(context), width: 1),
                ),
              ),
              child: SafeArea(
                child: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _onItemTapped,
                  backgroundColor: Colors.transparent,
                  indicatorColor: VistarTokens.pink.withValues(alpha: 0.18),
                  surfaceTintColor: Colors.transparent,
                  height: 64,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined, color: VistarTokens.txt3),
                      selectedIcon: Icon(Icons.dashboard_rounded, color: VistarTokens.pink),
                      label: 'Dashboard',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.warehouse_outlined, color: VistarTokens.txt3),
                      selectedIcon: Icon(Icons.warehouse_rounded, color: VistarTokens.pink),
                      label: 'Warehouses',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.add_circle_outline_rounded, color: VistarTokens.txt3),
                      selectedIcon: Icon(Icons.add_circle_rounded, color: VistarTokens.pink),
                      label: 'Register',
                    ),
                  ],
                ),
              ),
            ),
          );
        }
      },
    );
  }

  Widget _buildSidebar(AppUser? user, AuthProvider auth) {
    return Container(
      width: 260,
      color: VistarTokens.getBg2(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: VistarTokens.getSurface(context),
                    borderRadius: BorderRadius.circular(VistarTokens.rSm),
                    border: Border.all(color: VistarTokens.getLine(context), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: VistarTokens.pink.withValues(alpha: 0.2),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    VistarTokens.logoMark,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.warehouse_rounded,
                      color: VistarTokens.pink,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ViStar',
                        style: VistarTokens.display(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: VistarTokens.getText(context),
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Warehouse Bank',
                        style: VistarTokens.body(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: VistarTokens.getText3(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Divider(color: VistarTokens.getLine(context), height: 1),
          const SizedBox(height: 16),

          // Navigation Group Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Text(
              'OPERATIONS',
              style: VistarTokens.body(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: VistarTokens.getText3(context),
                letterSpacing: 0.8,
              ),
            ),
          ),

          // Nav Items
          _buildNavItem(
            index: 0,
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard_rounded,
            title: 'Overview',
          ),
          _buildNavItem(
            index: 1,
            icon: Icons.warehouse_outlined,
            selectedIcon: Icons.warehouse_rounded,
            title: 'Warehouse Directory',
          ),
          _buildNavItem(
            index: 2,
            icon: Icons.add_business_outlined,
            selectedIcon: Icons.add_business_rounded,
            title: 'Register Warehouse',
          ),

          const Spacer(),

          // Theme Switcher Widget (Dark / Light / System)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'APPEARANCE',
                  style: VistarTokens.body(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: VistarTokens.getText3(context),
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 6),
                const Center(
                  child: VistarThemeSwitcher(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Role Switcher / Profile Footer
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: VistarTokens.getSurface(context),
                borderRadius: BorderRadius.circular(VistarTokens.rSm),
                border: Border.all(color: VistarTokens.getLine(context), width: 1),
                boxShadow: VistarTokens.getShadow(context),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: VistarTokens.ribbon,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          user?.initials ?? 'VS',
                          style: VistarTokens.display(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Operations Staff',
                              style: VistarTokens.body(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: VistarTokens.getText(context),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              user?.roleDisplayName ?? 'Operations Manager',
                              style: VistarTokens.body(
                                fontSize: 10.5,
                                color: VistarTokens.pink,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Account & Roles',
                        icon: Icon(Icons.more_vert_rounded, size: 18, color: VistarTokens.getText3(context)),
                        color: VistarTokens.getSurface2(context),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(VistarTokens.rSm),
                          side: BorderSide(color: VistarTokens.getLine(context)),
                        ),
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            enabled: false,
                            child: Text(
                              'SWITCH ROLE',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: VistarTokens.txt3),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'role_ops',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: user?.role == UserRole.operationsManager ? VistarTokens.pink : Colors.transparent,
                                ),
                                const SizedBox(width: 8),
                                const Text('Operations Manager'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'role_admin',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: user?.role == UserRole.superAdmin ? VistarTokens.pink : Colors.transparent,
                                ),
                                const SizedBox(width: 8),
                                const Text('Super Admin'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'role_auditor',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: user?.role == UserRole.warehouseAuditor ? VistarTokens.pink : Colors.transparent,
                                ),
                                const SizedBox(width: 8),
                                const Text('Warehouse Auditor'),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(),
                          const PopupMenuItem(
                            value: 'logout',
                            child: Row(
                              children: [
                                Icon(Icons.logout_rounded, size: 16, color: VistarTokens.bad),
                                SizedBox(width: 8),
                                Text('Sign Out', style: TextStyle(color: VistarTokens.bad, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                        onSelected: (val) {
                          if (val == 'role_ops') {
                            auth.switchRole(UserRole.operationsManager);
                          } else if (val == 'role_admin') {
                            auth.switchRole(UserRole.superAdmin);
                          } else if (val == 'role_auditor') {
                            auth.switchRole(UserRole.warehouseAuditor);
                          } else if (val == 'logout') {
                            auth.logout();
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData selectedIcon,
    required String title,
  }) {
    final bool isSelected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onItemTapped(index),
          borderRadius: BorderRadius.circular(VistarTokens.rSm),
          hoverColor: VistarTokens.getSurface3(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: isSelected ? VistarTokens.getSurface2(context) : Colors.transparent,
              borderRadius: BorderRadius.circular(VistarTokens.rSm),
              border: isSelected
                  ? Border.all(color: VistarTokens.getLine2(context), width: 1)
                  : null,
            ),
            child: Row(
              children: [
                // Signature 3px ribbon left bar when selected
                if (isSelected)
                  Container(
                    width: 3.5,
                    height: 18,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      gradient: VistarTokens.ribbon,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  )
                else
                  const SizedBox(width: 13.5),

                Icon(
                  isSelected ? selectedIcon : icon,
                  size: 20,
                  color: isSelected ? VistarTokens.pink : VistarTokens.getText3(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: VistarTokens.body(
                      fontSize: 13.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? VistarTokens.getText(context) : VistarTokens.getText2(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
