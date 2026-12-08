import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../models/package.dart';

class CustomersScreen extends StatefulWidget {
  final List<Customer> customers;
  final List<InternetPackage> packages;
  final Color orange;
  final VoidCallback onAddCustomer;
  final VoidCallback onUpdate;
final ValueChanged<Customer> onReceivePayment;
final ValueChanged<Customer> onShowPaymentHistory;
  const CustomersScreen({
    super.key,
    required this.customers,
    required this.packages,
    required this.orange,
    required this.onAddCustomer,
    required this.onUpdate,
    required this.onReceivePayment,
    required this.onShowPaymentHistory,
  });

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String searchQuery = '';
bool isValidPakistaniPhone(String phone) {
  final cleaned = phone.replaceAll(RegExp(r'[\s-]'), '');

  return RegExp(
    r'^(03\d{9}|\+923\d{9}|923\d{9})$',
  ).hasMatch(cleaned);
}

double getRemainingBalance(Customer customer) {
  final now = DateTime.now();

  final paidAmount = customer.paymentHistory.where((payment) {
    final date = DateTime.parse(payment['date'].toString());

    return date.month == now.month && date.year == now.year;
  }).fold<double>(
    0,
    (sum, payment) =>
        sum + (payment['amount'] as num).toDouble(),
  );

  return (customer.fee - paidAmount)
      .clamp(0.0, double.infinity);
}
  void editCustomer(Customer customer) {
    final name = TextEditingController(text: customer.name);
    final phone = TextEditingController(text: customer.phone);
    final address = TextEditingController(text: customer.address);
    final fee = TextEditingController(text: customer.fee.toString());

    InternetPackage? selectedPackage;

    for (final package in widget.packages) {
      if (package.name == customer.packageName &&
          package.speed == customer.packageSpeed) {
        selectedPackage = package;
        break;
      }
    }

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Customer'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                  ),
                ),
                TextField(
                  controller: phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                  ),
                ),
                TextField(
                  controller: address,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                  ),
                ),

                const SizedBox(height: 12),

                DropdownButtonFormField<InternetPackage>(
                  value: selectedPackage,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Select Package',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.packages.map((package) {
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
                        fee.text = package.price.toStringAsFixed(0);
                      }
                    });
                  },
                ),

                TextField(
                  controller: fee,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Monthly Fee',
                  ),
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
                final amount = double.tryParse(fee.text.trim());

                if (name.text.trim().isEmpty ||
    !isValidPakistaniPhone(phone.text) ||
    address.text.trim().isEmpty ||
    amount == null ||
    amount <= 0) {
  ScaffoldMessenger.of(this.context).showSnackBar(
    const SnackBar(
      content: Text(
        'Enter valid name, Pakistani phone, address and fee',
      ),
    ),
  );
  return;
}

                setState(() {
                  customer.name = name.text.trim();
                  customer.phone = phone.text.trim();
                  customer.address = address.text.trim();
                  customer.fee = amount;
                  customer.packageName =
                      selectedPackage?.name ?? '';
                  customer.packageSpeed =
                      selectedPackage?.speed ?? '';
                });

                widget.onUpdate();
                Navigator.pop(dialogContext);

                name.dispose();
                phone.dispose();
                address.dispose();
                fee.dispose();
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void deleteCustomer(Customer customer) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Customer'),
        content: Text('Delete ${customer.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                widget.customers.remove(customer);
              });

              widget.onUpdate();
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredCustomers = widget.customers.where((customer) {
      return customer.name
              .toLowerCase()
              .contains(searchQuery.toLowerCase()) ||
          customer.phone.contains(searchQuery);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (value) {
              setState(() => searchQuery = value);
            },
            decoration: InputDecoration(
              hintText: 'Search customers...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: filteredCustomers.isEmpty
              ? const Center(child: Text('No customers found'))
              : ListView.builder(
                  itemCount: filteredCustomers.length,
                  itemBuilder: (context, index) {
                    final customer = filteredCustomers[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: widget.orange,
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(customer.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(customer.phone),
                            Text(
                              customer.address.isEmpty
                                  ? 'Address: Not added'
                                  : customer.address,
                            ),
                            if (customer.packageName.isNotEmpty)
                              Text('Package: ${customer.packageName}'),
                            if (customer.packageSpeed.isNotEmpty)
                              Text('Speed: ${customer.packageSpeed}'),
                            Text('Joining Date: ${customer.joiningDate}'),
                            Text(
  'Monthly Fee: Rs. ${customer.fee.toStringAsFixed(0)}',
),
Text(
  'Remaining Balance: Rs. ${getRemainingBalance(customer).toStringAsFixed(0)}',
  style: TextStyle(
    color: getRemainingBalance(customer) > 0
        ? Colors.red
        : Colors.green,
    fontWeight: FontWeight.bold,
  ),
),
const SizedBox(height: 8),
ElevatedButton.icon(
  onPressed: () => widget.onReceivePayment(customer),
  icon: const Icon(Icons.payments),
  label: const Text('Receive Payment'),
  style: ElevatedButton.styleFrom(
    backgroundColor: widget.orange,
    foregroundColor: Colors.white,
  ),
),
ElevatedButton.icon(
  onPressed: () => widget.onShowPaymentHistory(customer),
  icon: const Icon(Icons.history),
  label: const Text('Payment History'),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
  ),
),
 ],
  ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              editCustomer(customer);
                            } else if (value == 'delete') {
                              deleteCustomer(customer);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}