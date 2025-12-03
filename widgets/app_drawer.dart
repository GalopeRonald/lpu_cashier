import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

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
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListTile(
        leading: Icon(icon, color: Colors.white, size: 20),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
        onTap: () {
          Navigator.pop(context); // Close the drawer
          if (!isActive) {
            Navigator.pushReplacementNamed(context, route);
          }
        },
        tileColor: isActive ? Colors.white.withOpacity(0.2) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        horizontalTitleGap: 0,
      ),
    );
  }
}