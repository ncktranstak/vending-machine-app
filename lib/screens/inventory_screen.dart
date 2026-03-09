import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../core/models.dart';
import '../widgets/common.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _search = '';
  String _filterCategory = 'All';
  String _filterStatus = 'All';
  String _sortBy = 'Name';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    var products = state.products.where((p) {
      final matchSearch =
          _search.isEmpty ||
          p.name.toLowerCase().contains(_search.toLowerCase()) ||
          p.id.toLowerCase().contains(_search.toLowerCase());
      final matchCat =
          _filterCategory == 'All' || p.category == _filterCategory;
      final matchStatus =
          _filterStatus == 'All' ||
          (_filterStatus == 'Low Stock' && p.isLowStock) ||
          (_filterStatus == 'Out of Stock' && p.isOutOfStock) ||
          (_filterStatus == 'In Stock' && !p.isLowStock);
      return matchSearch && matchCat && matchStatus;
    }).toList();

    products.sort((a, b) {
      switch (_sortBy) {
        case 'Stock ↑':
          return a.stock.compareTo(b.stock);
        case 'Stock ↓':
          return b.stock.compareTo(a.stock);
        case 'Price ↑':
          return a.price.compareTo(b.price);
        case 'Price ↓':
          return b.price.compareTo(a.price);
        default:
          return a.name.compareTo(b.name);
      }
    });

    final categories = [
      'All',
      ...{...state.products.map((p) => p.category)},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Inventory',
            subtitle: 'All products and current stock levels',
          ),
          const SizedBox(height: 20),
          // Summary row
          _buildSummaryRow(state),
          const SizedBox(height: 20),
          // Filters
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (_, constraints) {
                final isWide = constraints.maxWidth > 600;
                return Column(
                  children: [
                    // Search
                    TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search products...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.textMuted,
                          size: 18,
                        ),
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.cardBorder,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.cardBorder,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (isWide)
                      Row(
                        children: [
                          Expanded(child: _buildCategoryFilter(categories)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildStatusFilter()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSortFilter()),
                        ],
                      )
                    else
                      Column(
                        children: [
                          _buildCategoryFilter(categories),
                          const SizedBox(height: 10),
                          _buildStatusFilter(),
                          const SizedBox(height: 10),
                          _buildSortFilter(),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Products grid
          LayoutBuilder(
            builder: (_, constraints) {
              final cols = constraints.maxWidth > 900
                  ? 4
                  : constraints.maxWidth > 600
                  ? 3
                  : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.0,
                ),
                itemCount: products.length,
                itemBuilder: (_, i) => _ProductCard(product: products[i]),
              );
            },
          ),
          const SizedBox(height: 24),
          // Transactions table
          _TransactionsSection(transactions: state.transactions),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(AppState state) {
    return Row(
      children: [
        Expanded(
          child: _SummaryChip(
            label: 'Total SKUs',
            value: state.products.length.toString(),
            color: AppColors.primary,
            icon: Icons.inventory_2_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryChip(
            label: 'In Stock',
            value: state.products.where((p) => !p.isLowStock).length.toString(),
            color: AppColors.success,
            icon: Icons.check_circle_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryChip(
            label: 'Low Stock',
            value: state.lowStockCount.toString(),
            color: AppColors.warning,
            icon: Icons.warning_amber_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryChip(
            label: 'Out of Stock',
            value: state.outOfStockCount.toString(),
            color: AppColors.error,
            icon: Icons.remove_shopping_cart_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilter(List<String> categories) {
    return DropdownButtonFormField<String>(
      value: _filterCategory,
      isDense: true,
      decoration: _filterDecoration('Category'),
      dropdownColor: AppColors.surfaceElevated,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
      onChanged: (v) => setState(() => _filterCategory = v ?? 'All'),
      items: categories
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
    );
  }

  Widget _buildStatusFilter() {
    return DropdownButtonFormField<String>(
      value: _filterStatus,
      isDense: true,
      decoration: _filterDecoration('Status'),
      dropdownColor: AppColors.surfaceElevated,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
      onChanged: (v) => setState(() => _filterStatus = v ?? 'All'),
      items: [
        'All',
        'In Stock',
        'Low Stock',
        'Out of Stock',
      ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
    );
  }

  Widget _buildSortFilter() {
    return DropdownButtonFormField<String>(
      value: _sortBy,
      isDense: true,
      decoration: _filterDecoration('Sort By'),
      dropdownColor: AppColors.surfaceElevated,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
      onChanged: (v) => setState(() => _sortBy = v ?? 'Name'),
      items: [
        'Name',
        'Stock ↑',
        'Stock ↓',
        'Price ↑',
        'Price ↓',
      ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
    );
  }

  InputDecoration _filterDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.surfaceElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      isDense: true,
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Product Card ───────────────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final pct = (product.stock / 60.0).clamp(0.0, 1.0);
    final statusColor = product.isOutOfStock
        ? AppColors.error
        : product.isLowStock
        ? AppColors.warning
        : AppColors.success;

    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderColor: product.isOutOfStock
          ? AppColors.error.withOpacity(0.3)
          : product.isLowStock
          ? AppColors.warning.withOpacity(0.3)
          : AppColors.cardBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.imageEmoji, style: const TextStyle(fontSize: 28)),
              const Spacer(),
              StatusBadge(
                label: product.isOutOfStock
                    ? 'Empty'
                    : product.isLowStock
                    ? 'Low'
                    : 'OK',
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            product.category,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                '${product.stock} units',
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 5,
              backgroundColor: AppColors.cardBorder,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Transactions Section ───────────────────────────────────────────────────────

class _TransactionsSection extends StatefulWidget {
  final List<StockTransaction> transactions;
  const _TransactionsSection({required this.transactions});

  @override
  State<_TransactionsSection> createState() => _TransactionsSectionState();
}

class _TransactionsSectionState extends State<_TransactionsSection> {
  String _typeFilter = 'All';
  int _page = 0;
  static const _pageSize = 10;

  @override
  Widget build(BuildContext context) {
    var txns = widget.transactions.where((t) {
      return _typeFilter == 'All' || t.type == _typeFilter;
    }).toList();

    final totalPages = (txns.length / _pageSize).ceil();
    final page = _page.clamp(0, (totalPages - 1).clamp(0, 999));
    final pageTxns = txns.skip(page * _pageSize).take(_pageSize).toList();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SectionHeader(title: 'All Transactions'),
              const Spacer(),
              DropdownButton<String>(
                value: _typeFilter,
                underline: const SizedBox(),
                dropdownColor: AppColors.surfaceElevated,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
                items: ['All', 'in', 'out', 'vending_out']
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(
                          t == 'in'
                              ? 'Stock In'
                              : t == 'out'
                              ? 'Stock Out'
                              : t == 'vending_out'
                              ? 'Vending Out'
                              : 'All',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() {
                  _typeFilter = v ?? 'All';
                  _page = 0;
                }),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Expanded(flex: 1, child: _TH('ID')),
                Expanded(flex: 2, child: _TH('Product')),
                Expanded(flex: 1, child: _TH('Type')),
                Expanded(flex: 1, child: _TH('Qty')),
                Expanded(flex: 1, child: _TH('Total')),
                Expanded(flex: 2, child: _TH('Date & Time')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...pageTxns.map((t) => _TxnTableRow(txn: t)),
          const SizedBox(height: 12),
          // Pagination
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: page > 0
                    ? () => setState(() => _page = page - 1)
                    : null,
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                '${page + 1} / $totalPages',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              IconButton(
                onPressed: page < totalPages - 1
                    ? () => setState(() => _page = page + 1)
                    : null,
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TH extends StatelessWidget {
  final String text;
  const _TH(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _TxnTableRow extends StatelessWidget {
  final StockTransaction txn;
  const _TxnTableRow({required this.txn});

  @override
  Widget build(BuildContext context) {
    Color typeColor;
    IconData typeIcon;
    String typeLabel;
    switch (txn.type) {
      case 'in':
        typeColor = AppColors.success;
        typeIcon = Icons.arrow_downward_rounded;
        typeLabel = 'IN';
        break;
      case 'out':
        typeColor = AppColors.error;
        typeIcon = Icons.arrow_upward_rounded;
        typeLabel = 'OUT';
        break;
      default:
        typeColor = AppColors.accent;
        typeIcon = Icons.sell_rounded;
        typeLabel = 'VEND';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated.withOpacity(0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Text(
              txn.id,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              txn.productName,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 1,
            child: Row(
              children: [
                Icon(typeIcon, color: typeColor, size: 12),
                const SizedBox(width: 4),
                Text(
                  typeLabel,
                  style: TextStyle(
                    color: typeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              txn.type == 'in' ? '+${txn.quantity}' : '-${txn.quantity}',
              style: TextStyle(
                color: typeColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '\$${txn.total.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _fmt(txn.timestamp),
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, $h:$m';
  }
}
