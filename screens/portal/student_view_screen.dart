import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_drawer.dart';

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