import 'dart:math';

// ── Domain Models ──────────────────────────────────────────────────────────────

class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  int stock;
  final String imageEmoji;
  final int minStock;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.imageEmoji,
    this.minStock = 5,
  });

  bool get isLowStock => stock <= minStock;
  bool get isOutOfStock => stock == 0;
}

class StockTransaction {
  final String id;
  final String productId;
  final String productName;
  final String type; // 'in' | 'out' | 'vending_out'
  final int quantity;
  final double unitPrice;
  final DateTime timestamp;
  final String? note;
  final String? machineId;

  StockTransaction({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    required this.unitPrice,
    required this.timestamp,
    this.note,
    this.machineId,
  });

  double get total => quantity * unitPrice;
}

class VendingMachine {
  final String id;
  final String name;
  final String location;
  bool isOnline;
  double todaySales;
  int totalTransactions;
  final Map<String, int> slotStock; // productId -> qty

  VendingMachine({
    required this.id,
    required this.name,
    required this.location,
    required this.isOnline,
    required this.todaySales,
    required this.totalTransactions,
    required this.slotStock,
  });

  /// Total units currently loaded across all slots.
  int get totalSlotStock => slotStock.values.fold(0, (s, v) => s + v);

  /// Stock level as 0–100 percentage (assumes 50 units capacity).
  int get stockLevel => (totalSlotStock / 50.0 * 100).round().clamp(0, 100);
}

class SaleRecord {
  final DateTime time;
  final double amount;
  final String productName;
  final String machineId;

  SaleRecord({
    required this.time,
    required this.amount,
    required this.productName,
    required this.machineId,
  });
}

// ── Mock Data ──────────────────────────────────────────────────────────────────

final _rng = Random(42);

List<Product> generateProducts() => [
  Product(
    id: 'P001',
    name: 'Cola 330ml',
    category: 'Drinks',
    price: 1.50,
    stock: 48,
    imageEmoji: '🥤',
    minStock: 10,
  ),
  Product(
    id: 'P002',
    name: 'Water 500ml',
    category: 'Drinks',
    price: 0.80,
    stock: 72,
    imageEmoji: '💧',
    minStock: 15,
  ),
  Product(
    id: 'P003',
    name: 'Energy Drink',
    category: 'Drinks',
    price: 2.50,
    stock: 4,
    imageEmoji: '⚡',
    minStock: 8,
  ),
  Product(
    id: 'P004',
    name: 'Chips BBQ',
    category: 'Snacks',
    price: 1.20,
    stock: 0,
    imageEmoji: '🍟',
    minStock: 5,
  ),
  Product(
    id: 'P005',
    name: 'Chocolate Bar',
    category: 'Snacks',
    price: 1.80,
    stock: 36,
    imageEmoji: '🍫',
    minStock: 6,
  ),
  Product(
    id: 'P006',
    name: 'Sandwich',
    category: 'Food',
    price: 4.50,
    stock: 12,
    imageEmoji: '🥪',
    minStock: 4,
  ),
  Product(
    id: 'P007',
    name: 'Coffee Can',
    category: 'Drinks',
    price: 2.00,
    stock: 3,
    imageEmoji: '☕',
    minStock: 8,
  ),
  Product(
    id: 'P008',
    name: 'Orange Juice',
    category: 'Drinks',
    price: 1.90,
    stock: 24,
    imageEmoji: '🍊',
    minStock: 8,
  ),
  Product(
    id: 'P009',
    name: 'Gum Pack',
    category: 'Snacks',
    price: 0.90,
    stock: 60,
    imageEmoji: '🍬',
    minStock: 10,
  ),
  Product(
    id: 'P010',
    name: 'Protein Bar',
    category: 'Food',
    price: 3.20,
    stock: 18,
    imageEmoji: '🏋️',
    minStock: 5,
  ),
  Product(
    id: 'P011',
    name: 'Sparkling Water',
    category: 'Drinks',
    price: 1.10,
    stock: 2,
    imageEmoji: '🫧',
    minStock: 8,
  ),
  Product(
    id: 'P012',
    name: 'Nuts Mix',
    category: 'Snacks',
    price: 2.20,
    stock: 28,
    imageEmoji: '🥜',
    minStock: 6,
  ),
];

