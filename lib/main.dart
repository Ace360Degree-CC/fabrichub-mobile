import 'package:flutter/material.dart';
import 'screens/role_selection_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FabricHubApp());
}

class FabricHubApp extends StatelessWidget {
  const FabricHubApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FabricHub',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6B4EFF)),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF7F7FB),
    ),
    home: const RoleSelectionScreen(),
  );
}
