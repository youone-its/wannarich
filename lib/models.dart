class AllocationData {
  final double percentage;
  final bool isMonthly;
  
  AllocationData({
    required this.percentage,
    required this.isMonthly,
  });
}

class SpendingHistory {
  final String id; // 🔑 Tambahkan ID unik
  final DateTime date;
  final double amount;
  final String category;

  SpendingHistory({
    required this.id,
    required this.date,
    required this.amount,
    required this.category,
  });

  factory SpendingHistory.newEntry({
    required double amount,
    required String category,
  }) {
    return SpendingHistory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      amount: amount,
      category: category,
    );
  }
}