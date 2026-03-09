import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../core/models.dart';
import '../widgets/common.dart';

class VendingDailyCheckScreen extends StatefulWidget {
  const VendingDailyCheckScreen({super.key});

  @override
  State<VendingDailyCheckScreen> createState() =>
      _VendingDailyCheckScreenState();
}

class _VendingDailyCheckScreenState extends State<VendingDailyCheckScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  VendingMachine? _selectedMachine;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    _selectedMachine ??= state.machines.first;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Daily Check',
            subtitle: 'Vending machine stock check & sales from machines',
          ),
          const SizedBox(height: 24),
          // Machine selector tabs
          _MachineSelector(
            machines: state.machines,
            selected: _selectedMachine!,
            onSelect: (m) => setState(() => _selectedMachine = m),
          ),
          const SizedBox(height: 20),
          // Machine detail card
          _MachineDetailCard(machine: _selectedMachine!, state: state),
          const SizedBox(height: 20),
          // Tabs: Stock Status | Vending Sales
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.cardBorder, width: 1),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textMuted,
                    indicatorColor: AppColors.primary,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    tabs: const [
                      Tab(text: 'Slot Stock Status'),
                      Tab(text: 'Machine Sales Today'),
                    ],
                  ),
                ),
                SizedBox(
                  height: 380,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _SlotStockTab(
                        machine: _selectedMachine!,
                        products: state.products,
                      ),
                      _MachineSalesTab(
                        machine: _selectedMachine!,
                        transactions: state.transactions,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Restock form
          _RestockPanel(machine: _selectedMachine!, state: state),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Machine Selector ───────────────────────────────────────────────────────────

class _MachineSelector extends StatelessWidget {
  final List<VendingMachine> machines;
  final VendingMachine selected;
  final void Function(VendingMachine) onSelect;

  const _MachineSelector({
    required this.machines,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: machines
            .map(
              (m) => _MachinePill(
                machine: m,
                isSelected: m.id == selected.id,
                onTap: () => onSelect(m),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _MachinePill extends StatelessWidget {
  final VendingMachine machine;
  final bool isSelected;
  final VoidCallback onTap;

  const _MachinePill({
    required this.machine,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [AppColors.primary, AppColors.gradient2],
                )
              : null,
          color: isSelected ? null : AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.cardBorder,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            OnlinePulse(isOnline: machine.isOnline),
            const SizedBox(width: 8),
            Text(
              machine.name,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Machine Detail Card ────────────────────────────────────────────────────────

class _MachineDetailCard extends StatelessWidget {
  final VendingMachine machine;
  final AppState state;

  const _MachineDetailCard({required this.machine, required this.state});

  @override
  Widget build(BuildContext context) {
    final pct = (machine.todaySales / 300.0).clamp(0.0, 1.0);
    return GlassCard(
      borderColor: machine.isOnline
          ? AppColors.success.withOpacity(0.3)
          : AppColors.error.withOpacity(0.3),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final isWide = constraints.maxWidth > 600;
          final content = [
            // Left: machine info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.gradient2],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.local_atm_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              machine.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              machine.location,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: machine.isOnline ? 'Online' : 'Offline',
                        color: machine.isOnline
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _MetricBox(
                        label: 'Today Sales',
                        value: '\$${machine.todaySales.toStringAsFixed(2)}',
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 12),
                      _MetricBox(
                        label: 'Transactions',
                        value: machine.totalTransactions.toString(),
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      _MetricBox(
                        label: 'SKUs Loaded',
                        value: machine.slotStock.length.toString(),
                        color: AppColors.accent,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isWide) const SizedBox(width: 20),
            // Right: donut progress
            Column(
              children: [
                CircularPercentIndicator(
                  radius: 56,
                  lineWidth: 10,
                  percent: pct,
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(pct * 100).toInt()}%',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Text(
                        'target',
                        style: TextStyle(
                          fontSize: 9,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  progressColor: AppColors.primary,
                  backgroundColor: AppColors.cardBorder,
                  circularStrokeCap: CircularStrokeCap.round,
                  animation: true,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Daily Target',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ];
          return isWide ? Row(children: content) : Column(children: content);
        },
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 9),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Slot Stock Tab ─────────────────────────────────────────────────────────────

class _SlotStockTab extends StatelessWidget {
  final VendingMachine machine;
  final List<Product> products;

  const _SlotStockTab({required this.machine, required this.products});

  @override
  Widget build(BuildContext context) {
    final slots = machine.slotStock.entries.toList();
    if (slots.isEmpty) {
      return const Center(
        child: Text(
          'No slots configured',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: slots.length,
      itemBuilder: (_, i) {
        final productId = slots[i].key;
        final qty = slots[i].value;
        final product = products.firstWhere(
          (p) => p.id == productId,
          orElse: () => Product(
            id: productId,
            name: productId,
            category: '?',
            price: 0,
            stock: 0,
            imageEmoji: '📦',
          ),
        );
        final pct = (qty / 15.0).clamp(0.0, 1.0);
        final statusColor = qty == 0
            ? AppColors.error
            : qty <= 3
            ? AppColors.warning
            : AppColors.success;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    product.imageEmoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Slot ${i + 1} · \$${product.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: qty == 0
                        ? 'Empty'
                        : qty <= 3
                        ? 'Low'
                        : 'OK',
                    color: statusColor,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$qty',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 6,
                  backgroundColor: AppColors.cardBorder,
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Machine Sales Tab ──────────────────────────────────────────────────────────

class _MachineSalesTab extends StatelessWidget {
  final VendingMachine machine;
  final List<StockTransaction> transactions;

  const _MachineSalesTab({required this.machine, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final machineTxns = transactions
        .where(
          (t) =>
              t.type == 'vending_out' &&
              t.machineId == machine.id &&
              t.timestamp.year == today.year &&
              t.timestamp.month == today.month &&
              t.timestamp.day == today.day,
        )
        .toList();

    if (machineTxns.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 48,
              color: AppColors.textMuted.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'No vending sales today',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: machineTxns.length,
      itemBuilder: (_, i) {
        final t = machineTxns[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.sell_rounded,
                  color: AppColors.accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.productName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      DateFormat('HH:mm:ss').format(t.timestamp),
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
                    '\$${t.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '×${t.quantity}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Restock Panel ──────────────────────────────────────────────────────────────

class _RestockPanel extends StatefulWidget {
  final VendingMachine machine;
  final AppState state;

  const _RestockPanel({required this.machine, required this.state});

  @override
  State<_RestockPanel> createState() => _RestockPanelState();
}

class _RestockPanelState extends State<_RestockPanel> {
  final _qtyController = TextEditingController(text: '10');
  Product? _selectedProduct;
  bool _submitted = false;

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  void _restock() {
    if (_selectedProduct == null) return;
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    if (qty <= 0) return;
    widget.state.addVendingOut(_selectedProduct!.id, qty, widget.machine.id);
    setState(() {
      _submitted = true;
      _selectedProduct = null;
      _qtyController.text = '10';
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _submitted = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: AppColors.accent.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.accent, AppColors.primary],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_atm_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Simulate Vending Sale',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Record a sale from ${widget.machine.name}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<Product>(
                  value: _selectedProduct,
                  decoration: InputDecoration(
                    labelText: 'Product sold',
                    filled: true,
                    fillColor: AppColors.surfaceElevated,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.accent,
                        width: 2,
                      ),
                    ),
                  ),
                  dropdownColor: AppColors.surfaceElevated,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                  onChanged: (p) => setState(() => _selectedProduct = p),
                  items: widget.state.products
                      .where((p) => !p.isOutOfStock)
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text('${p.imageEmoji} ${p.name}'),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 1,
                child: TextFormField(
                  controller: _qtyController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Qty',
                    filled: true,
                    fillColor: AppColors.surfaceElevated,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.accent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_submitted)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.accent,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Sale recorded & stock updated!',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          else
            GradientButton(
              label: 'Record Sale',
              icon: Icons.sell_rounded,
              gradient: [AppColors.accent, AppColors.primary],
              onPressed: _restock,
            ),
        ],
      ),
    );
  }
}
