
import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../services/storage_service.dart';

class ComplaintsScreen extends StatefulWidget {
  final ValueChanged<List<Complaint>>? onChanged;

  const ComplaintsScreen({
    super.key,
    this.onChanged,
  });

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final Color orange = const Color(0xFFFF7900);
  final List<Complaint> complaints = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadComplaints();
  }

  Future<void> loadComplaints() async {
    final data = await StorageService.loadComplaints();

    if (!mounted) return;

    setState(() {
      complaints
        ..clear()
        ..addAll(data);
      isLoading = false;
    });

    widget.onChanged?.call(List<Complaint>.from(complaints));
  }

  Future<void> saveComplaints() async {
    await StorageService.saveComplaints(complaints);
    widget.onChanged?.call(List<Complaint>.from(complaints));
  }  void showComplaintDialog({Complaint? complaint}) {
    final nameController = TextEditingController(
      text: complaint?.customerName ?? '',
    );
    final phoneController = TextEditingController(
      text: complaint?.phone ?? '',
    );
    final detailsController = TextEditingController(
      text: complaint?.details ?? '',
    );

    String selectedStatus = complaint?.status ?? 'Pending';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                complaint == null ? 'New Complaint' : 'Edit Complaint',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Customer Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: detailsController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Complaint Details',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Complaint Status',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Pending', 'In Progress', 'Resolved']
                          .map((status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedStatus = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty ||
    !RegExp(r'^(03\d{9}|\+923\d{9}|923\d{9})$').hasMatch(
      phoneController.text.replaceAll(RegExp(r'[\s-]'), ''),
    ) ||
    detailsController.text.trim().isEmpty) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Enter valid name, Pakistani phone and complaint details'),
    ),
  );
  return;
}

                    setState(() {
                      if (complaint == null) {
                        complaints.add(
                          Complaint(
                            customerName: nameController.text.trim(),
                            phone: phoneController.text.trim(),
                            details: detailsController.text.trim(),
                            status: selectedStatus,
                            date: DateTime.now().toString().split(' ')[0],
                          ),
                        );
                      } else {
                        complaint.customerName =
                            nameController.text.trim();
                        complaint.phone = phoneController.text.trim();
                        complaint.details =
                            detailsController.text.trim();
                        complaint.status = selectedStatus;
                      }
                    });

                    await saveComplaints();

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteComplaint(Complaint complaint) async {
    setState(() {
      complaints.remove(complaint);
    });

    await saveComplaints();
  }

  Color statusColor(String status) {
    if (status == 'Resolved') return Colors.green;
    if (status == 'In Progress') return Colors.blue;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    final pending = complaints.where((c) => c.status == 'Pending').length;
    final resolved = complaints.where((c) => c.status == 'Resolved').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaint Management'),
        backgroundColor: orange,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _summaryCard(
                          'Total',
                          complaints.length.toString(),
                          Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _summaryCard(
                          'Pending',
                          pending.toString(),
                          Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _summaryCard(
                          'Resolved',
                          resolved.toString(),
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: complaints.isEmpty
                      ? const Center(
                          child: Text('No complaints found'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: complaints.length,
                          itemBuilder: (context, index) {
                            final complaint = complaints[index];

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                title: Text(
                                  complaint.customerName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(complaint.details),
                                    Text('Phone: ${complaint.phone}'),
                                    Text('Date: ${complaint.date}'),
                                    const SizedBox(height: 5),
                                    Text(
                                      complaint.status,
                                      style: TextStyle(
                                        color: statusColor(complaint.status),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                isThreeLine: true,
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      showComplaintDialog(
                                        complaint: complaint,
                                      );
                                    } else if (value == 'delete') {
                                      deleteComplaint(complaint);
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
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showComplaintDialog(),
        backgroundColor: orange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New Complaint'),
      ),
    );
  }

  Widget _summaryCard(String title, String count, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}
