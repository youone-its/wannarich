import 'package:flutter/material.dart';
import 'models.dart'; // Pastikan file ini ada
import 'dashboard_page.dart';
class HomePage extends StatefulWidget {
  final double totalBalance;
  final double targetSaving;
  final Map<String, AllocationData> allocations;
  final DateTime startDate;
  final DateTime endDate;
  final bool isAutoAllocation;

  const HomePage({
    Key? key,
    required this.totalBalance,
    required this.targetSaving,
    required this.allocations,
    required this.startDate,
    required this.endDate,
    required this.isAutoAllocation,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  String inputAmount = '';
  List<SpendingHistory> history = [];
  Map<String, double> dailySpending = {};
  Map<String, double> monthlySpending = {};

  AnimationController? _animationController;
  double _dragPosition = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  String _formatRupiah(String rawInput) {
    if (rawInput.isEmpty) return '0';
    // Hanya ambil digit
    String digits = rawInput.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '0';

    // Format dengan titik setiap 3 digit dari belakang
    String formatted = '';
    for (int i = digits.length - 1, j = 0; i >= 0; i--, j++) {
      if (j > 0 && j % 3 == 0) formatted = '.' + formatted;
      formatted = digits[i] + formatted;
    }
    return formatted;
  }

  void _animateToPosition(double target) {
    if (_animationController == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_animationController != null) {
          _animateToPosition(target);
        }
      });
      return;
    }

