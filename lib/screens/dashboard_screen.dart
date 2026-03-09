import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../core/app_state.dart';
import '../core/models.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final totalProducts = state.products.length;
    final totalStock = state.products.fold(0, (s, p) => s + p.stock);
    final onlineMachines = state.machines.where((m) => m.isOnline).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI row
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 700 ? 4 : 2;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.4,
                children: [
                  StatCard(
                    label: 'Revenue Today',
                    value: '\$${state.todayTotalSales.toStringAsFixed(2)}',
                    icon: Icons.attach_money_rounded,
                    delta: '+8.2%',
                    deltaPositive: true,
                    accentColor: AppColors.success,
                  ),
                  StatCard(
                    label: 'Transactions',
                    value: state.todayTotalTransactions.toString(),
                    icon: Icons.receipt_long_outlined,
                    delta: '+14',
                    deltaPositive: true,
                    accentColor: AppColors.primary,
                  ),
                  StatCard(
                    label: 'Total Stock',
                    value: totalStock.toString(),
                    icon: Icons.inventory_2_outlined,
                    delta: state.lowStockCount > 0
                        ? '${state.lowStockCount} low'
                        : 'Healthy',
                    deltaPositive: state.lowStockCount == 0,
                    accentColor: state.lowStockCount > 0
                        ? AppColors.warning
                        : AppColors.success,
                  ),
                  StatCard(
                    label: 'Machines Online',
                    value: '$onlineMachines / ${state.machines.length}',
                    icon: Icons.sensors_rounded,
                    delta: '$onlineMachines online',
                    deltaPositive: true,
                    accentColor: AppColors.info,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // Charts row
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _HourlyChart(hourly: state.hourlySales),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: _WeeklyChart(weekly: state.weeklySales),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _HourlyChart(hourly: state.hourlySales),
                        const SizedBox(height: 10),
                        _WeeklyChart(weekly: state.weeklySales),
                      ],
                    );
            },
          ),
          const SizedBox(height: 20),

          // Machines + Live feed row
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: _MachineList(machines: state.machines),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: _LiveFeed(sales: state.realtimeSales)),
                      ],
                    )
                  : Column(
                      children: [
                        _MachineList(machines: state.machines),
                        const SizedBox(height: 10),
                        _LiveFeed(sales: state.realtimeSales),
                      ],
                    );
            },
          ),
        ],
      ),
    );
  }
}

// -- Hourly chart ---------------------------------------------------------------

class _HourlyChart extends StatelessWidget {
  final List<double> hourly;
  const _HourlyChart({required this.hourly});

  @override
  Widget build(BuildContext context) {
    final spots = List.generate(
      hourly.length,
      (i) => FlSpot(i.toDouble(), hourly[i]),
    );

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Hourly Sales', subtitle: 'Today'),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.border,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (v, _) => Text(
                        '\$${v.toInt()}',
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.textDisabled,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 3,
                      getTitlesWidget: (v, _) {
                        final h = v.toInt();
                        if (h % 3 != 0) return const SizedBox.shrink();
                        return Text(
                          '${h}h',
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppColors.textDisabled,
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.08),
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

// -- Weekly chart ---------------------------------------------------------------

class _WeeklyChart extends StatelessWidget {
  final List<double> weekly;
  const _WeeklyChart({required this.weekly});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final maxVal = weekly.isEmpty
        ? 1.0
        : weekly.reduce((a, b) => a > b ? a : b);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Weekly Revenue', subtitle: '7 days'),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: BarChart(
              BarChartData(
                maxY: maxVal * 1.2,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.border,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) => Text(
                        _days[v.toInt() % _days.length],
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.textDisabled,
                        ),
                      ),
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                barGroups: List.generate(
                  weekly.length,
                  (i) => BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: weekly[i],
                        color: AppColors.primary.withOpacity(
                          i == weekly.length - 1 ? 1.0 : 0.4,
                        ),
                        width: 12,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(3),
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

// -- Machine list ---------------------------------------------------------------

class _MachineList extends StatelessWidget {
  final List<VendingMachine> machines;
  const _MachineList({required this.machines});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Vending Machines',
            subtitle: '${machines.where((m) => m.isOnline).length} online',
          ),
          const SizedBox(height: 12),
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
    final fillPct = machine.stockLevel / 100;
    final fillColor = machine.stockLevel > 50
        ? AppColors.success
        : machine.stockLevel > 20
        ? AppColors.warning
        : AppColors.error;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          OnlineDot(online: machine.isOnline),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      machine.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '\$${machine.todaySales.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: fillPct.clamp(0.0, 1.0),
                    minHeight: 4,
                    backgroundColor: AppColors.elevated,
                    valueColor: AlwaysStoppedAnimation<Color>(fillColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${machine.stockLevel}%',
            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

// -- Live feed ------------------------------------------------------------------

class _LiveFeed extends StatelessWidget {
  final List<SaleRecord> sales;
  const _LiveFeed({required this.sales});

  @override
  Widget build(BuildContext context) {
    final recent = sales.take(8).toList();
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Live Sales', subtitle: 'Real-time'),
          const SizedBox(height: 12),
          if (recent.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              label: 'No sales yet',
            )
          else
            ...recent.map((s) => _SaleRow(sale: s)),
        ],
      ),
    );
  }
}

class _SaleRow extends StatelessWidget {
  final SaleRecord sale;
  const _SaleRow({required this.sale});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('HH:mm');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            fmt.format(sale.time),
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textDisabled,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              sale.productName,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '\$${sale.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
