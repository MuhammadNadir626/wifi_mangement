
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/storage_service.dart';

class MikrotikScreen extends StatefulWidget {
  final Color orange;

  const MikrotikScreen({
    super.key,
    required this.orange,
  });

  @override
  State<MikrotikScreen> createState() => _MikrotikScreenState();
}

class _MikrotikScreenState extends State<MikrotikScreen> {
  final routerNameController = TextEditingController();
  final ipController = TextEditingController(text: '192.168.0.1');
  final usernameController = TextEditingController(text: 'admin');
  final passwordController = TextEditingController();
  final portController = TextEditingController(text: '80');

  static const secureStorage = FlutterSecureStorage();

  bool isConnected = false;
  bool hidePassword = true;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadRouterSettings();
  }

  Future<void> loadRouterSettings() async {
    final settings = await StorageService.loadRouterSettings();
    final password = await secureStorage.read(key: 'routerPassword');

    if (!mounted) return;

    setState(() {
      routerNameController.text = settings['name'] ?? '';
      ipController.text = settings['ip'] ?? '192.168.0.1';
      usernameController.text = settings['username'] ?? 'admin';
      portController.text = settings['port'] ?? '80';
      passwordController.text = password ?? '';
      isLoading = false;
    });
  }

  Future<void> saveRouterSettings() async {
    if (routerNameController.text.trim().isEmpty ||
        ipController.text.trim().isEmpty ||
        portController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields')),
      );
      return;
    }

    try {
      await StorageService.saveRouterSettings(
        name: routerNameController.text.trim(),
        ip: ipController.text.trim(),
        username: usernameController.text.trim(),
        port: portController.text.trim(),
      );

      await secureStorage.write(
        key: 'routerPassword',
        value: passwordController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Router settings saved successfully')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save settings: $e')),
      );
    }
  }

   void checkConnection() {
  final ip = ipController.text.trim();
  final port = portController.text.trim();
final ipPattern = RegExp(
  r'^(\d{1,3}\.){3}\d{1,3}$',
);

if (!ipPattern.hasMatch(ip)) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Please enter a valid Router IP address'),
    ),
  );
  return;
}

final portNumber = int.tryParse(port);

if (portNumber == null || portNumber < 1 || portNumber > 65535) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Port must be between 1 and 65535'),
    ),
  );
  return;
}
  if (ip.isEmpty || port.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please enter Router IP and Port'),
      ),
    );
    return;
  }

  setState(() {
    isConnected = false;
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Settings entered. Live router connection is not configured yet.',
      ),
    ),
  );
}

  @override
  void dispose() {
    routerNameController.dispose();
    ipController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    portController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Router Management'),
        backgroundColor: widget.orange,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.router,
                        color: widget.orange,
                        size: 35,
                      ),
                      title: const Text(
                        'Router Connection',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        isConnected ? 'Connected' : 'Not Connected',
                        style: TextStyle(
                          color: isConnected ? Colors.green : Colors.red,
                        ),
                      ),
                      trailing: Icon(
                        isConnected ? Icons.check_circle : Icons.cancel,
                        color: isConnected ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Router Details',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: routerNameController,
                    decoration: const InputDecoration(
                      labelText: 'Router Name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.router),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: ipController,
                    decoration: const InputDecoration(
                      labelText: 'Router IP Address',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.language),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          hidePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            hidePassword = !hidePassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: portController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.settings_ethernet),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: saveRouterSettings,
                      icon: const Icon(Icons.save),
                      label: const Text('Save Router Settings'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: checkConnection,
                      icon: const Icon(Icons.wifi),
                      label: const Text('Test Connection'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: widget.orange,
                        padding: const EdgeInsets.all(15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Live router connection will be configured in the next step.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
    );
  }
}
