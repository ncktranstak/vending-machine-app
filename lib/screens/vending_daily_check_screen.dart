import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../core/app_state.dart';
import '../core/models.dart';
import '../widgets/common.dart';

class VendingDailyCheckScreen extends StatefulWidget {
  const VendingDailyCheckScreen({super.key});

  @override
  State<VendingDailyCheckScreen> createState() =>
      _VendingDailyCheckScreenState();
}

class _VendingDailyCheckScreenState extends State<VendingDailyCheckScreen> {
  String? _selectedMachineId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    _selectedMachineId ??=
        state.machines.isNotEmpty ? state.machines.first.id : null;

    final machine = _selectedMachineId != null
        ? state.machines.firstWhere((m) => m.id == _selectedMachineId,
            orElse: () => state.machines.first)
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Machine selector
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                    title: 'Select Machine', subtitle: 'Daily stock check'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: state.machines
                      .map((m) => _MachinePill(
                            machine: m,
                            selected: m.id == _selectedMachineId,
                            onTap: () =>
                                setState(() => _selectedMachineId = m.id),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),

          if (machine != null) ...[
            const SizedBox(height: 16),
            LayoutBuilder(builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              return isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            flex: 3,
                            child: _MachineDetail(
                                machine: machine, state: state)),
                        const SizedBox(width: 12),
                        Expanded(
                            flex: 2,
                            child: _SalesLog(
                                machineId: machine.id, state: state)),
                      ],
                    )
                  : Column(
                      children: [
                        _MachineDetail(machine: machine, state: state),
                        const SizedBox(height: 12),
                        _SalesLog(machineId: machine.id, state: state),
                      ],
                    );
            }),
          ],
        ],
      ),
    );
  }
}

// -- Machine pill ---------------------------------------------------------------

class _MachinePill extends StatelessWidget {
  final VendingMachine machine;
  final bool selected;
  final VoidCallback onTap;
  const _MachinePill(
      {required this.machine,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.elevated,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: machine.isOnline
                    ? (selected ? Colors.white70 : AppColors.success)
                    : AppColors.textDisabled,
              ),
            ),
            const SizedBox(width: 7),
            Text(machine.name,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: selected
                        ? Colors.white
                        : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// -- Machine detail -------------------------------------------------------------

class _MachineDetail extends StatelessWidget {
  final VendingMachine machine;
  final AppState state;
  const _MachineDetail({required this.machine, required this.state});

  @override
  Widget build(BuildContext context) {
    final slots = machine.slotStock.entries.toList();
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SectionHeader(
                    title: machine.name, subtitle: machine.location),
              ),
              StatusBadge(
                label: machine.isOnline ? 'Online' : 'Offline',
                color:
                    machine.isOnline ? AppColors.success : AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const AppDivider(),
          const SizedBox(height: 12),

          // Summary row
          Row(
            children: [
              _MetricBox(
                  label: "Today's Sales",
                  value: '\$${machine.todaySales.toStringAsFixed(2)}',
                  color: AppColors.success),
              const SizedBox(width: 10),
              _MetricBox(
                  label: 'Transactions',
                  value: machine.totalTransactions.toString(),
                  color: AppColors.primary),
              const SizedBox(width: 10),
              _MetricBox(
                  label: 'Stock Level',
                  value: '${machine.stockLevel}%',
                  color: machine.stockLevel > 50
                      ? AppColors.success
                      : machine.stockLevel > 20
                          ? AppColors.warning
                          : AppColors.error),
            ],
          ),
          const SizedBox(height: 16),

          // Slot stock
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Slot Inventory',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              Text('${slots.length} slots',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 10),
          if (slots.isEmpty)
            const EmptyState(
                icon: Icons.inventory_2_outlined, label: 'No slots configured')
          else
            ...slots.map((e) {
              final product = state.products.firstWhere(
                  (p) => p.id == e.key,
                  orElse: () => Product(
                      id: e.key,
                      name: e.key,
                      category: '-',
                      price: 0,
                      stock: e.value,
                      imageEmoji: '',
                      minStock: 5));
              return _SlotRow(product: product, slotQty: e.value);
            }),

          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: 'Simulate Sale',
              onPressed: slots.isNotEmpty
                  ? () {
                      final entry = machine.slotStock.entries
                          .firstWhere((e) => e.value > 0,
                              orElse: () => machine.slotStock.entries.first);
                      if (entry.value > 0) {
                        context
                            .read<AppState>()
                            .addVendingOut(entry.key, 1, machine.id);
                      }
                    }
                  : null,
              icon: Icons.shopping_cart_checkout_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  final Product product;
  final int slotQty;
  const _SlotRow({required this.product, required this.slotQty});

  @override
  Widget build(BuildContext context) {
    final stockColor = slotQty == 0
        ? AppColors.error
        : slotQty <= product.minStock
            ? AppColors.warning
            : AppColors.success;
    final maxQty = (product.minStock * 4).toDouble();
    final pct = (slotQty / maxQty).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(product.name,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
                overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            flex: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 5,
                backgroundColor: AppColors.elevated,
                valueColor: AlwaysStoppedAnimation<Color>(
                    stockColor.withOpacity(0.7)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 36,
            child: Text('$slotQty',
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: stockColor)),
          ),
        ],
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MetricBox(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.elevated,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textDisabled)),
          ],
        ),
      ),
    );
  }
}

// -- Sales log ------------------------------------------------------------------

class _SalesLog extends StatelessWidget {
  final String machineId;
  final AppState state;
  const _SalesLog({required this.machineId, required this.state});

  @override
  Widget build(BuildContext context) {
    final records = state.transactions
        .where((t) =>
            t.type == 'vending_out' && t.machineId == machineId)
        .take(15)
        .toList();

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
              title: 'Vending Log',
              subtitle: '${records.length} sales today'),
          const SizedBox(height: 12),
          if (records.isEmpty)
            const EmptyState(
                icon: Icons.receipt_long_outlined,
                label: 'No sales recorded for this machine')
          else
            ...records.map((r) => _LogRow(record: r)),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  final StockTransaction record;
  const _LogRow({required this.record});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('HH:mm');
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Text(fmt.format(record.timestamp),
              style: const TextStyle(
                  fontSize: 10, color: AppColors.textDisabled)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(record.productName,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
                overflow: TextOverflow.ellipsis),
          ),
          Text('\$${record.total.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
