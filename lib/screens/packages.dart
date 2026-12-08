
import 'package:flutter/material.dart';
import '../models/package.dart';
import '../services/storage_service.dart';

class PackagesScreen extends StatefulWidget {
  final Color orange;

  const PackagesScreen({
    super.key,
    required this.orange,
  });

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  List<InternetPackage> packages = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadPackages();
  }

  Future<void> loadPackages() async {
    final saved = await StorageService.loadPackages();

    if (!mounted) return;

    setState(() {
      packages = saved;
      loading = false;
    });
  }

  Future<void> savePackages() async {
    await StorageService.savePackages(packages);
  }

  void showPackageDialog({InternetPackage? package}) {
    final name = TextEditingController(
      text: package?.name ?? '',
    );
    final speed = TextEditingController(
      text: package?.speed ?? '',
    );
    final price = TextEditingController(
      text: package?.price.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          package == null ? 'Add Package' : 'Edit Package',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Package Name',
                ),
              ),
              TextField(
                controller: speed,
                decoration: const InputDecoration(
                  labelText: 'Speed (e.g. 10 Mbps)',
                ),
              ),
              TextField(
                controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monthly Fee (Rs.)',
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
              speed.dispose();
              price.dispose();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(price.text.trim());

              if (name.text.trim().isEmpty ||
                  speed.text.trim().isEmpty ||
                  amount == null ||
                  amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Enter valid package details'),
                  ),
                );
                return;
              }

              setState(() {
                if (package == null) {
                  packages.add(
                    InternetPackage(
                      name: name.text.trim(),
                      speed: speed.text.trim(),
                      price: amount,
                    ),
                  );
                } else {
                  package.name = name.text.trim();
                  package.speed = speed.text.trim();
                  package.price = amount;
                }
              });

              await savePackages();

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }

              name.dispose();
              speed.dispose();
              price.dispose();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void deletePackage(InternetPackage package) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Package'),
        content: Text('Delete ${package.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                packages.remove(package);
              });

              await savePackages();

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: packages.isEmpty
          ? const Center(
              child: Text('No packages added yet.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: packages.length,
              itemBuilder: (context, index) {
                final package = packages[index];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 7),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          widget.orange.withOpacity(0.12),
                      child: Icon(
                        Icons.wifi,
                        color: widget.orange,
                      ),
                    ),
                    title: Text(
                      package.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${package.speed}  •  Rs. ${package.price.toStringAsFixed(0)}/month',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          showPackageDialog(package: package);
                        } else if (value == 'delete') {
                          deletePackage(package);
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showPackageDialog(),
        backgroundColor: widget.orange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Package'),
      ),
    );
  }
}