List<VendingMachine> generateMachines() => [
  VendingMachine(
    id: 'VM01',
    name: 'Lobby A',
    location: 'Floor 1 - Main Entrance',
    isOnline: true,
    todaySales: 148.50,
    totalTransactions: 62,
    slotStock: {'P001': 12, 'P002': 8, 'P003': 0, 'P005': 6},
  ),
  VendingMachine(
    id: 'VM02',
    name: 'Office Wing',
    location: 'Floor 3 - East Wing',
    isOnline: true,
    todaySales: 231.20,
    totalTransactions: 97,
    slotStock: {'P001': 4, 'P006': 2, 'P007': 1, 'P010': 3},
  ),
  VendingMachine(
    id: 'VM03',
    name: 'Cafeteria',
    location: 'Floor 2 - Cafeteria',
    isOnline: false,
    todaySales: 67.80,
    totalTransactions: 28,
    slotStock: {'P002': 20, 'P004': 0, 'P008': 5},
  ),
  VendingMachine(
    id: 'VM04',
    name: 'Parking Level',
    location: 'B1 - Parking',
    isOnline: true,
    todaySales: 89.40,
    totalTransactions: 38,
    slotStock: {'P001': 9, 'P002': 15, 'P009': 12},
  ),
];

List<StockTransaction> generateTransactions() {
  final products = generateProducts();
  final now = DateTime.now();
  final txns = <StockTransaction>[];
  int counter = 1;
  final types = ['in', 'out', 'vending_out', 'in', 'vending_out'];
  final machines = ['VM01', 'VM02', 'VM03', 'VM04'];

  for (int d = 6; d >= 0; d--) {
    final day = now.subtract(Duration(days: d));
    final count = 8 + _rng.nextInt(8);
    for (int i = 0; i < count; i++) {
      final p = products[_rng.nextInt(products.length)];
      final t = types[_rng.nextInt(types.length)];
      txns.add(
        StockTransaction(
          id: 'TXN${counter.toString().padLeft(4, '0')}',
          productId: p.id,
          productName: p.name,
          type: t,
          quantity: t == 'in' ? (10 + _rng.nextInt(40)) : (1 + _rng.nextInt(8)),
          unitPrice: p.price,
          timestamp: day.subtract(
            Duration(hours: _rng.nextInt(14), minutes: _rng.nextInt(60)),
          ),
          note: t == 'in' ? 'Restocked from warehouse' : null,
          machineId: t == 'vending_out'
              ? machines[_rng.nextInt(machines.length)]
              : null,
        ),
      );
      counter++;
    }
  }
  txns.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return txns;
}

List<SaleRecord> generateRealtimeSales() {
  final now = DateTime.now();
  final products = generateProducts();
  final machines = ['VM01', 'VM02', 'VM03', 'VM04'];
  return List.generate(20, (i) {
    final p = products[_rng.nextInt(products.length)];
    return SaleRecord(
      time: now.subtract(Duration(minutes: i * 4 + _rng.nextInt(3))),
      amount: p.price * (1 + _rng.nextInt(3)),
      productName: p.name,
      machineId: machines[_rng.nextInt(machines.length)],
    );
  });
}

List<double> generateHourlySales() {
  return List.generate(24, (h) {
    if (h < 6) return _rng.nextDouble() * 10;
    if (h < 9) return 20 + _rng.nextDouble() * 30;
    if (h < 12) return 40 + _rng.nextDouble() * 50;
    if (h < 14) return 60 + _rng.nextDouble() * 80;
    if (h < 17) return 30 + _rng.nextDouble() * 40;
    if (h < 20) return 50 + _rng.nextDouble() * 60;
    return 10 + _rng.nextDouble() * 20;
  });
}

List<double> generateWeeklySales() {
  return [312.50, 287.30, 341.80, 298.60, 425.20, 536.70, 189.40];
}
