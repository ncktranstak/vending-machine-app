import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_state.dart';
import '../core/theme.dart';
import '../core/models.dart';
import '../widgets/common.dart';

class StockOutScreen extends StatefulWidget {
  const StockOutScreen({super.key});

  @override
  State<StockOutScreen> createState() => _StockOutScreenState();
}

class _StockOutScreenState extends State<StockOutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();
  Product? _selectedProduct;
  String _reason = 'Damaged / Expired';
  bool _submitted = false;
  String? _errorMsg;

  static const _reasons = [
    'Damaged / Expired',
    'Promotional Use',
    'Internal Consumption',
    'Transfer to Machine',
    'Other',
  ];

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit(AppState state) {
    setState(() => _errorMsg = null);
    if (!_formKey.currentState!.validate() || _selectedProduct == null) return;
    final qty = int.parse(_qtyController.text.trim());
    if (qty > _selectedProduct!.stock) {
      setState(
        () => _errorMsg =
            'Insufficient stock. Available: ${_selectedProduct!.stock}',
      );
      return;
    }
    state.addStockOut(
      _selectedProduct!.id,
      qty,
      note: '${_reason}: ${_noteController.text.trim()}',
    );
    setState(() {
      _submitted = true;
      _selectedProduct = null;
      _qtyController.clear();
      _noteController.clear();
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _submitted = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final recentOut = state.transactions
        .where((t) => t.type == 'out')
        .take(20)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final isWide = constraints.maxWidth > 700;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Stock Out',
                subtitle:
                    'Record outgoing inventory (damaged, expired, internal)',
              ),
              const SizedBox(height: 24),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildForm(state)),
                    const SizedBox(width: 20),
                    Expanded(flex: 3, child: _buildHistory(recentOut)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildForm(state),
                    const SizedBox(height: 20),
                    _buildHistory(recentOut),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildForm(AppState state) {
    return GlassCard(
      child: Form(
        key: _formKey,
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
                      colors: [AppColors.error, Color(0xFFDC2626)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.remove_shopping_cart_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'New Stock Out',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Product picker
            DropdownButtonFormField<Product>(
              value: _selectedProduct,
              decoration: InputDecoration(
                labelText: 'Select Product',
                prefixIcon: const Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.textMuted,
                  size: 18,
                ),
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
                    color: AppColors.error,
                    width: 2,
                  ),
                ),
              ),
              dropdownColor: AppColors.surfaceElevated,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              validator: (v) => v == null ? 'Please select a product' : null,
              onChanged: (p) => setState(() => _selectedProduct = p),
              items: state.products
                  .where((p) => !p.isOutOfStock)
                  .map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Row(
                        children: [
                          Text(p.imageEmoji),
                          const SizedBox(width: 8),
                          Text(
                            '${p.name} (${p.stock} avail)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
            if (_selectedProduct != null) ...[
              const SizedBox(height: 12),
              _StockWarning(product: _selectedProduct!),
            ],
            const SizedBox(height: 16),
            // Reason
            DropdownButtonFormField<String>(
              value: _reason,
              decoration: InputDecoration(
                labelText: 'Reason',
                prefixIcon: const Icon(
                  Icons.category_outlined,
                  color: AppColors.textMuted,
                  size: 18,
                ),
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
                    color: AppColors.error,
                    width: 2,
                  ),
                ),
              ),
              dropdownColor: AppColors.surfaceElevated,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              onChanged: (v) => setState(() => _reason = v ?? _reason),
              items: _reasons
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _qtyController,
              label: 'Quantity',
              hint: 'e.g. 3',
              prefixIcon: Icons.numbers_rounded,
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                final n = int.tryParse(v.trim());
                if (n == null || n <= 0) return 'Enter a valid quantity';
                return null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _noteController,
              label: 'Additional Notes',
              hint: 'Optional details',
              prefixIcon: Icons.notes_rounded,
            ),
            const SizedBox(height: 24),
            if (_errorMsg != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.error,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _errorMsg!,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_submitted)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.accentOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.accentOrange.withOpacity(0.3),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.accentOrange,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Stock out recorded.',
                      style: TextStyle(
                        color: AppColors.accentOrange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            else
              GradientButton(
                label: 'Confirm Stock Out',
                icon: Icons.remove_rounded,
                gradient: [AppColors.error, const Color(0xFFDC2626)],
                onPressed: () => _submit(state),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistory(List<StockTransaction> txns) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Recent Stock Out',
            subtitle: 'Last 20 outbound transactions',
          ),
          const SizedBox(height: 16),
          if (txns.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No stock out records yet',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else
            ...txns.map((t) => _OutTxnRow(txn: t)),
        ],
      ),
    );
  }
}

class _StockWarning extends StatelessWidget {
  final Product product;
  const _StockWarning({required this.product});

  @override
  Widget build(BuildContext context) {
    final color = product.isLowStock
        ? AppColors.warning
        : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Text(product.imageEmoji),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${product.name} — ${product.stock} units available',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (product.isLowStock)
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warning,
              size: 16,
            ),
        ],
      ),
    );
  }
}

class _OutTxnRow extends StatelessWidget {
  final StockTransaction txn;
  const _OutTxnRow({required this.txn});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, HH:mm').format(txn.timestamp);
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
              color: AppColors.error.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_upward_rounded,
              color: AppColors.error,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn.productName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${txn.note ?? 'Stock out'} · $dateStr',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '-${txn.quantity} units',
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              Text(
                '\$${txn.total.toStringAsFixed(2)}',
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
  }
}
