import 'package:flutter/material.dart';
import '../services/demo_auth_service.dart';
import 'demo_home_screen.dart';
import 'login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void _openDemo(BuildContext context, String role) {
    final user = DemoAuthService.userForRole(role);
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => DemoHomeScreen(user: user),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.local_mall, size: 62, color: Color(0xFF6B4EFF)),
          const SizedBox(height: 10),
          const Text('FabricHub', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const Text('Explore the fabric marketplace', textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 28),
          const Text('Choose how you want to continue',
            textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17)),
          const SizedBox(height: 16),
          _roleCard(context, Icons.shopping_bag_outlined, 'Continue as Customer',
            'Browse fabrics, search products and send enquiries.', () => _openDemo(context, 'customer')),
          _roleCard(context, Icons.factory_outlined, 'Continue as Manufacturer',
            'Create listings, edit products and manage enquiries.', () => _openDemo(context, 'manufacturer')),
          _roleCard(context, Icons.admin_panel_settings_outlined, 'Continue as Admin',
            'Review submissions and approve or reject products.', () => _openDemo(context, 'admin')),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
            icon: const Icon(Icons.lock_outline), label: const Padding(
              padding: EdgeInsets.all(13), child: Text('Normal Login — Laravel API')),
          ),
          const SizedBox(height: 12),
          const Text('Demo mode uses local sample data. Changes are not saved to your Laravel database.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12)),
        ]),
      ),
    ))),
  );

  Widget _roleCard(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) =>
    Card(margin: const EdgeInsets.only(bottom: 10), child: InkWell(
      borderRadius: BorderRadius.circular(12), onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(15), child: Row(children: [
        CircleAvatar(backgroundColor: const Color(0xFFECE8FF), child: Icon(icon, color: const Color(0xFF6B4EFF))),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ])),
        const Icon(Icons.arrow_forward_ios, size: 16),
      ])),
    ));
}
