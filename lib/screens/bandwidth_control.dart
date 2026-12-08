
import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class BandwidthControlScreen extends StatefulWidget {
  final Color orange;

  const BandwidthControlScreen({
    super.key,
    required this.orange,
  });

  @override
  State<BandwidthControlScreen> createState() =>
      _BandwidthControlScreenState();
}

class _BandwidthControlScreenState
    extends State<BandwidthControlScreen> {
  List<Map<String, dynamic>> devices = [];
  bool isLoading = true;

  final downloadOptions = [
    'No Limit',
    '128 KB/s',
    '256 KB/s',
    '512 KB/s',
    'Manual',
  ];

  final uploadOptions = [
    'No Limit',
    '32 KB/s',
    '64 KB/s',
    '128 KB/s',
    'Manual',
  ];

  @override
  void initState() {
    super.initState();
    loadDevices();
  }

  Future<void> loadDevices() async {
    final savedDevices =
        await StorageService.loadBandwidthDevices();

    if (!mounted) return;

    setState(() {
      if (savedDevices.isNotEmpty) {
        devices = savedDevices;
      } else {
        devices = [
          {
            'name': 'Computer',
            'ip': '192.168.0.103',
            'download': 'No Limit',
            'upload': 'No Limit',
            'access': true,
          },
          {
            'name': 'iPhone',
            'ip': '192.168.0.102',
            'download': 'No Limit',
            'upload': 'No Limit',
            'access': true,
          },
        ];
      }

      for (int i = 0; i < devices.length; i++) {
        devices[i]['todayDownload'] ??= 1.5 + (i * 0.8);
        devices[i]['todayUpload'] ??= 0.3 + (i * 0.2);
        devices[i]['monthDownload'] ??= 35.0 + (i * 12);
        devices[i]['monthUpload'] ??= 8.0 + (i * 3);
      }

      isLoading = false;
    });

    await saveDevices();
  }

  Future<void> saveDevices() async {
    await StorageService.saveBandwidthDevices(devices);
  }

  double get totalToday {
    return devices.fold(
      0.0,
      (sum, device) =>
          sum + (device['todayDownload'] as num).toDouble() +
          (device['todayUpload'] as num).toDouble(),
    );
  }

  double get totalMonth {
    return monthlyDownload + monthlyUpload;
  }

  double get monthlyDownload {
    return devices.fold(
      0.0,
      (sum, device) =>
          sum + (device['monthDownload'] as num).toDouble(),
    );
  }

  double get monthlyUpload {
    return devices.fold(
      0.0,
      (sum, device) =>
          sum + (device['monthUpload'] as num).toDouble(),
    );
  }

  Future<void> addDevice() async {
  final result = await Navigator.push<Map<String, String>>(
    context,
    MaterialPageRoute(
      builder: (context) => AddDeviceScreen(
        existingIps: devices
            .map((device) => device['ip'].toString())
            .toList(),
        existingNames: devices
            .map((device) => device['name'].toString())
            .toList(),
      ),
    ),
  );

  if (result == null || !mounted) return;

  setState(() {
    devices.add({
      'name': result['name']!,
      'ip': result['ip']!,
      'download': 'No Limit',
      'upload': 'No Limit',
      'access': true,
      'todayDownload': 0.0,
      'todayUpload': 0.0,
      'monthDownload': 0.0,
      'monthUpload': 0.0,
    });
  });

  await saveDevices();
}

  Widget usageCard(String title, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(icon, color: widget.orange, size: 28),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
Future<void> editDevice(int index) async {
  final device = devices[index];

  final result = await Navigator.push<Map<String, String>>(
    context,
    MaterialPageRoute(
      builder: (context) => AddDeviceScreen(
        existingIps: devices
            .asMap()
            .entries
            .where((entry) => entry.key != index)
            .map((entry) => entry.value['ip'].toString())
            .toList(),
        existingNames: devices
            .asMap()
            .entries
            .where((entry) => entry.key != index)
            .map((entry) => entry.value['name'].toString())
            .toList(),
        initialName: device['name'].toString(),
        initialIp: device['ip'].toString(),
        isEditing: true,
      ),
    ),
  );

  if (result == null || !mounted) return;

  setState(() {
    devices[index]['name'] = result['name']!;
    devices[index]['ip'] = result['ip']!;
  });

  await saveDevices();
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bandwidth Control'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Device',
            onPressed: addDevice,
          ),
        ],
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
                        Icons.info_outline,
                        color: widget.orange,
                      ),
                      title: const Text('Demo Mode'),
                      subtitle: const Text(
                        'Usage figures are sample data. Live router connection is not configured.',
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Device Usage Overview',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      usageCard(
                        'Today',
                        '${totalToday.toStringAsFixed(1)} MB',
                        Icons.today,
                      ),
                      usageCard(
                        'This Month',
                        '${totalMonth.toStringAsFixed(1)} MB',
                        Icons.calendar_month,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Monthly Bandwidth Report',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.download,
                              color: Colors.green,
                            ),
                            title: const Text('Total Download'),
                            trailing: Text(
                              '${monthlyDownload.toStringAsFixed(1)} MB',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.upload,
                              color: Colors.blue,
                            ),
                            title: const Text('Total Upload'),
                            trailing: Text(
                              '${monthlyUpload.toStringAsFixed(1)} MB',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Attached Devices (${devices.length})',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...devices.map((device) {
                    final todayDownload =
                        (device['todayDownload'] as num).toDouble();
                    final todayUpload =
                        (device['todayUpload'] as num).toDouble();
                    final monthDownload =
                        (device['monthDownload'] as num).toDouble();
                    final monthUpload =
                        (device['monthUpload'] as num).toDouble();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.devices,
                                  color: widget.orange,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        device['name'] ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(device['ip'] ?? ''),
                                    ],
                                  ),
                                ),
                                Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    IconButton(
      icon: const Icon(Icons.edit, color: Colors.blue),
      tooltip: 'Edit Device',
      onPressed: () => editDevice(devices.indexOf(device)),
    ),
    Switch(
      value: device['access'] ?? true,
      activeThumbColor: widget.orange,
      onChanged: (value) async {
        setState(() {
          device['access'] = value;
        });
        await saveDevices();
      },
    ),
  ],
),
                              ],
                            ),

                            TextButton.icon(
  onPressed: () async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Device?'),
        content: Text(
          'Are you sure you want to delete ${device['name']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() {
        devices.remove(device);
      });
      await saveDevices();
    }
  },
  icon: const Icon(Icons.delete, color: Colors.red),
  
                              label: const Text(
                                'Delete Device',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),

                            const Divider(height: 24),

                            const Text(
                              'Today Usage',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),

                            Text(
                              'Download: ${todayDownload.toStringAsFixed(1)} MB',
                            ),
                            Text(
                              'Upload: ${todayUpload.toStringAsFixed(1)} MB',
                            ),

                            const SizedBox(height: 14),

                            const Text(
                              'Monthly Usage',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),

                            Text(
                              'Download: ${monthDownload.toStringAsFixed(1)} MB',
                            ),
                            Text(
                              'Upload: ${monthUpload.toStringAsFixed(1)} MB',
                            ),

                            const Divider(height: 24),

                            const Text('Download Limit'),
                            const SizedBox(height: 6),

                            DropdownButtonFormField<String>(
                              value: downloadOptions.contains(
                                      device['download'])
                                  ? device['download']
                                  : 'No Limit',
                              isExpanded: true,
                              items: downloadOptions.map((option) {
                                return DropdownMenuItem<String>(
                                  value: option,
                                  child: Text(option),
                                );
                              }).toList(),
                              onChanged: (value) async {
                                if (value == null) return;
                                setState(() {
                                  device['download'] = value;
                                });
                                await saveDevices();
                              },
                            ),

                            const SizedBox(height: 14),

                            const Text('Upload Limit'),
                            const SizedBox(height: 6),

                            DropdownButtonFormField<String>(
                              value: uploadOptions.contains(
                                      device['upload'])
                                  ? device['upload']
                                  : 'No Limit',
                              isExpanded: true,
                              items: uploadOptions.map((option) {
                                return DropdownMenuItem<String>(
                                  value: option,
                                  child: Text(option),
                                );
                              }).toList(),
                              onChanged: (value) async {
                                if (value == null) return;
                                setState(() {
                                  device['upload'] = value;
                                });
                                await saveDevices();
                              },
                            ),

                            const SizedBox(height: 12),

                            Text(
                              'Internet Access: ${device['access'] == true ? 'ON' : 'OFF'}',
                              style: TextStyle(
                                color: device['access'] == true
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}

class AddDeviceScreen extends StatefulWidget {
  final List<String> existingIps;
  final List<String> existingNames;
  final String initialName;
  final String initialIp;
  final bool isEditing;

  const AddDeviceScreen({
    super.key,
    required this.existingIps,
    required this.existingNames,
    this.initialName = '',
    this.initialIp = '',
    this.isEditing = false,
  });

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen> {
  late final TextEditingController nameController;
  late final TextEditingController ipController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialName);
    ipController = TextEditingController(text: widget.initialIp);
  }

  @override
  void dispose() {
    nameController.dispose();
    ipController.dispose();
    super.dispose();
  }

  void saveDevice() {
    final name = nameController.text.trim();
    final ip = ipController.text.trim();

    final validIp =
        RegExp(r'^(\d{1,3}\.){3}\d{1,3}$').hasMatch(ip) &&
        ip.split('.').every(
          (part) =>
              int.parse(part) >= 0 &&
              int.parse(part) <= 255,
        );

    if (name.isEmpty || ip.isEmpty) {
      showMessage('Please enter device name and IP address');
      return;
    }

    if (!validIp) {
      showMessage('Please enter a valid IP address');
      return;
    }

    if (widget.existingIps.any(
      (existingIp) => existingIp.toLowerCase() == ip.toLowerCase(),
    )) {
      showMessage('This IP address is already added');
      return;
    }

    if (widget.existingNames.any(
      (existingName) =>
          existingName.trim().toLowerCase() == name.toLowerCase(),
    )) {
      showMessage('This device name is already added');
      return;
    }

    Navigator.pop(context, {
      'name': name,
      'ip': ip,
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Device' : 'Add New Device'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.devices,
              size: 65,
              color: Colors.deepOrange,
            ),
            const SizedBox(height: 25),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Device Name',
                hintText: 'e.g. Customer Mobile',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.devices),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: ipController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'IP Address',
                hintText: '192.168.0.104',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.network_check),
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: saveDevice,
              icon: const Icon(Icons.save),
              label: Text(
                widget.isEditing ? 'Update Device' : 'Save Device',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
