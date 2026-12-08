class Complaint {
  String customerName;
  String phone;
  String details;
  String status;
  String date;

  Complaint({
    required this.customerName,
    required this.phone,
    required this.details,
    this.status = 'Pending',
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'customerName': customerName,
      'phone': phone,
      'details': details,
      'status': status,
      'date': date,
    };
  }

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      customerName: json['customerName'] ?? '',
      phone: json['phone'] ?? '',
      details: json['details'] ?? '',
      status: json['status'] ?? 'Pending',
      date: json['date'] ?? '',
    );
  }
}