    final animation = Tween<double>(
      begin: _dragPosition,
      end: target,
    ).animate(CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeOut,
    ));

    animation.addListener(() {
      setState(() {
        _dragPosition = animation.value;
      });
    });

    _animationController!
      ..reset()
      ..forward();
  }

  double _getTodayBalance() {
    final availableBalance = widget.totalBalance - widget.targetSaving;
    final days = widget.endDate.difference(widget.startDate).inDays + 1;

    if (widget.isAutoAllocation) {
      final dailyBudget = availableBalance / days;
      final spent = dailySpending.values.fold(0.0, (sum, val) => sum + val);
      return dailyBudget - spent;
    } else {
      double totalDailyBudget = 0;
      widget.allocations.forEach((category, data) {
        if (!data.isMonthly) {
          totalDailyBudget += (availableBalance / days) * (data.percentage / 100);
        }
      });
      final spent = dailySpending.values.fold(0.0, (sum, val) => sum + val);
      return totalDailyBudget - spent;
    }
  }

  Color _getBalanceColor() {
    final availableBalance = widget.totalBalance - widget.targetSaving;
    final days = widget.endDate.difference(widget.startDate).inDays + 1;
    final spent = dailySpending.values.fold(0.0, (sum, val) => sum + val);

    double dailyBudget;
    if (widget.isAutoAllocation) {
      dailyBudget = availableBalance / days;
    } else {
      dailyBudget = 0;
      widget.allocations.forEach((category, data) {
        if (!data.isMonthly) {
          dailyBudget += (availableBalance / days) * (data.percentage / 100);
        }
      });
    }

    final spentPercentage = dailyBudget > 0 ? (spent / dailyBudget) * 100 : 0;

    if (spentPercentage >= 90) {
      return const Color(0xFFDDA0A0);
    } else if (spentPercentage >= 50) {
      return const Color(0xFFFFF8AA);
    } else {
      return const Color(0xFFA0DDCE);
    }
  }

  void _addDigit(String digit) {
    setState(() {
      inputAmount += digit;
    });
  }

  void _deleteDigit() {
    setState(() {
      if (inputAmount.isNotEmpty) {
        inputAmount = inputAmount.substring(0, inputAmount.length - 1);
      }
    });
  }

  void _submitAmount() {
    if (inputAmount.isEmpty) return;

    final amount = double.tryParse(inputAmount);
    if (amount == null || amount <= 0) {
      _showError('Please enter a valid amount');
      return;
    }

    if (widget.isAutoAllocation) {
      _processAutoSpending(amount);
    } else {
      _showCategoryDialog(amount);
    }

    // ✅ Reset input setelah submit
    setState(() {
      inputAmount = '';
    });
  }

  void _showCategoryDialog(double amount) {
    String? selectedCategory;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              backgroundColor: const Color(0xFFF5F5F5),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Select Category',
                      style: TextStyle(
                        color: const Color(0xFF2E2E2E),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...widget.allocations.keys.map((category) {
                      return RadioListTile<String>(
                        title: Text(category),
                        value: category,
                        groupValue: selectedCategory,
                        activeColor: const Color(0xFFA0DDCE),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedCategory = value;
                          });
                        },
                      );
                    }).toList(),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E2E2E),
                          ),
                          child: Text('Cancel', style: TextStyle(color: Colors.white)),
                        ),
                        ElevatedButton(
                          onPressed: selectedCategory != null
                              ? () {
                                  _processSpending(amount, selectedCategory!);
                                  Navigator.pop(context);
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFA0DDCE),
                            disabledBackgroundColor: Colors.grey,
                          ),
                          child: Text('OK', style: TextStyle(color: Color(0xFF2E2E2E))),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _processAutoSpending(double amount) {
    final availableBalance = widget.totalBalance - widget.targetSaving;
    final days = widget.endDate.difference(widget.startDate).inDays + 1;
    final dailyBudget = availableBalance / days;
    final spent = dailySpending['auto'] ?? 0;
    final remaining = dailyBudget - spent - amount;

    dailySpending['auto'] = spent + amount;

    setState(() {
      history.insert(0, SpendingHistory.newEntry(
        amount: amount,
        category: 'Daily Spending',
      ));
      // Jangan reset inputAmount di sini karena edit/delete tidak boleh mengganggu input
    });

    _showRemainingNotification('daily budget', remaining);
  }

  void _processSpending(double amount, String category) {
    final allocationData = widget.allocations[category]!;
    final availableBalance = widget.totalBalance - widget.targetSaving;
    final days = widget.endDate.difference(widget.startDate).inDays + 1;

    double categoryBudget;
    double remaining;

    if (allocationData.isMonthly) {
      categoryBudget = availableBalance * (allocationData.percentage / 100);
      final spent = monthlySpending[category] ?? 0;
      remaining = categoryBudget - spent - amount;
      monthlySpending[category] = spent + amount;
    } else {
      categoryBudget = (availableBalance / days) * (allocationData.percentage / 100);
      final spent = dailySpending[category] ?? 0;
      remaining = categoryBudget - spent - amount;
      dailySpending[category] = spent + amount;
    }

    setState(() {
      history.insert(0, SpendingHistory.newEntry(
        amount: amount,
        category: category,
      ));
      // Jangan reset inputAmount
    });

    _showRemainingNotification(category, remaining);
  }


  void _deleteHistoryItemBySpending(SpendingHistory spending) {
    final amount = spending.amount;
    final category = spending.category;

    // Kembalikan dana
    if (widget.allocations.containsKey(category)) {
      final allocationData = widget.allocations[category]!;
      if (allocationData.isMonthly) {
        monthlySpending[category] = (monthlySpending[category] ?? 0) - amount;
        if (monthlySpending[category]! <= 0) monthlySpending.remove(category);
      } else {
        dailySpending[category] = (dailySpending[category] ?? 0) - amount;
        if (dailySpending[category]! <= 0) dailySpending.remove(category);
      }
    } else {
      dailySpending['auto'] = (dailySpending['auto'] ?? 0) - amount;
      if (dailySpending['auto']! <= 0) dailySpending.remove('auto');
    }

    setState(() {
      history.remove(spending);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted $category'), backgroundColor: Colors.green),
    );
  }

  // 🔥 Baru: Edit item history
  void _editHistoryItem(SpendingHistory oldSpending) {
    String newAmountStr = oldSpending.amount.toString();
    String? selectedCategory = oldSpending.category;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Edit Spending',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      decoration: InputDecoration(labelText: 'Amount'),
                      keyboardType: TextInputType.number,
                      onChanged: (value) => newAmountStr = value,
                      controller: TextEditingController(text: oldSpending.amount.toString()),
                    ),
                    const SizedBox(height: 10),
                    if (!widget.isAutoAllocation)
                      Column(
                        children: [
                          const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
                          ...widget.allocations.keys.map((cat) {
                            return RadioListTile<String>(
                              title: Text(cat),
                              value: cat,
                              groupValue: selectedCategory,
                              onChanged: (v) {
                                setStateDialog(() => selectedCategory = v);
                              },
                            );
                          }).toList(),
                        ],
                      ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            final newAmount = double.tryParse(newAmountStr);
                            if (newAmount == null || newAmount <= 0) {
                              _showError('Invalid amount');
                              return;
                            }

                            setState(() {
                              // Kurangi alokasi lama
                              _adjustSpending(oldSpending, -oldSpending.amount);
                              
                              // Tambah alokasi baru
                              final newCat = widget.isAutoAllocation ? 'Daily Spending' : selectedCategory!;
                              _adjustSpendingForNew(newCat, newAmount);

                              // ✅ Ganti nilai item, TANPA HAPUS
                              final index = history.indexOf(oldSpending);
                              if (index != -1) {
                                history[index] = SpendingHistory(
                                  id: oldSpending.id, // 🔑 Pertahankan ID!
                                  date: DateTime.now(),
                                  amount: newAmount,
                                  category: newCat,
                                );
                              }
                            });
                            Navigator.pop(context);
                          },
                          child: Text('Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRemainingNotification(String category, double remaining) {
    final message = remaining >= 0
        ? 'Rest of your $category money is ${remaining.toStringAsFixed(2)}'
        : 'You exceeded your $category budget by ${(-remaining).toStringAsFixed(2)}';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: remaining >= 0 ? const Color(0xFFA0DDCE) : const Color(0xFFDDA0A0),
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF2E2E2E),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF2E2E2E),
      body: SafeArea(
        child: Stack(
          children: [
            GestureDetector(
              onVerticalDragUpdate: (details) {
                if (details.primaryDelta! > 10 && _dragPosition < 0.5) {
                  _animateToPosition(1.0);
                }
              },
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            decoration: BoxDecoration(
                              color: _getBalanceColor(),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Balance',
                                  style: TextStyle(
                                    color: const Color(0xFF2E2E2E),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _getTodayBalance().toStringAsFixed(2),
                                  style: TextStyle(
                                    color: const Color(0xFF2E2E2E),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DashboardPage(
                                  totalBalance: widget.totalBalance,
                                  targetSaving: widget.targetSaving,
                                  allocations: widget.allocations,
                                  startDate: widget.startDate,
                                  endDate: widget.endDate,
                                  isAutoAllocation: widget.isAutoAllocation,
                                  history: history, // Kirim data history agar dashboard bisa hitung min/max/spending
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 55,
                            height: 55,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.settings,
                              color: const Color(0xFF2E2E2E),
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 500, // 🔸 Atur tinggi sesuai keinginan (misal: 140–180)
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Input Cash Out',
                              style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 20, // 🔸 Opsional: sedikit kecilkan font
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12), // 🔸 Kurangi jarak
                            Text(
                               _formatRupiah(inputAmount),
                              style: TextStyle(
                                color: const Color(0xFF2E2E2E),
                                fontSize: 40, // 🔸 Opsional: sedikit kecilkan
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildCalculatorSection(),
                ],
              ),
            ),
            if (_dragPosition > 0)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: screenHeight * 0.9 * _dragPosition,
                child: GestureDetector(
                  onVerticalDragUpdate: (details) {
                    setState(() {
                      _dragPosition += details.primaryDelta! / screenHeight;
                      _dragPosition = _dragPosition.clamp(0.0, 1.0);
                    });
                  },
                  onVerticalDragEnd: (details) {
                    if (_dragPosition > 0.5) {
                      _animateToPosition(1.0);
                    } else {
                      _animateToPosition(0.0);
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.all(20.0),
                            children: [
                              Text(
                                'Spending History',
                                style: TextStyle(
                                  color: const Color(0xFF2E2E2E),
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),
                              // 🔥 Gunakan List.generate untuk akses index
                              ...List.generate(
                                history.length,
                                (index) => _buildHistoryItemWithSwipe(history[index], index),
                              ).toList(),
                              if (history.isEmpty)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(40.0),
                                    child: Text(
                                      'No spending history yet',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12.0, top: 12.0),
                          child: Container(
                            width: 60,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(SpendingHistory oldSpending) {
    String newAmountStr = oldSpending.amount.toString();
    String? selectedCategory = oldSpending.category;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Edit Spending', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    TextField(
                      decoration: InputDecoration(labelText: 'Amount'),
                      keyboardType: TextInputType.number,
                      onChanged: (value) => newAmountStr = value,
                      controller: TextEditingController(text: oldSpending.amount.toString()),
                    ),
                    const SizedBox(height: 10),
                    if (!widget.isAutoAllocation)
                      Column(
                        children: [
                          const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
                          ...widget.allocations.keys.map((cat) {
                            return RadioListTile<String>(
                              title: Text(cat),
                              value: cat,
                              groupValue: selectedCategory,
                              onChanged: (v) {
                                setStateDialog(() => selectedCategory = v);
                              },
                            );
                          }).toList(),
                        ],
                      ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(onPressed: Navigator.of(context).pop, child: Text('Cancel')),
                        ElevatedButton(
                          onPressed: () {
                            final newAmount = double.tryParse(newAmountStr);
                            if (newAmount == null || newAmount <= 0) {
                              _showError('Invalid amount');
                              return;
                            }

                            // ✅ Update langsung tanpa hapus
                            setState(() {
                              // Kurangi alokasi lama
                              _adjustSpending(oldSpending, -oldSpending.amount);
                              // Tambah alokasi baru
                              final newCat = widget.isAutoAllocation ? 'Daily Spending' : selectedCategory!;
                              _adjustSpendingForNew(newCat, newAmount);
                              // Ganti di history
                              final idx = history.indexOf(oldSpending);
                              if (idx != -1) {
                                history[idx] = SpendingHistory.newEntry(
                                  amount: newAmount,
                                  category: newCat,
                                );
                              }
                            });
                            Navigator.pop(context);
                          },
                          child: Text('Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _adjustSpending(SpendingHistory spending, double delta) {
    if (widget.allocations.containsKey(spending.category)) {
      final data = widget.allocations[spending.category]!;
      if (data.isMonthly) {
        monthlySpending[spending.category] = (monthlySpending[spending.category] ?? 0) + delta;
      } else {
        dailySpending[spending.category] = (dailySpending[spending.category] ?? 0) + delta;
      }
    } else {
      dailySpending['auto'] = (dailySpending['auto'] ?? 0) + delta;
    }
  }

  void _adjustSpendingForNew(String category, double amount) {
    if (widget.isAutoAllocation) {
      dailySpending['auto'] = (dailySpending['auto'] ?? 0) + amount;
    } else {
      final data = widget.allocations[category]!;
      if (data.isMonthly) {
        monthlySpending[category] = (monthlySpending[category] ?? 0) + amount;
      } else {
        dailySpending[category] = (dailySpending[category] ?? 0) + amount;
      }
    }
  }

  // 🔥 Baru: History item dengan swipe
  Widget _buildHistoryItemWithSwipe(SpendingHistory spending, int index) {
    return Dismissible(
      key: Key(spending.id), // ✅ Gunakan ID unik
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
      if (direction == DismissDirection.endToStart) {
        // Swipe ke kiri → edit
        _editHistoryItem(spending);
        return false; // Jangan hapus
      }
      return true; // Izinkan delete
    },
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          _deleteHistoryItemBySpending(spending);
        } 
      },
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.blue,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
      child: _buildHistoryItem(spending),
    );
  }

  Widget _buildHistoryItem(SpendingHistory spending) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatDate(spending.date),
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                spending.amount.toStringAsFixed(2),
                style: TextStyle(
                  color: const Color(0xFF2E2E2E),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                spending.category,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildZeroButton(double size) {
    return GestureDetector(
      onTap: () => _addDigit('0'),
      child: Transform.translate(
        offset: const Offset(20, 0),
        child: Container(
          width: size*3 - 20,
          height: 70,
          decoration: BoxDecoration(
            color: const Color(0xFFA0DDCE),
            borderRadius: BorderRadius.circular(35),
          ),
          child: Center(
            child: Text(
              '0',
              style: TextStyle(
                color: const Color(0xFF2E2E2E),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalculatorSection() {
    return SizedBox(
      height: 420, // ✅ Tinggi tetap
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double totalWidth = constraints.maxWidth;
          const double gap = 7.0;
          final double buttonSize = (totalWidth - (3 * gap)) / 4;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                children: [
                  Row(children: [_buildNumberButton('1', buttonSize), SizedBox(width: gap), _buildNumberButton('2', buttonSize), SizedBox(width: gap), _buildNumberButton('3', buttonSize), SizedBox(width: gap), _buildDeleteButton(buttonSize)]),
                  SizedBox(height: 35),
                  Row(children: [_buildNumberButton('4', buttonSize), SizedBox(width: gap), _buildNumberButton('5', buttonSize), SizedBox(width: gap), _buildNumberButton('6', buttonSize)]),
                  SizedBox(height: 35),
                  Row(children: [_buildNumberButton('7', buttonSize), SizedBox(width: gap), _buildNumberButton('8', buttonSize), SizedBox(width: gap), _buildNumberButton('9', buttonSize)]),
                  SizedBox(height: 35),
                  Row(children: [_buildZeroButton(buttonSize)]),
                ],
              ),
              Positioned(
                right: 0,
                top: buttonSize + 10,
                child: _buildEnterButton(buttonSize),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEnterButton(double size) {
    return GestureDetector(
      onTap: _submitAmount,
      child: Transform.translate(
        offset: const Offset(-20, -30),
        child: Container(
          width: size - 40,
          height: size * 2 + 40, // tinggi 3 baris (dengan jarak antarbaris)
          decoration: BoxDecoration(
            color: const Color(0xFFA0DDCE),
            borderRadius: BorderRadius.circular(35),
          ),
          child: const Center(
            child: Icon(
              Icons.keyboard_return,
              color: Color(0xFF2E2E2E),
              size: 32,
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildNumberButton(String number, double size) {
    return GestureDetector(
      onTap: () => _addDigit(number),
      child: Container(
        width: size,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: Text(
            number,
            style: TextStyle(
              color: const Color(0xFF2E2E2E),
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton(double size) {
    return GestureDetector(
      onTap: _deleteDigit,
      child: Container(
        width: size,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: Icon(
            Icons.backspace_outlined,
            color: const Color(0xFF2E2E2E),
            size: 28,
          ),
        ),
      ),
    );
  }

  

  

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}