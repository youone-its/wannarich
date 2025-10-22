import 'package:flutter/material.dart';
import 'models.dart'; // Pastikan file ini ada

class DashboardPage extends StatelessWidget {
  final double totalBalance;
  final double targetSaving;
  final Map<String, AllocationData> allocations;
  final DateTime startDate;
  final DateTime endDate;
  final bool isAutoAllocation;
  final List<SpendingHistory> history;

  const DashboardPage({
    Key? key,
    required this.totalBalance,
    required this.targetSaving,
    required this.allocations,
    required this.startDate,
    required this.endDate,
    required this.isAutoAllocation,
    required this.history,
  }) : super(key: key);

  @override
    Widget build(BuildContext context) {
    final availableBalance = totalBalance - targetSaving;
    final days = endDate.difference(startDate).inDays + 1;
    final dailyBudget = availableBalance / days;

    final validHistory = history.where((spending) {
        final d = spending.date;
        return !d.isBefore(startDate) && !d.isAfter(endDate);
    }).toList();

    final totalSpent = validHistory.fold(0.0, (sum, s) => sum + s.amount);
    final amounts = validHistory.map((s) => s.amount).toList();
    final minCashout = amounts.isEmpty ? 0.0 : amounts.reduce((a, b) => a < b ? a : b);
    final maxCashout = amounts.isEmpty ? 0.0 : amounts.reduce((a, b) => a > b ? a : b);
    final dayLeft = endDate.difference(DateTime.now()).inDays + 1;

    return Scaffold(
        backgroundColor: const Color(0xFF2E2E2E),
        body: SafeArea(
        child: SingleChildScrollView( // ✅ Tambahkan ini
            child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
                children: [
                // Balance
                Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                    child: Text(
                        'Balance',
                        style: TextStyle(
                        color: const Color(0xFF2E2E2E),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        ),
                    ),
                    ),
                ),
                const SizedBox(height: 20),

                // Starting Budget & Day Left
                Row(
                    children: [
                    Expanded(
                        child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                            color: const Color(0xFFE0E0E0),
                            borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                            children: [
                            Text(
                                'Starting Budget',
                                style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                                dailyBudget.toStringAsFixed(2),
                                style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                ),
                            ),
                            ],
                        ),
                        ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                        color: const Color(0xFFA0DDCE),
                        borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                        children: [
                            Text(
                            'Day Left',
                            style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                            ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                            '$dayLeft',
                            style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                            ),
                            ),
                        ],
                        ),
                    ),
                    ],
                ),
                const SizedBox(height: 20),

                // Min & Max Cashout
                Row(
                    children: [
                    Expanded(
                        child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                            color: const Color(0xFFA0DDCE),
                            borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                            children: [
                            Text(
                                'Min\nCashout',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                                minCashout.toStringAsFixed(2),
                                style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                ),
                            ),
                            ],
                        ),
                        ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                            color: const Color(0xFFDDA0A0),
                            borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                            children: [
                            Text(
                                'Max\nCashout',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                                maxCashout.toStringAsFixed(2),
                                style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                ),
                            ),
                            ],
                        ),
                        ),
                    ),
                    ],
                ),
                const SizedBox(height: 20),

                // Total Spending
                Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                    children: [
                        Text(
                        'Total Spending (History)',
                        style: TextStyle(
                            color: const Color(0xFF2E2E2E),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                        ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                        totalSpent.toStringAsFixed(2),
                        style: TextStyle(
                            color: const Color(0xFF2E2E2E),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                        ),
                        ),
                    ],
                    ),
                ),
                const SizedBox(height: 20),

                // Calendar
                Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Text(
                        'Calendar',
                        style: TextStyle(
                            color: const Color(0xFF2E2E2E),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                        ),
                        ),
                        const SizedBox(height: 10),
                        _buildCalendar(context, startDate, endDate, history, dailyBudget),
                    ],
                    ),
                ),
                const SizedBox(height: 20),

                // Tombol Back & +Income
                Row(
                    children: [
                    Expanded(
                        child: ElevatedButton(
                        onPressed: () {
                            Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF5F5F5),
                            foregroundColor: const Color(0xFF2E2E2E),
                            minimumSize: const Size(double.infinity, 70),
                        ),
                        child: const Text('Back'),
                        ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: ElevatedButton(
                        onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Income feature not implemented yet')),
                            );
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFA0DDCE),
                            foregroundColor: const Color(0xFF2E2E2E),
                            minimumSize: const Size(double.infinity, 70),
                        ),
                        child: const Text('+Income'),
                        ),
                    ),
                    ],
                ),
                ],
            ),
            ),
        ),
        ),
    );
    }

  Widget _buildCalendar(BuildContext context, DateTime startDate, DateTime endDate, List<SpendingHistory> history, double dailyBudget) {
    final now = DateTime.now();
    final startMonth = DateTime(startDate.year, startDate.month, 1);
    final endMonth = DateTime(endDate.year, endDate.month + 1, 0); // ✅ Akhir bulan

    return Column(
        children: [
        for (var month = startMonth; !month.isAfter(endMonth); month = DateTime(month.year, month.month + 1)) ...[
            Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
                '${_getMonthName(month.month)} ${month.year}',
                style: TextStyle(
                color: const Color(0xFF2E2E2E),
                fontSize: 18,
                fontWeight: FontWeight.bold,
                ),
            ),
            ),
            GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: 42, // 6 baris x 7 kolom
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 5,
                crossAxisSpacing: 5,
            ),
            itemBuilder: (context, index) {
                final day = index + 1;
                final date = DateTime(month.year, month.month, day);
                if (date.month != month.month || date.isBefore(startDate) || date.isAfter(endDate)) {
                return Container(); // Kosong
                }

                // Hitung pengeluaran hari ini
                final spentToday = history
                    .where((spending) => spending.date.year == date.year && spending.date.month == date.month && spending.date.day == date.day)
                    .fold(0.0, (sum, spending) => sum + spending.amount);

                final percent = dailyBudget > 0 ? (spentToday / dailyBudget) * 100 : 0;

                Color bgColor;
                if (percent >= 90) {
                bgColor = const Color(0xFFDDA0A0); // Merah
                } else if (percent >= 50) {
                bgColor = const Color(0xFFFFF8AA); // Kuning
                } else {
                bgColor = const Color(0xFFA0DDCE); // Hijau
                }

                return Container(
                decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                    child: Text(
                    day.toString(),
                    style: TextStyle(
                        color: const Color(0xFF2E2E2E),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                    ),
                    ),
                ),
                );
            },
            ),
        ],
        ],
    );
    }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}