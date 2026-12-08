import 'package:flutter/material.dart';

import '../models/customer.dart';
import '../services/storage_service.dart';
import 'customers.dart';
import 'complaints.dart';
import 'settings.dart';
import 'packages.dart';
import '../models/package.dart';
import '../models/complaint.dart';
import 'bandwidth_control.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int tab = 0;

  final Color orange = const Color(0xFFFF7900);

  final List<Customer> customers = [];
  final List<InternetPackage> packages = [];
  final List<Complaint> complaints = [];

  final TextEditingController searchController =
      TextEditingController();

  Future<void> openPackages() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PackagesScreen(orange: orange),
      ),
    );

    await loadPackages();
  }

  Future<void> loadComplaints() async {
    final loadedComplaints =
        await StorageService.loadComplaints();

    if (!mounted) return;

    setState(() {
      complaints
        ..clear()
        ..addAll(loadedComplaints);
    });
  }

  Future<void> saveCustomers() async {
    await StorageService.saveCustomers(customers);
  }

  Future<void> loadCustomers() async {
    final loadedCustomers =
        await StorageService.loadCustomers();

    if (!mounted) return;

    setState(() {
      customers
        ..clear()
        ..addAll(loadedCustomers);
    });
  }

  Future<void> loadPackages() async {
    final loadedPackages =
        await StorageService.loadPackages();

    if (!mounted) return;

    setState(() {
      packages
        ..clear()
        ..addAll(loadedPackages);
    });
  }

  @override
  void initState() {
    super.initState();
    loadCustomers();
    loadPackages();
    loadComplaints();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Widget card(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  bool isValidPakistaniPhone(String phone) {
    final cleaned = phone.replaceAll(
      RegExp(r'[\s-]'),
      '',
    );

    return RegExp(
      r'^(03\d{9}|\+923\d{9}|923\d{9})$',
    ).hasMatch(cleaned);
  }

  void addCustomer() {
    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();
    final fee = TextEditingController();

    InternetPackage? selectedPackage;

    DateTime joiningDate = DateTime.now();
    DateTime dueDate = DateTime.now().add(
      const Duration(days: 30),
    );

    bool paid = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add New Customer'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Customer Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
                TextField(
                  controller: address,
                  decoration: const InputDecoration(
                    labelText: 'Customer Address',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<InternetPackage>(
                  value: selectedPackage,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Select Internet Package',
                    prefixIcon: Icon(Icons.wifi),
                    border: OutlineInputBorder(),
                  ),
                  hint: const Text('Choose Package'),
                  items: packages.map((package) {
                    return DropdownMenuItem<InternetPackage>(
                      value: package,
                      child: Text(
                        '${package.name} (${package.speed}) - Rs. ${package.price.toStringAsFixed(0)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (package) {
                    setDialogState(() {
                      selectedPackage = package;

                      if (package != null) {
                        fee.text =
                            package.price.toStringAsFixed(0);
                      }
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fee,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Monthly Fee (Rs.)',
                    prefixIcon: Icon(Icons.payments),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Joining Date'),
                  subtitle: Text(
                    '${joiningDate.day}/${joiningDate.month}/${joiningDate.year}',
                  ),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: joiningDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );

                    if (pickedDate != null) {
                      setDialogState(() {
                        joiningDate = pickedDate;
                      });
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.event_available,
                    color: Colors.orange,
                  ),
                  title: const Text('Payment Due Date'),
                  subtitle: Text(
                    '${dueDate.day}/${dueDate.month}/${dueDate.year}',
                  ),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: dueDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );

                    if (pickedDate != null) {
                      setDialogState(() {
                        dueDate = pickedDate;
                      });
                    }
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fee Paid'),
                  value: paid,
                  onChanged: (value) {
                    setDialogState(() {
                      paid = value;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                name.dispose();
                phone.dispose();
                address.dispose();
                fee.dispose();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount =
                    double.tryParse(fee.text.trim());

                if (name.text.trim().isEmpty ||
                    !isValidPakistaniPhone(phone.text) ||
                    address.text.trim().isEmpty ||
                    selectedPackage == null ||
                    amount == null ||
                    amount <= 0) {
                  ScaffoldMessenger.of(this.context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enter valid name, phone, address, package and fee',
                      ),
                    ),
                  );
                  return;
                }

                setState(() {
                  customers.add(
                    Customer(
                      name: name.text.trim(),
                      phone: phone.text.trim(),
                      address: address.text.trim(),
                      fee: amount,
                      packageName: selectedPackage!.name,
                      packageSpeed: selectedPackage!.speed,
                      joiningDate:
                          '${joiningDate.day}/${joiningDate.month}/${joiningDate.year}',
                      dueDate:
                          '${dueDate.day}/${dueDate.month}/${dueDate.year}',
                      paid: paid,
                    ),
                  );
                });

                saveCustomers();
                Navigator.pop(dialogContext);

                name.dispose();
                phone.dispose();
                address.dispose();
                fee.dispose();
              },
              child: const Text('Save Customer'),
            ),
          ],
        ),
      ),
    );
  }

  
void receivePayment(Customer customer) {
  final amountController = TextEditingController(
    text: customer.remainingAmount.toStringAsFixed(0),
  );

  DateTime paymentDate = DateTime.now();

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text('Receive Payment - ${customer.name}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Monthly Fee: Rs. ${customer.fee.toStringAsFixed(0)}',
                ),
                const SizedBox(height: 8),
                Text(
                  'Already Received: Rs. ${customer.monthlyPaidAmount.toStringAsFixed(0)}',
                ),
                const SizedBox(height: 8),
                Text(
                  'Remaining: Rs. ${customer.remainingAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Payment Amount (Rs.)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                OutlinedButton.icon(
                  onPressed: () async {
                    final pickedDate = await showDatePicker(
                      context: dialogContext,
                      initialDate: paymentDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );

                    if (pickedDate != null) {
                      setDialogState(() {
                        paymentDate = pickedDate;
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    'Date: ${paymentDate.day}/${paymentDate.month}/${paymentDate.year}',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  amountController.dispose();
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final amount = double.tryParse(
                    amountController.text.trim(),
                  );

                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      const SnackBar(
                        content: Text('Enter a valid payment amount'),
                      ),
                    );
                    return;
                  }

                  setState(() {
                    customer.paymentHistory.add({
                      'amount': amount,
                      'date': paymentDate.toIso8601String(),
                    });

                    final monthPayments =
                        customer.paymentHistory.where((payment) {
                      final date = DateTime.tryParse(
                        payment['date'].toString(),
                      );

                      return date != null &&
                          date.month == paymentDate.month &&
                          date.year == paymentDate.year;
                    }).fold<double>(
                      0,
                      (sum, payment) =>
                          sum + (payment['amount'] as num).toDouble(),
                    );

                    customer.paid = monthPayments >= customer.fee;
                  });

                  saveCustomers();
                  Navigator.pop(dialogContext);
                  amountController.dispose();
                },
                child: const Text('Save Payment'),
              ),
            ],
          );
        },
      );
    },
  );
}


  void showPaymentHistory(Customer customer) {
    String selectedMonth = 'All';

    final totalReceived =
        customer.paymentHistory.fold<double>(
      0,
      (sum, payment) =>
          sum + (payment['amount'] as num).toDouble(),
    );

    final now = DateTime.now();

    final monthlyReceived =
        customer.paymentHistory.where((payment) {
      final date = DateTime.tryParse(
        payment['date'].toString(),
      );

      return date != null &&
          date.month == now.month &&
          date.year == now.year;
    }).fold<double>(
      0,
      (sum, payment) =>
          sum + (payment['amount'] as num).toDouble(),
    );

    final monthlyRemaining =
        (customer.fee - monthlyReceived)
            .clamp(0.0, double.infinity);

    final months = [
      'All',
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

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, dialogSetState) => AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${customer.name} - History'),
              const SizedBox(height: 6),
              Text(
                'Total Received: Rs. ${totalReceived.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'This Month Received: Rs. ${monthlyReceived.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'This Month Remaining: Rs. ${monthlyRemaining.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<String>(
                  value: selectedMonth,
                  isExpanded: true,
                  items: months.map((month) {
                    return DropdownMenuItem<String>(
                      value: month,
                      child: Text(month),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      dialogSetState(() {
                        selectedMonth = value;
                      });
                    }
                  },
                ),
                if (customer.paymentHistory.isEmpty)
                  const Text(
                    'No payment history available.',
                  )
                else
                  SizedBox(
                    height: 250,
                    child: ListView(
                      shrinkWrap: true,
                      children: customer.paymentHistory
                          .where((payment) {
                        if (selectedMonth == 'All') {
                          return true;
                        }

                        final date = DateTime.tryParse(
                          payment['date'].toString(),
                        );

                        return date != null &&
                            date.month ==
                                months.indexOf(selectedMonth);
                      }).map((payment) {
                        final date = DateTime.tryParse(
                          payment['date'].toString(),
                        );

                        final formattedDate = date == null
                            ? 'Unknown date'
                            : '${date.day}/${date.month}/${date.year}';

                        final amount =
                            (payment['amount'] as num).toDouble();

                        return ListTile(
                          leading: const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                          title: Text(
                            'Rs. ${amount.toStringAsFixed(0)}',
                          ),
                          subtitle: Text(formattedDate),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

Widget paymentsScreen() {
  final now = DateTime.now();

  final totalFees = customers.fold<double>(
    0,
    (sum, c) => sum + c.fee,
  );

  final received = customers.fold<double>(
    0,
    (sum, c) => sum + c.monthlyPaidAmount,
  );

  final pending = customers.fold<double>(
    0,
    (sum, c) => sum + c.remainingAmount,
  );

  final monthlyPayments = customers
      .expand((c) => c.paymentHistory.map((payment) {
            return {
              'name': c.name,
              'amount': payment['amount'],
              'date': payment['date'],
            };
          }))
      .where((payment) {
        final date = DateTime.tryParse(
          payment['date'].toString(),
        );

        return date != null &&
            date.month == now.month &&
            date.year == now.year;
      })
      .toList();

  monthlyPayments.sort((a, b) {
    final dateA = DateTime.tryParse(a['date'].toString());
    final dateB = DateTime.tryParse(b['date'].toString());

    return (dateB ?? DateTime(2000))
        .compareTo(dateA ?? DateTime(2000));
  });

  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      card(
        'Total Monthly Fees',
        'Rs. ${totalFees.toStringAsFixed(0)}',
        Icons.account_balance_wallet,
        Colors.blue,
      ),
      card(
        'Received Payments',
        'Rs. ${received.toStringAsFixed(0)}',
        Icons.check_circle,
        Colors.green,
      ),
      card(
        'Pending Payments',
        'Rs. ${pending.toStringAsFixed(0)}',
        Icons.pending_actions,
        Colors.red,
      ),
      const SizedBox(height: 16),
      Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Monthly Collection Report',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text('Month: ${now.month}/${now.year}'),
              Text(
                'Total Collection: Rs. ${received.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Total Transactions: ${monthlyPayments.length}',
              ),
              const Divider(),
              if (monthlyPayments.isEmpty)
                const Text('No payments this month.'),
              ...monthlyPayments.map((payment) {
                final date = DateTime.parse(
                  payment['date'].toString(),
                );

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(payment['name'].toString()),
                  subtitle: Text(
                    '${date.day}/${date.month}/${date.year}',
                  ),
                  trailing: Text(
                    'Rs. ${(payment['amount'] as num).toStringAsFixed(0)}',
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Text(
        'Customer Payment Status',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      if (customers.isEmpty)
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text('No customers found.'),
        ),
      ...customers.map((c) {
        final status = c.paymentStatus;

        final statusColor = status == 'Paid'
            ? Colors.green
            : status == 'Overdue'
                ? Colors.red
                : Colors.orange;

        return Card(
          child: ListTile(
            title: Text(c.name),
            subtitle: Text(
              'Monthly Fee: Rs. ${c.fee.toStringAsFixed(0)}'
              '\nReceived: Rs. ${c.monthlyPaidAmount.toStringAsFixed(0)}'
              '\nRemaining: Rs. ${c.remainingAmount.toStringAsFixed(0)}'
              '\nDue Date: ${c.dueDate}',
            ),
            isThreeLine: true,
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Icon(Icons.history, size: 18),
              ],
            ),
            onTap: () {
              if (c.paymentHistory.isNotEmpty) {
                showPaymentHistory(c);
              } else {
                receivePayment(c);
              }
            },
          ),
        );
      }),
    ],
  );
}

  Widget dashboardTile({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    String? subtitle,
  }) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black12,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: color.withOpacity(0.12),
                child: Icon(
                  icon,
                  color: color,
                  size: 30,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  
Widget homeDashboard() {
  final paidCount = customers
      .where((c) => c.paymentStatus == 'Paid')
      .length;

  final dueCount = customers
      .where((c) => c.paymentStatus == 'Due')
      .length;

  final overdueCount = customers
      .where((c) => c.paymentStatus == 'Overdue')
      .length;

  return ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFF7900),
              Color(0xFFFF9A36),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: orange.withValues(alpha: 0.22),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 29,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                color: Color(0xFFFF7900),
                size: 34,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, ATIF Admin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'ATIF Wifi Network',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.wifi,
              color: Colors.white,
              size: 32,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      // System status
      Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.green.shade200,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green.shade700,
              size: 23,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'System Online',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Text('Online'),
          ],
        ),
      ),

      const SizedBox(height: 24),

      Row(
        children: [
          const Expanded(
            child: Text(
              'Customer Overview',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '${customers.length} Total',
            style: TextStyle(
              color: orange,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),

      const SizedBox(height: 12),

      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.12,
        children: [
          dashboardTile(
            title: 'Active Customers',
            subtitle: '${customers.length} Customers',
            icon: Icons.wifi,
            color: Colors.green,
            onTap: () => setState(() => tab = 1),
          ),
          dashboardTile(
            title: 'Paid Customers',
            subtitle: '$paidCount Customers',
            icon: Icons.verified,
            color: Colors.teal,
            onTap: () => setState(() => tab = 2),
          ),
          dashboardTile(
            title: 'Due Customers',
            subtitle: '$dueCount Customers',
            icon: Icons.pending_actions,
            color: Colors.orange,
            onTap: () => setState(() => tab = 2),
          ),
          dashboardTile(
            title: 'Overdue Customers',
            subtitle: '$overdueCount Customers',
            icon: Icons.money_off,
            color: Colors.red,
            onTap: () => setState(() => tab = 2),
          ),
          dashboardTile(
            title: 'Complaints',
            subtitle:
                '${complaints.length} Total | ${complaints.where((c) => c.status == 'Pending').length} Pending',
            icon: Icons.support_agent,
            color: Colors.purple,
            onTap: () => setState(() => tab = 3),
          ),
        ],
      ),

      const SizedBox(height: 24),

      const Text(
        'Quick Access',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),

      const SizedBox(height: 12),

      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.12,
        children: [
          dashboardTile(
            title: 'Add New Customer',
            subtitle: 'Register customer',
            icon: Icons.person_add_alt_1,
            color: Colors.orange,
            onTap: addCustomer,
          ),
          dashboardTile(
            title: 'Customers List',
            subtitle: 'View all customers',
            icon: Icons.groups,
            color: Colors.blue,
            onTap: () => setState(() => tab = 1),
          ),
          dashboardTile(
            title: 'Packages',
            subtitle: 'Manage Internet Packages',
            icon: Icons.wifi,
            color: Colors.green,
            onTap: openPackages,
          ),
          dashboardTile(
            title: 'My Profile',
            subtitle: 'Admin settings',
            icon: Icons.manage_accounts,
            color: Colors.indigo,
            onTap: () => setState(() => tab = 4),
          ),
          dashboardTile(
            title: 'My Area',
            subtitle: 'Coming Soon',
            icon: Icons.hub,
            color: Colors.blue,
            onTap: () => showComingSoon('My Area'),
          ),
          dashboardTile(
            title: 'Bandwidth Control',
            subtitle: 'Manage Internet Speed',
            icon: Icons.router,
            color: Colors.teal,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      BandwidthControlScreen(
                    orange: orange,
                  ),
                ),
              );
            },
          ),
          dashboardTile(
            title: 'SMS History',
            subtitle: 'Coming Soon',
            icon: Icons.sms,
            color: Colors.purple,
            onTap: () => showComingSoon('SMS History'),
          ),
          dashboardTile(
            title: 'Logs & History',
            subtitle: 'Payment records',
            icon: Icons.receipt_long,
            color: Colors.blueGrey,
            onTap: () => setState(() => tab = 2),
          ),
        ],
      ),
      const SizedBox(height: 12),
    ],
  );
}


  void showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be added later.'),
      ),
    );
  }

  Widget appDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 28,
              ),
              color: orange,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      color: Color(0xFFFF7900),
                      size: 36,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'ATIF',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Admin',
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            drawerItem(
              Icons.home_outlined,
              'Dashboard',
              0,
            ),
            drawerItem(
              Icons.people_outline,
              'Customers',
              1,
            ),
            drawerItem(
              Icons.payment,
              'Payments',
              2,
            ),
            drawerItem(
              Icons.support_agent,
              'Complaints',
              3,
            ),
            drawerItem(
              Icons.person_outline,
              'My Profile',
              4,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.sms_outlined),
              title: const Text('SMS History'),
              onTap: () {
                Navigator.pop(context);
                showComingSoon('SMS History');
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Logs & History'),
              onTap: () {
                Navigator.pop(context);
                setState(() => tab = 2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Support & Help'),
              onTap: () {
                Navigator.pop(context);
                showComingSoon('Support & Help');
              },
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                setState(() => tab = 4);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget drawerItem(
    IconData icon,
    String title,
    int index,
  ) {
    return ListTile(
      leading: Icon(icon, color: orange),
      title: Text(title),
      selected: tab == index,
      selectedTileColor: orange.withOpacity(0.10),
      onTap: () {
        Navigator.pop(context);
        setState(() => tab = index);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTab = tab;

    return Scaffold(
      drawer: appDrawer(),
      appBar: AppBar(
        backgroundColor: orange,
        foregroundColor: Colors.white,
        elevation: 2,
        title: Text([
          'ATIF Wifi Network',
          'Customers',
          'Payments',
          'Complaints',
          'My Profile',
        ][activeTab]),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              showComingSoon('Notifications');
            },
          ),
        ],
      ),
      body: activeTab == 0
          ? homeDashboard()
          : activeTab == 1
              ? CustomersScreen(
                  customers: customers,
                  packages: packages,
                  orange: orange,
                  onAddCustomer: addCustomer,
                  onUpdate: saveCustomers,
                  onReceivePayment: receivePayment,
                  onShowPaymentHistory: showPaymentHistory,
                )
              : activeTab == 2
                  ? paymentsScreen()
                  : activeTab == 3
                      ? const ComplaintsScreen()
                      : const SettingsScreen(),
      floatingActionButton: activeTab == 1
          ? FloatingActionButton.extended(
              onPressed: addCustomer,
              backgroundColor: orange,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add),
              label: const Text('Add Customer'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (index) {
          setState(() => tab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Customers',
          ),
          NavigationDestination(
            icon: Icon(Icons.payment_outlined),
            selectedIcon: Icon(Icons.payment),
            label: 'Payments',
          ),
          NavigationDestination(
            icon: Icon(Icons.support_agent_outlined),
            selectedIcon: Icon(Icons.support_agent),
            label: 'Complaints',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}