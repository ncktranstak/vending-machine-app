import 'dart:async';
import 'package:flutter/material.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  // Navigation
  int _selectedIndex = 0;
  int get selectedIndex => _selectedIndex;

  // Data
  late List<Product> products;
  late List<StockTransaction> transactions;
  late List<VendingMachine> machines;
  late List<SaleRecord> realtimeSales;
  late List<double> hourlySales;
  late List<double> weeklySales;

  // Realtime ticker
  Timer? _realtimeTimer;
  double _todayTotalSales = 0;
  int _todayTotalTransactions = 0;

  AppState() {
    products = generateProducts();
    transactions = generateTransactions();
    machines = generateMachines();
    realtimeSales = generateRealtimeSales();
    hourlySales = generateHourlySales();
    weeklySales = generateWeeklySales();
    _todayTotalSales = machines.fold(0, (s, m) => s + m.todaySales);
    _todayTotalTransactions = machines.fold(
      0,
      (s, m) => s + m.totalTransactions,
    );
    _startRealtimeTicker();
  }

  double get todayTotalSales => _todayTotalSales;
  int get todayTotalTransactions => _todayTotalTransactions;
  int get lowStockCount =>
      products.where((p) => p.isLowStock && !p.isOutOfStock).length;
  int get outOfStockCount => products.where((p) => p.isOutOfStock).length;

  void setIndex(int i) {
    _selectedIndex = i;
    notifyListeners();
  }

  void addStockIn(String productId, int qty, {String? note}) {
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    products[idx].stock += qty;
    transactions.insert(
      0,
      StockTransaction(
        id: 'TXN${DateTime.now().millisecondsSinceEpoch}',
        productId: productId,
        productName: products[idx].name,
        type: 'in',
        quantity: qty,
        unitPrice: products[idx].price,
        timestamp: DateTime.now(),
        note: note ?? 'Manual stock in',
      ),
    );
    notifyListeners();
  }

  void addStockOut(String productId, int qty, {String? note}) {
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    if (products[idx].stock < qty) return;
    products[idx].stock -= qty;
    transactions.insert(
      0,
      StockTransaction(
        id: 'TXN${DateTime.now().millisecondsSinceEpoch}',
        productId: productId,
        productName: products[idx].name,
        type: 'out',
        quantity: qty,
        unitPrice: products[idx].price,
        timestamp: DateTime.now(),
        note: note ?? 'Manual stock out',
      ),
    );
    notifyListeners();
  }

  void addVendingOut(String productId, int qty, String machineId) {
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    if (products[idx].stock < qty) return;
    products[idx].stock -= qty;
    final sale = qty * products[idx].price;
    _todayTotalSales += sale;
    _todayTotalTransactions++;

    final machineIdx = machines.indexWhere((m) => m.id == machineId);
    if (machineIdx != -1) {
      machines[machineIdx].todaySales += sale;
      machines[machineIdx].totalTransactions++;
    }

    transactions.insert(
      0,
      StockTransaction(
        id: 'TXN${DateTime.now().millisecondsSinceEpoch}',
        productId: productId,
        productName: products[idx].name,
        type: 'vending_out',
        quantity: qty,
        unitPrice: products[idx].price,
        timestamp: DateTime.now(),
        machineId: machineId,
      ),
    );
    realtimeSales.insert(
      0,
      SaleRecord(
        time: DateTime.now(),
        amount: sale,
        productName: products[idx].name,
        machineId: machineId,
      ),
    );
    if (realtimeSales.length > 50) realtimeSales.removeLast();
    notifyListeners();
  }

  void _startRealtimeTicker() {
    _realtimeTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      // Simulate a random new vending sale
      if (products.isNotEmpty) {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _realtimeTimer?.cancel();
    super.dispose();
  }
}
