import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String businessName = 'ATIF Wifi Network';

  @override
  void initState() {
    super.initState();
    loadBusinessName();
  }

  Future<void> loadBusinessName() async {
    final savedName = await StorageService.loadBusinessName();

    if (!mounted) return;

    setState(() {
      businessName = savedName;
    });
  }

  void editBusinessName() {
    final controller = TextEditingController(text: businessName);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Business Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Business Name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              controller.dispose();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();

              if (newName.isNotEmpty) {
                await StorageService.saveBusinessName(newName);

                if (!mounted) return;

                setState(() {
                  businessName = newName;
                });
              }

              Navigator.pop(dialogContext);
              controller.dispose();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(
          radius: 40,
          child: Icon(Icons.wifi, size: 40),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'App Settings',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.business),
            title: const Text('Business Name'),
            subtitle: Text(businessName),
            trailing: const Icon(Icons.edit),
            onTap: editBusinessName,
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.currency_exchange),
            title: Text('Currency'),
            subtitle: Text('Pakistani Rupee (Rs.)'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('About App'),
            subtitle: Text('WiFi Management App'),
          ),
        ),
      ],
    );
  }
}