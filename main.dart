import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const LpuQueueApp());
}

// --- APP THEME & CONSTANTS ---
class AppTheme {
  // LPU Colors (Mimicking your CSS variables)
  static const Color lpuRed = Color(0xFF800000);
  static const Color lpuDark = Color(0xFF600000);
  static const Color lpuGold = Color(0xFFF7C948);

  static const Color bgLight = Color(0xFFF4F6F9);
  static const Color textMain = Color(0xFF2D3748);
  static const Color textMuted = Color(0xFF718096);
  static const Color success = Color(0xFF48bb78); // Green
  static const Color danger = Color(0xFFf56565); // Red
  static const Color info = Color(0xFF3182ce); // Blue

  static ThemeData get theme => ThemeData(
    primaryColor: lpuRed,
    scaffoldBackgroundColor: bgLight,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(seedColor: lpuRed),
    useMaterial3: true,
  );
}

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

// --- MAIN WIDGET ---
class LpuQueueApp extends StatelessWidget {
  const LpuQueueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LPU Queue',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const SplashScreen(),
      routes: {
        '/home': (context) => const HomePortalScreen(),
        '/student': (context) => const StudentViewScreen(),
        '/cashier': (context) => const CashierViewScreen(),
        '/admin': (context) => const AdminViewScreen(),
      },
    );
  }
}

// --- SPLASH SCREEN ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lpuRed,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.school, size: 60, color: AppTheme.lpuRed),
            ),
            const SizedBox(height: 20),
            const Text('LPU Queue System', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
          ],
        ),
      ),
    );
  }
}

