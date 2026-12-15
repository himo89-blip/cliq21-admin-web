import 'package:flutter/material.dart';

import 'features/admin_workspace/presentation/admin_workspace_screen.dart';
import 'features/admin_workspace/design/royal_jade_v3.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Cliq21AdminPreviewApp());
}

class Cliq21AdminPreviewApp extends StatelessWidget {
  const Cliq21AdminPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CLIQ21 Admin Dashboard',
      debugShowCheckedModeBanner: false,
      theme: RoyalJadeV3.theme(),
      home: const AdminWorkspaceScreen(),
    );
  }
}
