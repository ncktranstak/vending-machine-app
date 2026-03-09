import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../screens/dashboard_screen.dart';
import '../screens/stock_in_screen.dart';
import '../screens/stock_out_screen.dart';
import '../screens/vending_daily_check_screen.dart';
import '../screens/inventory_screen.dart';

class AppLayout extends StatelessWidget {
  const AppLayout({super.key});

  static const _routes = [
    _Route(Icons.grid_view_rounded,       'Overview',     'Dashboard'),
    _Route(Icons.inventory_2_outlined,    'Inventory',    'Inventory'),
    _Route(Icons.arrow_downward_rounded,  'Stock In',     'Stock In'),
    _Route(Icons.arrow_upward_rounded,    'Stock Out',    'Stock Out'),
    _Route(Icons.checklist_rounded,       'Daily Check',  'Daily Check'),
  ];

  static const _screens = [
    DashboardScreen(),
    InventoryScreen(),
    StockInScreen(),
    StockOutScreen(),
    VendingDailyCheckScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final w = MediaQuery.of(context).size.width;
    final isWide = w >= 860;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          if (isWide) _Sidebar(routes: _routes, state: state),
          Expanded(
            child: Column(
              children: [
                _TopBar(
                  title: _routes[state.selectedIndex].pageTitle,
                  isWide: isWide,
                  state: state,
                ),
                const Divider(height: 1, thickness: 1, color: AppColors.border),
                Expanded(child: _screens[state.selectedIndex]),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide ? null : _BottomNav(routes: _routes, state: state),
    );
  }
}

// -- Sidebar --------------------------------------------------------------------

class _Sidebar extends StatelessWidget {
  final List<_Route> routes;
  final AppState state;
  const _Sidebar({required this.routes, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo bar
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.storefront_outlined,
                      color: Colors.white, size: 15),
                ),
                const SizedBox(width: 10),
                const Text('VendPro',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text('MENU',
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDisabled,
                          letterSpacing: 0.8)),
                ),
                ...List.generate(routes.length, (i) {
                  final active = state.selectedIndex == i;
                  return _NavItem(
                    route: routes[i],
                    active: active,
                    onTap: () => state.setIndex(i),
                  );
                }),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TODAY',
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDisabled,
                        letterSpacing: 0.8)),
                const SizedBox(height: 8),
                _SidebarMetric(
                    label: 'Revenue',
                    value: '\$${state.todayTotalSales.toStringAsFixed(2)}',
                    color: AppColors.success),
                const SizedBox(height: 6),
                _SidebarMetric(
                    label: 'Transactions',
                    value: state.todayTotalTransactions.toString(),
                    color: AppColors.primary),
              ],
            ),
          ),
          const Spacer(),
          if (state.outOfStockCount > 0 || state.lowStockCount > 0)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.warning.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: AppColors.warning, size: 14),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${state.outOfStockCount} empty · ${state.lowStockCount} low',
                        style: const TextStyle(
                            color: AppColors.warning,
                            fontSize: 11,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.elevated,
                  child: const Text('A',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary)),
                ),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Admin',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary)),
                    Text('admin@vendpro.io',
                        style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textMuted)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _Route route;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({
    required this.route,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.elevated : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(
              route.icon,
              size: 15,
              color: active ? AppColors.textPrimary : AppColors.textMuted,
            ),
            const SizedBox(width: 9),
            Text(
              route.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                color: active ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SidebarMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textMuted)),
        Text(value,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color)),
      ],
    );
  }
}

// -- Top Bar --------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  final String title;
  final bool isWide;
  final AppState state;
  const _TopBar({
    required this.title,
    required this.isWide,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (!isWide) ...[
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Icon(Icons.storefront_outlined,
                  color: Colors.white, size: 13),
            ),
            const SizedBox(width: 10),
          ],
          Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const Spacer(),
          // Live indicator
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                    color: AppColors.success, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              const Text('Live',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w400)),
            ],
          ),
          const SizedBox(width: 16),
          const Icon(Icons.notifications_none_rounded,
              size: 18, color: AppColors.textMuted),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.elevated,
            child: const Text('A',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}

// -- Bottom Nav -----------------------------------------------------------------

class _BottomNav extends StatelessWidget {
  final List<_Route> routes;
  final AppState state;
  const _BottomNav({required this.routes, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: BottomNavigationBar(
        currentIndex: state.selectedIndex,
        onTap: state.setIndex,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        items: routes
            .map((r) => BottomNavigationBarItem(
                icon: Icon(r.icon, size: 20), label: r.label))
            .toList(),
      ),
    );
  }
}

// -- Route model ---------------------------------------------------------------

class _Route {
  final IconData icon;
  final String label;
  final String pageTitle;
  const _Route(this.icon, this.label, this.pageTitle);
}