// --- LOGIN SCREEN (Recreates login.html) ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Mock credentials for easy testing of different roles:
  // 888-001 for Cashier, 999-001 for Admin, 2023-1001 for Student
  final _idController = TextEditingController(text: '2019-1-01171');
  final _nameController = TextEditingController(text: 'Ronald Galope');
  bool _isLoading = false;

  void _handleLogin() {
    setState(() => _isLoading = true);

    Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      final id = _idController.text;
      final name = _nameController.text;
      final success = AuthService().login(id, name);

      setState(() => _isLoading = false);

      if (success) {
        // Navigate to the Portal Home Screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePortalScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter valid credentials or register first.')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const RedBackgroundShape(), // Custom clipper background
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                surfaceTintColor: Colors.white,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Welcome\nLPU!', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.lpuRed, fontSize: 32, fontWeight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 8),
                      const Text('Decentralized Cashier & Queue Platform', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 30),
                      CustomInput(controller: _idController, hint: 'Student Number / Admin ID', icon: Icons.badge_outlined),
                      const SizedBox(height: 15),
                      CustomInput(controller: _nameController, hint: 'Full Name', icon: Icons.person_outline),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.lpuRed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 5,
                          ),
                          child: Text(_isLoading ? 'Authenticating...' : 'Login', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterScreen()));
                        },
                        child: const Text('Create a Student Account', style: TextStyle(color: Colors.grey, fontSize: 12, decoration: TextDecoration.underline)),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- REGISTER SCREEN (Recreates register.html) ---
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  void _handleRegister() {
    if (!mounted) return;
    if (_idController.text.isNotEmpty && _nameController.text.isNotEmpty && _emailController.text.isNotEmpty && _passController.text.isNotEmpty) {
      AuthService().register(_idController.text, _nameController.text, _emailController.text, _passController.text);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account Successfully Created! Please Login.')));
      Navigator.pop(context); // Go back to login screen
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in all fields.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const RedBackgroundShape(),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Create\nAccount', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.lpuRed, fontSize: 32, fontWeight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 30),
                      CustomInput(controller: _idController, hint: 'Student Number', keyboardType: TextInputType.number),
                      const SizedBox(height: 15),
                      CustomInput(controller: _nameController, hint: 'Full Name'),
                      const SizedBox(height: 15),
                      CustomInput(controller: _emailController, hint: 'LPU Email Address', keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 15),
                      CustomInput(controller: _passController, hint: 'Password', isPassword: true),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleRegister,
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.lpuRed, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 5),
                          child: const Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Already have an account? Login here', style: TextStyle(color: Colors.grey, fontSize: 12, decoration: TextDecoration.underline))),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- HOME PORTAL SCREEN (Recreates index.html) ---
class HomePortalScreen extends StatelessWidget {
  const HomePortalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/home'),
      appBar: AppBar(
        title: const Text('LPU Queue Portal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.lpuRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Hero Section
              Container(
                width: 80, height: 80,
                // FIX 1: Changed `Colors.black.(0.08)` to `Colors.black.withOpacity(0.08)`
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10)]),
                child: Center(child: Text('L', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppTheme.lpuRed))),
              ),
              const SizedBox(height: 24),
              const Text('Decentralized Queue & Payment', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textMain), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              const Text('Secure, immutable, and efficient transaction processing powered by Polygon Smart Contracts.', style: TextStyle(color: AppTheme.textMuted, fontSize: 14), textAlign: TextAlign.center),
              const SizedBox(height: 40),

              // Cards Grid
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: [
                  _PortalCard(
                    title: 'Student View',
                    description: 'Pay Tuition & Get Ticket',
                    icon: Icons.person_outline,
                    iconColor: AppTheme.lpuRed,
                    bgColor: const Color(0xFFFFf5f5),
                    onTap: () => Navigator.pushNamed(context, '/student'),
                  ),
                  _PortalCard(
                    title: 'Cashier View',
                    description: 'Manage & Verify',
                    icon: Icons.apps,
                    iconColor: const Color(0xFFd69e2e),
                    bgColor: const Color(0xFFfffaf0),
                    onTap: () => Navigator.pushNamed(context, '/cashier'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Superadmin Card (Wide)
              SizedBox(
                width: 460, // Mimic original wide card width
                child: _PortalCard(
                  title: 'Superadmin Portal',
                  description: 'System Monitoring & Audits',
                  icon: Icons.security,
                  iconColor: AppTheme.info,
                  bgColor: const Color(0xFFebf8ff),
                  isWide: true,
                  onTap: () => Navigator.pushNamed(context, '/admin'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- STUDENT VIEW SCREEN (Recreates student_view.html) ---
class StudentViewScreen extends StatefulWidget {
  const StudentViewScreen({super.key});
  @override
  State<StudentViewScreen> createState() => _StudentViewScreenState();
}

class _StudentViewScreenState extends State<StudentViewScreen> {
  bool _isWeb3Connected = false;

  void _connectWallet() {
    if (!_isWeb3Connected) {
      // Replaces the JavaScript wallet connection alert
      showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text("Connect Web3"),
          content: const Text("Connecting to MetaMask (Simulated)..."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                setState(() => _isWeb3Connected = true);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wallet Connected: 0x123...abc')));
              },
              child: const Text("Confirm"),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/student'),
      appBar: AppBar(title: const Text("Student View", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), backgroundColor: AppTheme.lpuRed, iconTheme: const IconThemeData(color: Colors.white)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Queue Card
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 380),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                    Container(height: 6, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFFF416C), Color(0xFFFF4B2B), Color(0xFFF7C948)]), borderRadius: BorderRadius.vertical(top: Radius.circular(16)))),
                    const SizedBox(height: 30),
                    const Text("NOW SERVING", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.grey)),
                    const SizedBox(height: 5),
                    Text("A-${AuthService.currentQueueNumber}", style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w800, color: AppTheme.textMain)),
                    Container(
                      margin: const EdgeInsets.only(bottom: 30, top: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFE6FFFA), borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF38B2AC), shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          const Text("Live Sync", style: TextStyle(color: Color(0xFF2C7A7B), fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Payment Card
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 380),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Tuition Payment", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFEDF2F7), borderRadius: BorderRadius.circular(6)), child: const Text("Sem 1, 2025", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey))),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFEDF2F7)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [Text("Amount Due", style: TextStyle(fontSize: 13, color: Colors.grey)), Text("0.01 ETH", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _connectWallet,
                        icon: const Icon(Icons.wallet, size: 18),
                        label: Text(_isWeb3Connected ? "Pay 0.01 ETH" : "Connect Web3 Wallet"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isWeb3Connected ? AppTheme.lpuRed : Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- CASHIER VIEW SCREEN (Recreates cashier_view.html) ---
class CashierViewScreen extends StatefulWidget {
  const CashierViewScreen({super.key});

  @override
  State<CashierViewScreen> createState() => _CashierViewScreenState();
}

class _CashierViewScreenState extends State<CashierViewScreen> {
  int _currentServingNumber = AuthService.currentQueueNumber;

  void _callNext() {
    setState(() {
      _currentServingNumber++;
      AuthService.currentQueueNumber = _currentServingNumber;
    });
    // Confirmation message replaces HTML alert()
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Smart Contract Call: Serving A-$_currentServingNumber. Transaction Verified.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/cashier'),
      appBar: AppBar(
        title: const Text('Cashier View', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.lpuRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 600;

            return Column(
              children: [
                // Main Grid Layout (Left and Right Panels)
                Flex(
                  direction: isMobile ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // LEFT COLUMN (Serving & Ledger)
                    Expanded(
                      flex: isMobile ? 1 : 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Serving Card
                          Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(40.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Text("Currently Serving", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                                  const SizedBox(height: 10),
                                  Text("A-$_currentServingNumber", style: const TextStyle(fontSize: 96, fontWeight: FontWeight.w800, color: AppTheme.textMain)),
                                  const SizedBox(height: 30),
                                  ElevatedButton.icon(
                                    onPressed: _callNext,
                                    icon: const Icon(Icons.arrow_forward_ios, size: 18),
                                    label: const Text("CALL NEXT", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.lpuGold,
                                      foregroundColor: AppTheme.textMain,
                                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: isMobile ? 20 : 24),

                          // 2. Blockchain Ledger
                          Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _LedgerHeader(),
                                  const SizedBox(height: 20),
                                  _LedgerTable(data: AuthService.queueLedger.reversed.toList()),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isMobile ? 0 : 24, height: isMobile ? 20 : 0),

                    // RIGHT COLUMN (Next in Line)
                    Expanded(
                      flex: isMobile ? 1 : 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _PanelHeader(icon: Icons.people_outline, title: 'Next In Line'),
                          const SizedBox(height: 16),
                          // Display waiting tickets
                          ...AuthService.queueLedger
                              .where((item) => item['status'] == 'WAITING')
                              .map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: _QueueItem(ticket: item['ticket'], id: item['id']),
                          ))
                              .toList(),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// --- ADMIN VIEW SCREEN (Recreates admin_view.html) ---
class AdminViewScreen extends StatelessWidget {
  const AdminViewScreen({super.key});

  void _runDiagnosis(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("AI System Diagnosis Running... All Systems Operational.")),
    );
  }

  Future<void> _confirmAction(BuildContext context, String action) async {
    // Replaces HTML confirm()
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Confirm Action'),
        content: Text('Are you sure you want to execute: "$action"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Execute')),
        ],
      ),
    );

    if (confirmed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Smart Contract Call Initiated: $action")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/admin'),
      appBar: AppBar(
        title: const Text('Superadmin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.lpuRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.security, size: 28, color: AppTheme.info),
                        const SizedBox(width: 10),
                        const Text('Superadmin Overview', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textMain)),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 38.0, top: 4),
                      child: Text('System Health & Smart Contract Audits', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _runDiagnosis(context),
                  icon: const Icon(Icons.psychology_outlined, size: 18),
                  label: const Text('System Diagnosis (AI)', style: TextStyle(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5a67d8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Stats Grid
            GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width > 900 ? 4 : (MediaQuery.of(context).size.width > 600 ? 2 : 1),
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.5,
              children: [
                _StatCard(label: 'Contract Balance', value: '14.5 ETH', icon: Icons.account_balance_wallet_outlined, iconBg: const Color(0xFFebf8ff), iconColor: AppTheme.info),
                _StatCard(label: 'Transactions', value: '1245', icon: Icons.trending_up, iconBg: const Color(0xFFf0fff4), iconColor: AppTheme.success),
                _StatCard(label: 'Gas Usage', value: '450 Gwei', icon: Icons.gas_meter_outlined, iconBg: const Color(0xFFfffaf0), iconColor: const Color(0xFFdd6b20)),
                _StatCard(label: 'System Health', value: '99.9%', valueSub: 'Uptime', icon: Icons.settings, iconBg: const Color(0xFFfaf5ff), iconColor: const Color(0xFF805ad5), valueColor: AppTheme.success),
              ],
            ),
            const SizedBox(height: 30),

            // Bottom Grid (Controls & Logs)
            LayoutBuilder(
              builder: (context, constraints) {
                return Flex(
                  direction: constraints.maxWidth > 900 ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Contract Controls (1/3 or full width)
                    Expanded(
                      flex: constraints.maxWidth > 900 ? 1 : 1,
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Contract Controls', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                              const SizedBox(height: 20),
                              _ActionButton(
                                title: 'Emergency Stop',
                                desc: 'Pause all transactions',
                                icon: Icons.gpp_bad_outlined,
                                iconColor: AppTheme.danger,
                                iconBg: const Color(0xFFfff5f5),
                                onTap: () => _confirmAction(context, 'Emergency Stop'),
                              ),
                              const SizedBox(height: 12),
                              _ActionButton(
                                title: 'Reset Queue',
                                desc: 'Clear daily counter',
                                icon: Icons.cached,
                                iconColor: AppTheme.info,
                                iconBg: const Color(0xFFebf8ff),
                                onTap: () => _confirmAction(context, 'Reset Queue'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: constraints.maxWidth > 900 ? 20 : 0, height: constraints.maxWidth > 900 ? 0 : 20),

                    // Audit Logs (2/3 or full width)
                    Expanded(
                      flex: constraints.maxWidth > 900 ? 2 : 1,
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('System Audit Logs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                              const SizedBox(height: 20),
                              _AuditLogTable(data: AuthService.auditLogs),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}


// -----------------------------------------------------------------------------
// --- SHARED HELPER WIDGETS (Clipper, Inputs, Sidebar, Tables) ---
// -----------------------------------------------------------------------------

// Recreates the red geometric background shape from login/register.html
class RedBackgroundShape extends StatelessWidget {
  const RedBackgroundShape({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: PentagonalClipper(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.65,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFA80000), Color(0xFF600000)],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: DotPatternPainter())),
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Text(
                  'LPU MANILA',
                  style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 40, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PentagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height * 0.8);
    path.lineTo(size.width * 0.5, size.height);
    path.lineTo(0, size.height * 0.8);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.1);
    const double space = 30;
    for (double x = 0; x < size.width; x += space) {
      for (double y = 0; y < size.height; y += space) {
        canvas.drawCircle(Offset(x, y), 2, paint);
      }
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Recreates the custom input fields
class CustomInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool isPassword;
  final TextInputType keyboardType;
  final IconData? icon;

  const CustomInput({super.key, required this.controller, required this.hint, this.isPassword = false, this.keyboardType = TextInputType.text, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: icon != null ? Icon(icon, color: Colors.grey, size: 20) : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ),
    );
  }
}

// --- SIDEBAR / DRAWER (Used on all dashboard views) ---
class AppDrawer extends StatelessWidget {
  final String currentRoute;
  const AppDrawer({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 260,
      backgroundColor: AppTheme.lpuRed,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
            child: const Row(
              children: [
                CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.school, color: AppTheme.lpuRed)),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("LPU Queue", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text("Decentralized", style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                )
              ],
            ),
          ),
          _NavItem(icon: Icons.home_outlined, title: "Home", route: '/home', currentRoute: currentRoute),
          _NavItem(icon: Icons.person_outline, title: "Student View", route: '/student', currentRoute: currentRoute),
          _NavItem(icon: Icons.apps_outlined, title: "Cashier View", route: '/cashier', currentRoute: currentRoute),
          _NavItem(icon: Icons.security, title: "Superadmin", route: '/admin', currentRoute: currentRoute),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;
  final String currentRoute;

  const _NavItem({required this.icon, required this.title, required this.route, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    bool isActive = route == currentRoute;
    return Padding(
      // FIX 2: Added horizontal padding to the ListTile's container
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListTile(
        leading: Icon(icon, color: Colors.white, size: 20),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
        onTap: () {
          Navigator.pop(context); // Close the drawer
          if (!isActive) {
            // Navigating to a named route replaces the current screen
            Navigator.pushReplacementNamed(context, route);
          }
        },
        // FIX 3: Changed `Colors.white.(0.2)` to `Colors.white.withOpacity(0.2)`
        tileColor: isActive ? Colors.white.withOpacity(0.2) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        horizontalTitleGap: 0,
      ),
    );
  }
}

// --- PORTAL HOME HELPERS ---
class _PortalCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;
  final bool isWide;

  const _PortalCard({required this.title, required this.description, required this.icon, required this.iconColor, required this.bgColor, required this.onTap, this.isWide = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isWide ? double.infinity : 220,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: isWide ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Container(
                  width: isWide ? 48 : 60, height: isWide ? 48 : 60,
                  decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
                  child: Icon(icon, size: isWide ? 24 : 30, color: iconColor),
                ),
                if (isWide) const SizedBox(width: 16),
                Flexible(
                  child: Column(
                    crossAxisAlignment: isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                      const SizedBox(height: 4),
                      Text(description, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted), textAlign: isWide ? TextAlign.left : TextAlign.center),
                    ],
                  ),
                ),
                if (isWide) const Spacer(),
                if (isWide) const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFcbd5e0))
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- CASHIER VIEW HELPERS ---
class _LedgerHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Row(
          children: [
            Icon(Icons.insights, size: 20, color: AppTheme.textMain),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Blockchain Ledger', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                Text('Immutable Record of Payments', style: TextStyle(fontSize: 12, color: Color(0xFFa0aec0), fontWeight: FontWeight.w400)),
              ],
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('AI Analysis running...'))),
          icon: const Icon(Icons.memory, size: 14),
          label: const Text('Analyze Queue (AI)'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFe0e7ff),
            foregroundColor: const Color(0xFF4338ca),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        )
      ],
    );
  }
}

class _LedgerTable extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const _LedgerTable({required this.data});

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.0),
        1: FlexColumnWidth(1.2),
        2: FlexColumnWidth(2.0),
        3: FlexColumnWidth(1.0),
      },
      children: [
        // Header Row
        TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
          children: const [
            _TableCell(text: 'TICKET', isHeader: true),
            _TableCell(text: 'STUDENT ID', isHeader: true),
            _TableCell(text: 'PROOF (HASH)', isHeader: true),
            _TableCell(text: 'STATUS', isHeader: true),
          ],
        ),
        // Data Rows
        ...data.map((item) => TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade50, width: 1))),
          children: [
            _TableCell(text: item['ticket'], fontWeight: FontWeight.w600),
            _TableCell(text: item['id']),
            _TableCell(child: _HashLink(hash: item['hash'])),
            _TableCell(child: _StatusBadge(status: item['status'])),
          ],
        )).toList(),
      ],
    );
  }
}

