import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/shared_widgets.dart';

// --- ADMIN VIEW SCREEN (Recreates admin_view.html) ---
class AdminViewScreen extends StatelessWidget {
  const AdminViewScreen({super.key});

  void _runDiagnosis(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("AI System Diagnosis Running... All Systems Operational.")),
    );
  }

  Future<void> _confirmAction(BuildContext context, String action) async {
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
                StatCard(label: 'Contract Balance', value: '14.5 ETH', icon: Icons.account_balance_wallet_outlined, iconBg: const Color(0xFFebf8ff), iconColor: AppTheme.info),
                StatCard(label: 'Transactions', value: '1245', icon: Icons.trending_up, iconBg: const Color(0xFFf0fff4), iconColor: AppTheme.success),
                StatCard(label: 'Gas Usage', value: '450 Gwei', icon: Icons.gas_meter_outlined, iconBg: const Color(0xFFfffaf0), iconColor: const Color(0xFFdd6b20)),
                StatCard(label: 'System Health', value: '99.9%', valueSub: 'Uptime', icon: Icons.settings, iconBg: const Color(0xFFfaf5ff), iconColor: const Color(0xFF805ad5), valueColor: AppTheme.success),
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
                              ActionButton(
                                title: 'Emergency Stop',
                                desc: 'Pause all transactions',
                                icon: Icons.gpp_bad_outlined,
                                iconColor: AppTheme.danger,
                                iconBg: const Color(0xFFfff5f5),
                                onTap: () => _confirmAction(context, 'Emergency Stop'),
                              ),
                              const SizedBox(height: 12),
                              ActionButton(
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
                              AuditLogTable(data: AuthService.auditLogs),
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