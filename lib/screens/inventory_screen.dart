import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../core/app_state.dart';
import '../core/models.dart';
import '../widgets/common.dart';

const _categories = ['All', 'Drinks', 'Snacks', 'Food'];

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _categoryFilter = 'All';
  String _stockFilter = 'All'; // All | Low | Out

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    var products = state.products.where((p) {
      final catOk =
          _categoryFilter == 'All' || p.category == _categoryFilter;
      final stockOk = _stockFilter == 'All'
          ? true
          : _stockFilter == 'Low'
              ? p.isLowStock && !p.isOutOfStock
              : p.isOutOfStock;
      return catOk && stockOk;
    }).toList();

    final transactions = state.transactions.take(30).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filters
          AppCard(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Text('Filter:',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textMuted)),
                const SizedBox(width: 10),
                ..._categories.map((c) => _FilterChip(
                      label: c,
                      selected: _categoryFilter == c,
                      onTap: () =>
                          setState(() => _categoryFilter = c),
                    )),
                const SizedBox(width: 12),
                const _Separator(),
                const SizedBox(width: 12),
                ...[('All', 'All'), ('Low', 'Low Stock'), ('Out', 'Out of Stock')]
                    .map((pair) => _FilterChip(
                          label: pair.$2,
                          selected: _stockFilter == pair.$1,
                          accent: pair.$1 == 'Out'
                              ? AppColors.error
                              : pair.$1 == 'Low'
                                  ? AppColors.warning
                                  : null,
                          onTap: () =>
                              setState(() => _stockFilter = pair.$1),
                        )),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Product grid
          _ProductGrid(products: products),
          const SizedBox(height: 20),

          // Transaction table
          _TransactionTable(records: transactions),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? accent;
  const _FilterChip(
      {required this.label,
      required this.selected,
      required this.onTap,
      this.accent});

  @override
  Widget build(BuildContext context) {
    final color = accent ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? color.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: selected ? color.withOpacity(0.4) : AppColors.border,
          ),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                color:
                    selected ? color : AppColors.textMuted)),
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) {
    return Container(
        width: 1, height: 16, color: AppColors.border);
  }
}

// -- Product grid ---------------------------------------------------------------

class _ProductGrid extends StatelessWidget {
  final List<Product> products;
  const _ProductGrid({required this.products});

  static const _categoryIcon = {
    'Drinks': Icons.local_drink_outlined,
    'Snacks': Icons.cookie_outlined,
    'Food': Icons.lunch_dining_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
              title: 'Products',
              subtitle: '${products.length} items'),
          const SizedBox(height: 12),
          if (products.isEmpty)
            const EmptyState(
                icon: Icons.inventory_2_outlined,
                label: 'No products match the filter')
          else
            LayoutBuilder(builder: (context, constraints) {
              final cols = constraints.maxWidth > 800
                  ? 4
                  : constraints.maxWidth > 500
                      ? 3
                      : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.55,
                ),
                itemCount: products.length,
                itemBuilder: (context, i) => _ProductCard(
                    product: products[i],
                    icon: _categoryIcon[products[i].category] ??
                        Icons.shopping_bag_outlined),
              );
            }),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final IconData icon;
  const _ProductCard({required this.product, required this.icon});

  @override
  Widget build(BuildContext context) {
    final stockColor = product.isOutOfStock
        ? AppColors.error
        : product.isLowStock
            ? AppColors.warning
            : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.elevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: product.isOutOfStock
              ? AppColors.error.withOpacity(0.3)
              : product.isLowStock
                  ? AppColors.warning.withOpacity(0.3)
                  : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 15, color: AppColors.textMuted),
              StatusBadge(
                label: product.isOutOfStock
                    ? 'Out'
                    : product.isLowStock
                        ? 'Low'
                        : 'OK',
                color: stockColor,
                dot: false,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted)),
                  Text('${product.stock} units',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: stockColor)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -- Transaction table ----------------------------------------------------------

class _TransactionTable extends StatelessWidget {
  final List<StockTransaction> records;
  const _TransactionTable({required this.records});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
              title: 'All Transactions',
              subtitle: 'Last ${records.length} entries'),
          const SizedBox(height: 12),

          // Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: const Row(
              children: [
                Expanded(
                    flex: 3,
                    child: Text('Product',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted))),
                Expanded(
                    flex: 2,
                    child: Text('Type',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted))),
                Expanded(
                    flex: 2,
                    child: Text('Qty / Total',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted))),
                Text('Time',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted)),
              ],
            ),
          ),

          if (records.isEmpty)
            const EmptyState(
                icon: Icons.receipt_long_outlined,
                label: 'No transactions yet')
          else
            ...records.map((r) => _TxnRow(record: r)),
        ],
      ),
    );
  }
}

class _TxnRow extends StatelessWidget {
  final StockTransaction record;
  const _TxnRow({required this.record});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d, HH:mm');
    final isIn = record.type == 'in';
    final isVend = record.type == 'vending_out';
    final typeLabel =
        isIn ? 'Stock In' : isVend ? 'Vending' : 'Stock Out';
    final typeColor = isIn
        ? AppColors.success
        : isVend
            ? AppColors.info
            : AppColors.error;
    final qtySign = isIn ? '+' : '-';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(record.productName,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary),
                overflow: TextOverflow.ellipsis),
          ),
          Expanded(
            flex: 2,
            child: StatusBadge(label: typeLabel, color: typeColor, dot: false),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$qtySign${record.quantity} units',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isIn ? AppColors.success : AppColors.error)),
                Text('\$${record.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textDisabled)),
              ],
            ),
          ),
          Text(fmt.format(record.timestamp),
              style: const TextStyle(
                  fontSize: 10, color: AppColors.textDisabled)),
        ],
      ),
    );
  }
}