class _TableCell extends StatelessWidget {
  final String? text;
  final Widget? child;
  final bool isHeader;
  final FontWeight fontWeight;
  final double verticalPadding;

  const _TableCell({this.text, this.child, this.isHeader = false, this.fontWeight = FontWeight.w500, this.verticalPadding = 16.0});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isHeader ? 12.0 : verticalPadding, horizontal: 4),
      child: child ?? Text(
        text!,
        style: TextStyle(
          color: isHeader ? AppTheme.textMuted : AppTheme.textMain,
          fontSize: isHeader ? 11 : 14,
          fontWeight: isHeader ? FontWeight.w700 : fontWeight,
          letterSpacing: isHeader ? 0.5 : 0,
        ),
      ),
    );
  }
}

class _HashLink extends StatelessWidget {
  final String hash;
  const _HashLink({required this.hash});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFebf8ff), borderRadius: BorderRadius.circular(6)),
      child: Text(hash, style: const TextStyle(fontFamily: 'monospace', color: AppTheme.info, fontSize: 12, overflow: TextOverflow.ellipsis)),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final bool isServed = status == 'SERVED';
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isServed ? const Color(0xFFf0fff4) : const Color(0xFFfffaf0),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status,
          style: TextStyle(
            color: isServed ? const Color(0xFF38a169) : const Color(0xFFd69e2e),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _PanelHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.textMain),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textMain)),
      ],
    );
  }
}

