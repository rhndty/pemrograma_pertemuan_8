import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class AdminService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com'; // Not used for local admins
  static const String fileName = 'admins.json';

  // Get local file path
  static Future<File> getLocalFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }

  // Ensure file exists with default data
  static Future<File> _ensureFileInitialized() async {
    final file = await getLocalFile();
    if (!await file.exists()) {
      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(_defaultAdmins));
    }
    return file;
  }

  static Future<List<dynamic>> _readJsonFile() async {
    final file = await _ensureFileInitialized();
    final contents = await file.readAsString();
    return jsonDecode(contents) as List<dynamic>;
  }

  static Future<void> _writeJsonFile(List<dynamic> admins) async {
    final file = await getLocalFile();
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(admins));
  }

  // GET all admins
  static Future<List<dynamic>> getAdmins() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return await _readJsonFile();
  }

  // GET single admin by id
  static Future<Map<String, dynamic>> getAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final admins = await _readJsonFile();
    final admin = admins.firstWhere((e) => e['id'] == id, orElse: () => null);
    if (admin != null) {
      return Map<String, dynamic>.from(admin);
    }
    throw Exception('Admin dengan ID $id tidak ditemukan');
  }

  // DELETE admin by id
  static Future<bool> deleteAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final admins = await _readJsonFile();
    final index = admins.indexWhere((e) => e['id'] == id);
    if (index == -1) return false;
    admins.removeAt(index);
    await _writeJsonFile(admins);
    return true;
  }

  // Default admin data
  static final List<Map<String, dynamic>> _defaultAdmins = [
    {
      'id': 2096,
      'name': 'Admin One',
      'email': 'admin1@example.com',
      'department': 'IT',
    },
    {
      'id': 2097,
      'name': 'Admin Two',
      'email': 'admin2@example.com',
      'department': 'HR',
    },
  ];
}
