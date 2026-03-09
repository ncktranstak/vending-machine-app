import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../core/app_state.dart';
import '../core/models.dart';
import '../widgets/common.dart';

class StockInScreen extends StatefulWidget {
  const StockInScreen({super.key});

  @override
  State<StockInScreen> createState() => _StockInScreenState();
}

class _StockInScreenState extends State<StockInScreen> {
  String? _selectedProductId;
  final _qtyController = TextEditingController(text: '1');
  final _noteController = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit(AppState state) {
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    if (_selectedProductId == null || qty <= 0) return;
    state.addStockIn(_selectedProductId!, qty,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim());
    setState(() {
      _submitted = true;
      _selectedProductId = null;
      _qtyController.text = '1';
      _noteController.clear();
    });
    Future.delayed(const Duration(seconds: 2),
        () => mounted ? setState(() => _submitted = false) : null);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final history = state.transactions
        .where((t) => t.type == 'in')
        .take(20)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        return isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                      width: 360,
                      child: _StockInForm(
                        state: state,
                        selectedId: _selectedProductId,
                        qtyCtrl: _qtyController,
                        noteCtrl: _noteController,
                        submitted: _submitted,
                        onProductSelected: (id) =>
                            setState(() => _selectedProductId = id),
                        onSubmit: () => _submit(state),
                      )),
                  const SizedBox(width: 16),
                  Expanded(child: _HistoryTable(records: history)),
                ],
              )
            : Column(
                children: [
                  _StockInForm(
                    state: state,
                    selectedId: _selectedProductId,
                    qtyCtrl: _qtyController,
                    noteCtrl: _noteController,
                    submitted: _submitted,
                    onProductSelected: (id) =>
                        setState(() => _selectedProductId = id),
                    onSubmit: () => _submit(state),
                  ),
                  const SizedBox(height: 16),
                  _HistoryTable(records: history),
                ],
              );
      }),
    );
  }
}

// -- Form -----------------------------------------------------------------------

class _StockInForm extends StatelessWidget {
  final AppState state;
  final String? selectedId;
  final TextEditingController qtyCtrl;
  final TextEditingController noteCtrl;
  final bool submitted;
  final ValueChanged<String?> onProductSelected;
  final VoidCallback onSubmit;

  const _StockInForm({
    required this.state,
    required this.selectedId,
    required this.qtyCtrl,
    required this.noteCtrl,
    required this.submitted,
    required this.onProductSelected,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final product = selectedId != null
        ? state.products.firstWhere((p) => p.id == selectedId,
            orElse: () => state.products.first)
        : null;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.arrow_downward_rounded,
                    size: 15, color: AppColors.success),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Stock In',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                  Text('Add inventory',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const AppDivider(),
          const SizedBox(height: 16),

          if (submitted)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: AppColors.success.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_outline_rounded,
                      size: 14, color: AppColors.success),
                  SizedBox(width: 8),
                  Text('Stock added successfully',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppColors.success,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),

          const Text('Product',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.elevated,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedId,
                hint: const Text('Select product',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textMuted)),
                isExpanded: true,
                dropdownColor: AppColors.elevated,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textPrimary),
                items: state.products
                    .map((p) => DropdownMenuItem(
                        value: p.id,
                        child: Text(p.name,
                            overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: onProductSelected,
              ),
            ),
          ),

          if (product != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _InfoPill(
                      label: 'Current stock', value: '${product.stock}'),
                  _InfoPill(
                      label: 'Min stock',
                      value: '${product.minStock}'),
                  _InfoPill(
                      label: 'Price',
                      value: '\$${product.price.toStringAsFixed(2)}'),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),

          const Text('Quantity',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          AppTextField(
            controller: qtyCtrl,
            hint: 'e.g. 24',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),

          const Text('Note (optional)',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          AppTextField(
            controller: noteCtrl,
            hint: 'Supplier delivery, restock...',
            maxLines: 2,
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: 'Confirm Stock In',
              onPressed: selectedId != null ? onSubmit : null,
              icon: Icons.add_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final String value;
  const _InfoPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 9,
                color: AppColors.textDisabled,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
      ],
    );
  }
}

// -- History table --------------------------------------------------------------

class _HistoryTable extends StatelessWidget {
  final List<StockTransaction> records;
  const _HistoryTable({required this.records});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
              title: 'Stock In History',
              subtitle: '${records.length} records'),
          const SizedBox(height: 12),
          if (records.isEmpty)
            const EmptyState(
                icon: Icons.history_rounded, label: 'No stock in records')
          else
            Column(children: records.map((r) => _TxnRow(record: r)).toList()),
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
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
            child: Text(record.note ?? '—',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textMuted),
                overflow: TextOverflow.ellipsis),
          ),
          Text('+${record.quantity}',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.success)),
          const SizedBox(width: 12),
          Text(fmt.format(record.timestamp),
              style: const TextStyle(
                  fontSize: 10, color: AppColors.textDisabled)),
        ],
      ),
    );
  }
}