class _QueueItem extends StatelessWidget {
  final String ticket;
  final String id;
  const _QueueItem({required this.ticket, required this.id});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ticket, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textMain)),
                const SizedBox(height: 4),
                Text(id, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: const Text('WAITING', style: TextStyle(fontSize: 10, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

// --- ADMIN VIEW HELPERS ---
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? valueSub;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color? valueColor;

  const _StatCard({required this.label, required this.value, required this.icon, required this.iconBg, required this.iconColor, this.valueSub, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textMuted, letterSpacing: 0.5)),
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 16, color: iconColor),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: valueColor ?? AppTheme.textMain)),
                if (valueSub != null)
                  Text(valueSub!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.success)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  const _ActionButton({required this.title, required this.desc, required this.icon, required this.iconColor, required this.iconBg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textMain)),
                    Text(desc, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  ],
                ),
              ],
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFFcbd5e0)),
          ],
        ),
      ),
    );
  }
}

class _AuditLogTable extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const _AuditLogTable({required this.data});

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2.0),
        1: FlexColumnWidth(1.5),
        2: FlexColumnWidth(2.0),
        3: FlexColumnWidth(1.5),
      },
      children: [
        // Header Row
        TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
          children: const [
            _TableCell(text: 'ACTION', isHeader: true, verticalPadding: 12),
            _TableCell(text: 'USER', isHeader: true, verticalPadding: 12),
            _TableCell(text: 'TIME', isHeader: true, verticalPadding: 12),
            _TableCell(text: 'STATUS', isHeader: true, verticalPadding: 12),
          ],
        ),
        // Data Rows
        ...data.map((item) => TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade50, width: 1))),
          children: [
            _TableCell(text: item['action'], fontWeight: FontWeight.w600),
            _TableCell(text: item['user']),
            _TableCell(text: item['time']),
            _TableCell(child: _PillBadge(status: item['status'])),
          ],
        )).toList(),
      ],
    );
  }
}

class _PillBadge extends StatelessWidget {
  final String status;
  const _PillBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isSuccess = status == 'Success';
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSuccess ? const Color(0xFFf0fff4) : const Color(0xFFfff5f5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status,
          style: TextStyle(
            color: isSuccess ? const Color(0xFF276749) : const Color(0xFFc53030),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
