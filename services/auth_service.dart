import 'dart:async'; // Added since you use Timer in a service, though the mock is simple

// --- MOCK BACKEND SERVICE (Replaces LocalStorage/JS Logic) ---
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final Map<String, String> _userDb = {}; // Mock Registered Users
  Map<String, String> _currentUser = {};

  // Mock data for Cashier Queue and Admin Logs
  static int currentQueueNumber = 102;
  static final List<Map<String, dynamic>> queueLedger = [
    {'ticket': 'A-104', 'id': '2023-1004', 'hash': '0x1d...4E', 'status': 'WAITING'},
    {'ticket': 'A-103', 'id': '2023-1003', 'hash': '0x9c...3D', 'status': 'WAITING'},
    {'ticket': 'A-102', 'id': '2023-1002', 'hash': '0x8b...2C', 'status': 'SERVED'},
    {'ticket': 'A-101', 'id': '2023-1001', 'hash': '0x7a...9F', 'status': 'SERVED'},
  ];
  static final List<Map<String, dynamic>> auditLogs = [
    {'action': 'Contract Deploy', 'user': 'Deployer', 'time': 'Aug 10, 08:00 AM', 'status': 'Success'},
    {'action': 'Fee Update', 'user': 'Superadmin', 'time': 'Sep 01, 09:30 AM', 'status': 'Success'},
    {'action': 'Emergency Stop', 'user': 'System', 'time': 'Sep 15, 02:15 PM', 'status': 'Failed'},
    {'action': 'Withdraw Funds', 'user': 'Superadmin', 'time': 'Oct 05, 04:00 PM', 'status': 'Success'},
  ];

  // Logic to determine role based on mock ID prefix for testing
  String getRole(String id) {
    if (id.startsWith('999')) return 'admin';
    if (id.startsWith('888')) return 'cashier';
    return 'student';
  }

  bool login(String id, String name) {
    // Check against mock registration or allow generic login
    if (_userDb.containsKey(id) || (id.isNotEmpty && name.isNotEmpty)) {
      _currentUser = {'id': id, 'name': name, 'role': getRole(id)};
      return true;
    }
    return false;
  }

  void register(String id, String name, String email, String pass) {
    _userDb[id] = name;
  }

  Map<String, String> get currentUser => _currentUser;
}