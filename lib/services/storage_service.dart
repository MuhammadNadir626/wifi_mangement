
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer.dart';
import '../models/package.dart';
import '../models/complaint.dart';

class StorageService {
  static Future<void> saveBusinessName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('businessName', name);
  }

  static Future<String> loadBusinessName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('businessName') ?? 'ATIF Wifi Network';
  }

  static Future<void> saveCustomers(List<Customer> customers) async {
    final prefs = await SharedPreferences.getInstance();
    final data = customers.map((c) => c.toJson()).toList();
    await prefs.setString('customers', jsonEncode(data));
  }

  static Future<List<Customer>> loadCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString('customers');

    if (savedData == null) return [];

    final List<dynamic> decoded = jsonDecode(savedData);

    return decoded.map((item) {
      return Customer.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  static Future<void> savePackages(
    List<InternetPackage> packages,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final data = packages.map((p) => p.toJson()).toList();
    await prefs.setString('packages', jsonEncode(data));
  }

  static Future<List<InternetPackage>> loadPackages() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString('packages');

    if (savedData == null) return [];

    final List<dynamic> decoded = jsonDecode(savedData);

    return decoded.map((item) {
      return InternetPackage.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  // Save Complaints
  static Future<void> saveComplaints(
    List<Complaint> complaints,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final data = complaints.map((c) => c.toJson()).toList();
    await prefs.setString('complaints', jsonEncode(data));
  }

  // Load Complaints
  static Future<List<Complaint>> loadComplaints() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString('complaints');

    if (savedData == null) return [];

    final List<dynamic> decoded = jsonDecode(savedData);

    return decoded.map((item) {
      return Complaint.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  // Save Bandwidth Devices
  static Future<void> saveBandwidthDevices(
    List<Map<String, dynamic>> devices,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'bandwidthDevices',
      jsonEncode(devices),
    );
  }

  // Load Bandwidth Devices
  static Future<List<Map<String, dynamic>>> loadBandwidthDevices() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString('bandwidthDevices');

    if (savedData == null) return [];

    final List<dynamic> decoded = jsonDecode(savedData);

    return decoded.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  // Save Router Settings
  static Future<void> saveRouterSettings({
    required String name,
    required String ip,
    required String username,
    required String port,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('routerName', name);
    await prefs.setString('routerIp', ip);
    await prefs.setString('routerUsername', username);
    await prefs.setString('routerPort', port);
  }

  // Load Router Settings
  static Future<Map<String, String>> loadRouterSettings() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'name': prefs.getString('routerName') ?? '',
      'ip': prefs.getString('routerIp') ?? '192.168.0.1',
      'username': prefs.getString('routerUsername') ?? 'admin',
      'port': prefs.getString('routerPort') ?? '80',
    };
  }
}
