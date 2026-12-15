import 'package:flutter/material.dart';
import 'screens/role_selection_screen.dart';
import 'services/marketplace_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MarketplaceService.instance.init();
  runApp(const FabricHubApp());
}

class FabricHubApp extends StatelessWidget {
  const FabricHubApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'FabricHub',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const RoleSelectionScreen(),
      );
}
