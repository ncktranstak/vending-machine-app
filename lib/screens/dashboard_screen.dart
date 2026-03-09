import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../core/models.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI Cards
          LayoutBuilder(
            builder: (ctx, constraints) {
              final cols = constraints.maxWidth > 700 ? 4 : 2;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: constraints.maxWidth > 700 ? 1.5 : 1.3,
                children: [
                  StatCard(
                    title: 'Today\'s Sales',
                    value: '\$${state.todayTotalSales.toStringAsFixed(2)}',
                    trend: '+12.4%',
                    icon: Icons.attach_money_rounded,
                    iconColor: AppColors.success,
                    gradientColors: [
                      AppColors.success,
                      const Color(0xFF16A34A),
                    ],
                  ),
                  StatCard(
                    title: 'Transactions',
                    value: state.todayTotalTransactions.toString(),
                    trend: '+8',
                    icon: Icons.receipt_long_rounded,
                    iconColor: AppColors.primary,
                    gradientColors: [AppColors.primary, AppColors.gradient2],
                  ),
                  StatCard(
                    title: 'Low Stock',
                    value: state.lowStockCount.toString(),
                    subtitle: 'Items need restock',
                    trend: state.lowStockCount > 0 ? '⚠ Alert' : '✓ Good',
                    trendColor: state.lowStockCount > 0
                        ? AppColors.warning
                        : AppColors.success,
                    icon: Icons.inventory_2_rounded,
                    iconColor: AppColors.warning,
                    gradientColors: [
                      AppColors.warning,
                      const Color(0xFFD97706),
                    ],
                  ),
                  StatCard(
                    title: 'Out of Stock',
                    value: state.outOfStockCount.toString(),
                    subtitle: 'Needs immediate action',
                    trend: state.outOfStockCount > 0 ? '🚨 Critical' : '✓ OK',
                    trendColor: state.outOfStockCount > 0
                        ? AppColors.error
                        : AppColors.success,
                    icon: Icons.remove_shopping_cart_rounded,
                    iconColor: AppColors.error,
                    gradientColors: [AppColors.error, const Color(0xFFDC2626)],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          // Charts row
          LayoutBuilder(
            builder: (ctx, constraints) {
              if (constraints.maxWidth > 800) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _SalesChart(sales: state.hourlySales),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: _WeeklyBarChart(data: state.weeklySales),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  _SalesChart(sales: state.hourlySales),
                  const SizedBox(height: 16),
                  _WeeklyBarChart(data: state.weeklySales),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          // Machines + Realtime feed
          LayoutBuilder(
            builder: (ctx, constraints) {
              if (constraints.maxWidth > 800) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _MachinesList(machines: state.machines),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: _RealtimeFeed(sales: state.realtimeSales),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  _MachinesList(machines: state.machines),
                  const SizedBox(height: 16),
                  _RealtimeFeed(sales: state.realtimeSales),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          // Category breakdown
          _CategoryBreakdown(products: state.products),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Hourly Sales Line Chart ────────────────────────────────────────────────────

class _SalesChart extends StatelessWidget {
  final List<double> sales;
  const _SalesChart({required this.sales});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Hourly Sales',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Today',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 30,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: AppColors.cardBorder, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 30,
                      reservedSize: 36,
                      getTitlesWidget: (v, _) => Text(
                        '\$${v.toInt()}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 4,
                      reservedSize: 20,
                      getTitlesWidget: (v, _) {
                        final h = v.toInt();
                        return Text(
                          '${h}h',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 9,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      sales.length,
                      (i) => FlSpot(i.toDouble(), sales[i]),
                    ),
                    isCurved: true,
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.accent],
                    ),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.3),
                          AppColors.primary.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Weekly Bar Chart ───────────────────────────────────────────────────────────

class _WeeklyBarChart extends StatelessWidget {
  final List<double> data;
  const _WeeklyBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Revenue',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 600,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.surfaceElevated,
                    getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                      '\$${rod.toY.toStringAsFixed(0)}',
                      const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) => Text(
                        days[v.toInt() % 7],
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(
                  data.length,
                  (i) => BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: data[i],
                        width: 28,
                        borderRadius: BorderRadius.circular(6),
                        gradient: LinearGradient(
                          colors: i == data.length - 1
                              ? [AppColors.accent, AppColors.primary]
                              : [
                                  AppColors.primary.withOpacity(0.5),
                                  AppColors.primary,
                                ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Machines List ──────────────────────────────────────────────────────────────

class _MachinesList extends StatelessWidget {
  final List<VendingMachine> machines;
  const _MachinesList({required this.machines});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Vending Machines',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${machines.where((m) => m.isOnline).length}/${machines.length} Online',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...machines.map((m) => _MachineRow(machine: m)),
        ],
      ),
    );
  }
}

class _MachineRow extends StatelessWidget {
  final VendingMachine machine;
  const _MachineRow({required this.machine});

  @override
  Widget build(BuildContext context) {
    final pct = machine.todaySales / 300.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.local_atm_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          machine.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 8),
                        OnlinePulse(isOnline: machine.isOnline),
                      ],
                    ),
                    Text(
                      machine.location,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${machine.todaySales.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${machine.totalTransactions} txns',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: AppColors.cardBorder,
              valueColor: AlwaysStoppedAnimation<Color>(
                machine.isOnline ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Realtime Feed ──────────────────────────────────────────────────────────────

class _RealtimeFeed extends StatelessWidget {
  final List<SaleRecord> sales;
  const _RealtimeFeed({required this.sales});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Live Sales Feed',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.success.withOpacity(0.6),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...sales.take(8).map((s) => _SaleTile(sale: s)),
        ],
      ),
    );
  }
}

class _SaleTile extends StatelessWidget {
  final SaleRecord sale;
  const _SaleTile({required this.sale});

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm').format(sale.time);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.shopping_bag_rounded,
              color: AppColors.success,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sale.productName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${sale.machineId} · $timeStr',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '+\$${sale.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Category Breakdown ─────────────────────────────────────────────────────────

class _CategoryBreakdown extends StatelessWidget {
  final List<Product> products;
  const _CategoryBreakdown({required this.products});

  @override
  Widget build(BuildContext context) {
    final categories = <String, _CatData>{};
    for (final p in products) {
      categories.putIfAbsent(p.category, () => _CatData());
      categories[p.category]!.count++;
      categories[p.category]!.totalStock += p.stock;
    }

    final colors = [
      AppColors.primary,
      AppColors.accent,
      AppColors.accentOrange,
    ];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Category Breakdown',
            subtitle: 'Stock distribution by category',
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (_, constraints) {
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: categories.entries.toList().asMap().entries.map((e) {
                  final idx = e.key;
                  final entry = e.value;
                  final color = colors[idx % colors.length];
                  return Container(
                    width:
                        (constraints.maxWidth - 32) /
                        categories.length.clamp(1, 3),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              entry.key,
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${entry.value.count} SKUs',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${entry.value.totalStock} units',
                          style: TextStyle(
                            color: color,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CatData {
  int count = 0;
  int totalStock = 0;
}
