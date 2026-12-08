
class Customer {
  String name;
  String phone;
  String address;
  double fee;
  String joiningDate;
  String dueDate;
  bool paid;
  List<Map<String, dynamic>> paymentHistory;

  String packageName;
  String packageSpeed;

  Customer({
    required this.name,
    required this.phone,
    required this.address,
    required this.fee,
    required this.joiningDate,
    required this.dueDate,
    this.paid = false,
    this.packageName = '',
    this.packageSpeed = '',
    List<Map<String, dynamic>>? paymentHistory,
  }) : paymentHistory = paymentHistory ?? [];

  // Total payments received in the current month
  double get monthlyPaidAmount {
    final now = DateTime.now();
    double total = 0;

    for (final payment in paymentHistory) {
      final date = DateTime.tryParse(
        payment['date']?.toString() ?? '',
      );

      if (date != null &&
          date.year == now.year &&
          date.month == now.month) {
        total += (payment['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    return total;
  }

  // Remaining amount for the current month
  double get remainingAmount {
    return (fee - monthlyPaidAmount).clamp(0, double.infinity);
  }

  // Automatically determine current month's payment status
  String get paymentStatus {
    if (monthlyPaidAmount >= fee) {
      return 'Paid';
    }

    final due = _parseDueDate(dueDate);

    if (due == null) return 'Due';

    final now = DateTime.now();
    final dueDay = due.day.clamp(
      1,
      DateTime(now.year, now.month + 1, 0).day,
    );

    final currentMonthDue = DateTime(
      now.year,
      now.month,
      dueDay,
    );

    final today = DateTime(now.year, now.month, now.day);

    return today.isAfter(currentMonthDue) ? 'Overdue' : 'Due';
  }

  DateTime? _parseDueDate(String date) {
    final isoDate = DateTime.tryParse(date);

    if (isoDate != null) {
      return DateTime(isoDate.year, isoDate.month, isoDate.day);
    }

    final parts = date.split(RegExp(r'[/\-]'));

    if (parts.length == 3) {
      try {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);

        final parsed = DateTime(year, month, day);

        if (parsed.year == year &&
            parsed.month == month &&
            parsed.day == day) {
          return parsed;
        }
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'address': address,
      'fee': fee,
      'joiningDate': joiningDate,
      'dueDate': dueDate,
      'paid': paid,
      'paymentHistory': paymentHistory,
      'packageName': packageName,
      'packageSpeed': packageSpeed,
    };
  }

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      fee: (json['fee'] as num).toDouble(),
      joiningDate: json['joiningDate'] ?? '',
      dueDate: json['dueDate'] ?? '',
      paid: json['paid'] ?? false,
      packageName: json['packageName'] ?? '',
      packageSpeed: json['packageSpeed'] ?? '',
      paymentHistory: List<Map<String, dynamic>>.from(
        (json['paymentHistory'] ?? []).map(
          (item) => Map<String, dynamic>.from(item),
        ),
      ),
    );
  }
}
