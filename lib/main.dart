import 'package:flutter/material.dart';
import 'home_page.dart';
import 'models.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF2E2E2E),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  int currentSubpage = 1;
  
  // Subpage 1 data
  final TextEditingController currentBalanceController = TextEditingController();
  final TextEditingController targetSavingController = TextEditingController();
  
  // Subpage 3 data
  bool isAutoAllocation = false;
  Map<String, AllocationData> allocations = {};
  List<String> categories = [
    'food',
    'body hygiene',
    'fuel',
    'internet',
    'electricity',
    'skincare',
    'hobby',
    'snack',
    'home',
    'laundry'
  ];
  
  // Subpage 4 data
  DateTime selectedStartDate = DateTime.now();
  DateTime? selectedEndDate;
  DateTime displayedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Logo
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFA0DDCE),
                    border: Border.all(color: const Color(0xFFF5F5F5), width: 3),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.account_balance_wallet,
                      size: 80,
                      color: Color(0xFF2E2E2E),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                // Main Container
                Container(
                  width: 373,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: _buildSubpage(),
                ),
                if (currentSubpage == 4) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: 373,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Tentukan sampai tanggal berapa kamu menabung dengan income yang sebelumnya telah dimasukkan',
                      style: TextStyle(
                        color: const Color(0xFFF5F5F5),
                        fontSize: 15,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubpage() {
    switch (currentSubpage) {
      case 1:
        return _buildSubpage1();
      case 2:
        return _buildSubpage2();
      case 3:
        return _buildSubpage3();
      case 4:
        return _buildSubpage4();
      default:
        return Container();
    }
  }

  Widget _buildSubpage1() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'Hi there, this is Ben, the developer of this app\nplease insert this form first',
            style: TextStyle(
              color: const Color(0xFF2E2E2E),
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          _buildInputField(
            controller: currentBalanceController,
            placeholder: 'Current Balance',
          ),
          const SizedBox(height: 16),
          _buildInputField(
            controller: targetSavingController,
            placeholder: 'Target Saving',
          ),
          const SizedBox(height: 16),
          _buildButton(
            text: 'Allocation',
            onPressed: () {
              if (_validateSubpage1()) {
                setState(() {
                  currentSubpage = 2;
                });
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  bool _validateSubpage1() {
    final currentBalance = double.tryParse(currentBalanceController.text);
    final targetSaving = double.tryParse(targetSavingController.text);
    
    if (currentBalance == null || targetSaving == null) {
      _showError('Please enter valid numbers');
      return false;
    }
    
    if (currentBalance <= targetSaving) {
      _showError('Current balance must be greater than target saving');
      return false;
    }
    
    return true;
  }

  Widget _buildSubpage2() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'Tell me allocation you wanna make',
            style: TextStyle(
              color: const Color(0xFF2E2E2E),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          _buildButton(
            text: 'Auto',
            onPressed: () {
              setState(() {
                isAutoAllocation = true;
                currentSubpage = 4;
              });
            },
          ),
          const SizedBox(height: 16),
          _buildButton(
            text: 'Manual',
            onPressed: () {
              setState(() {
                isAutoAllocation = false;
                currentSubpage = 3;
              });
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSubpage3() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Text(
            'Tell me allocation you wanna make',
            style: TextStyle(
              color: const Color(0xFF2E2E2E),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
            ),
            itemCount: categories.length + 1,
            itemBuilder: (context, index) {
              if (index < categories.length) {
                return _buildCategoryButton(categories[index]);
              } else {
                return _buildAddYoursButton();
              }
            },
          ),
          const SizedBox(height: 30),
          _buildNextButton(
            enabled: allocations.length >= 2,
            onPressed: () {
              if (_validateSubpage3()) {
                setState(() {
                  currentSubpage = 4;
                });
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  bool _validateSubpage3() {
    if (allocations.length < 2) {
      _showError('Please select at least 2 categories');
      return false;
    }
    
    double totalPercentage = 0;
    for (var alloc in allocations.values) {
      totalPercentage += alloc.percentage;
    }
    
    if (totalPercentage > 100) {
      _showError('Total allocation cannot exceed 100%');
      return false;
    }
    
    return true;
  }

  Widget _buildSubpage4() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildCalendarHeader(),
          const SizedBox(height: 20),
          _buildWeekDays(),
          const SizedBox(height: 10),
          _buildCalendarGrid(),
          const SizedBox(height: 30),
          _buildNextButton(
            enabled: selectedEndDate != null,
            onPressed: () {
              if (selectedEndDate != null) {
                _calculateAndSaveData();
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, color: Color(0xFF2E2E2E)),
          onPressed: () {
            setState(() {
              displayedMonth = DateTime(
                displayedMonth.year,
                displayedMonth.month - 1,
              );
            });
          },
        ),
        Text(
          _getMonthName(displayedMonth.month),
          style: TextStyle(
            color: const Color(0xFF2E2E2E),
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right, color: Color(0xFF2E2E2E)),
          onPressed: () {
            setState(() {
              displayedMonth = DateTime(
                displayedMonth.year,
                displayedMonth.month + 1,
              );
            });
          },
        ),
      ],
    );
  }

  Widget _buildWeekDays() {
    const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: days.map((day) {
        return SizedBox(
          width: 42,
          child: Center(
            child: Text(
              day,
              style: TextStyle(
                color: const Color(0xFF2E2E2E),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarGrid() {
    final firstDay = DateTime(displayedMonth.year, displayedMonth.month, 1);
    final lastDay = DateTime(displayedMonth.year, displayedMonth.month + 1, 0);
    final startWeekday = firstDay.weekday % 7;
    
    List<Widget> dayButtons = [];
    
    // Add empty spaces for days before the first day
    for (int i = 0; i < startWeekday; i++) {
      dayButtons.add(SizedBox(width: 42, height: 42));
    }
    
    // Add day buttons
    for (int day = 1; day <= lastDay.day; day++) {
      final date = DateTime(displayedMonth.year, displayedMonth.month, day);
      dayButtons.add(_buildDayButton(date));
    }
    
    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: dayButtons,
    );
  }

  Widget _buildDayButton(DateTime date) {
    final isToday = _isSameDay(date, DateTime.now());
    final isInRange = selectedEndDate != null && 
                      date.isAfter(selectedStartDate.subtract(Duration(days: 1))) &&
                      date.isBefore(selectedEndDate!.add(Duration(days: 1)));
    final isSelected = selectedEndDate != null && _isSameDay(date, selectedEndDate!);
    
    Color bgColor;
    Color textColor;
    
    if (isInRange || isSelected) {
      bgColor = const Color(0xFFA0DDCE);
      textColor = const Color(0xFF2E2E2E);
    } else if (isToday) {
      bgColor = const Color(0xFFA0DDCE);
      textColor = const Color(0xFF2E2E2E);
    } else {
      bgColor = const Color(0xFF2E2E2E);
      textColor = const Color(0xFFF5F5F5);
    }
    
    return GestureDetector(
      onTap: () {
        if (date.isAfter(selectedStartDate.subtract(Duration(days: 1)))) {
          setState(() {
            selectedEndDate = date;
          });
        }
      },
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(21),
        ),
        child: Center(
          child: Text(
            '${date.day}',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String placeholder,
  }) {
    return Container(
      width: 337,
      height: 85,
      decoration: BoxDecoration(
        color: const Color(0xFF2E2E2E),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Center(
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(color: const Color(0xFFF5F5F5)),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(color: const Color(0xFFF5F5F5)),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildButton({required String text, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 337,
        height: 85,
        decoration: BoxDecoration(
          color: const Color(0xFF2E2E2E),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: const Color(0xFFF5F5F5),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryButton(String category) {
    final isSelected = allocations.containsKey(category);
    
    return GestureDetector(
      onTap: () {
        _showAllocationDialog(category, false);
      },
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFA0DDCE) : const Color(0xFF2E2E2E),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              category,
              style: TextStyle(
                color: isSelected ? const Color(0xFF2E2E2E) : const Color(0xFFF5F5F5),
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddYoursButton() {
    return GestureDetector(
      onTap: () {
        _showAddCustomCategoryDialog();
      },
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: const Color(0xFF2E2E2E),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              '+Add Yours',
              style: TextStyle(
                color: const Color(0xFFF5F5F5),
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton({required bool enabled, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: 337,
        height: 85,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFA0DDCE) : const Color(0xFFCCCCCC),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Center(
          child: Text(
            'Next',
            style: TextStyle(
              color: const Color(0xFF2E2E2E),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  void _showAllocationDialog(String category, bool isCustom) {
    final percentageController = TextEditingController();
    bool isMonthly = false;
    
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
                      'Allocation for $category',
                      style: TextStyle(
                        color: const Color(0xFF2E2E2E),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: percentageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Percentage (%)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isMonthly ? 'Monthly' : 'Daily',
                          style: TextStyle(
                            color: const Color(0xFF2E2E2E),
                            fontSize: 16,
                          ),
                        ),
                        Switch(
                          value: isMonthly,
                          onChanged: (value) {
                            setDialogState(() {
                              isMonthly = value;
                            });
                          },
                          activeColor: const Color(0xFFA0DDCE),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Remaining: ${_getRemainingPercentage()}%',
                      style: TextStyle(
                        color: const Color(0xFF2E2E2E),
                        fontSize: 14,
                      ),
                    ),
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
                          onPressed: () {
                            final percentage = double.tryParse(percentageController.text);
                            if (percentage != null) {
                              setState(() {
                                allocations[category] = AllocationData(
                                  percentage: percentage,
                                  isMonthly: isMonthly,
                                );
                              });
                              Navigator.pop(context);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFA0DDCE),
                          ),
                          child: Text('Save', style: TextStyle(color: Color(0xFF2E2E2E))),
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

  void _showAddCustomCategoryDialog() {
    final categoryController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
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
                  'Add Custom Category',
                  style: TextStyle(
                    color: const Color(0xFF2E2E2E),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: categoryController,
                  decoration: InputDecoration(
                    hintText: 'Usage',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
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
                      onPressed: () {
                        if (categoryController.text.isNotEmpty) {
                          setState(() {
                            categories.add(categoryController.text);
                          });
                          Navigator.pop(context);
                          _showAllocationDialog(categoryController.text, true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA0DDCE),
                      ),
                      child: Text('Add', style: TextStyle(color: Color(0xFF2E2E2E))),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  double _getRemainingPercentage() {
    double total = 0;
    for (var alloc in allocations.values) {
      total += alloc.percentage;
    }
    return 100 - total;
  }

  void _calculateAndSaveData() {
    final currentBalance = double.parse(currentBalanceController.text);
    final targetSaving = double.parse(targetSavingController.text);
    final availableBalance = currentBalance - targetSaving;
    
    final days = selectedEndDate!.difference(selectedStartDate).inDays + 1;
    final months = days / 30;
    
    print('=== CALCULATION RESULTS ===');
    print('Current Balance: $currentBalance');
    print('Target Saving: $targetSaving');
    print('Available Balance: $availableBalance');
    print('Days: $days');
    print('Months: ${months.toStringAsFixed(2)}');
    print('');
    
    if (isAutoAllocation) {
      final maxSpendingPerDay = availableBalance / days;
      print('Auto Allocation:');
      print('Max Spending per Day: ${maxSpendingPerDay.toStringAsFixed(2)}');
    } else {
      print('Manual Allocation:');
      allocations.forEach((category, data) {
        if (data.isMonthly) {
          final monthlyAllocation = availableBalance * (data.percentage / 100);
          print('$category (Monthly): ${monthlyAllocation.toStringAsFixed(2)} (${data.percentage}%)');
        } else {
          final dailyAllocation = (availableBalance / days) * (data.percentage / 100);
          print('$category (Daily): ${dailyAllocation.toStringAsFixed(2)} (${data.percentage}%)');
        }
      });
    }
    
    // Navigate ke HomePage
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(
          totalBalance: currentBalance,
          targetSaving: targetSaving,
          allocations: allocations,
          startDate: selectedStartDate,
          endDate: selectedEndDate!,
          isAutoAllocation: isAutoAllocation,
        ),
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

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}
