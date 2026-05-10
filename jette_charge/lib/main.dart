import 'package:flutter/material.dart';
import 'package:kakao_map_plugin/kakao_map_plugin.dart';
import 'map_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

AuthRepository.initialize(
  appKey: 'cc901e5d6e186dbca863bb6ff5c835f1',
);

  runApp(const JetteChargeApp());
}

class JetteChargeApp extends StatelessWidget {
  const JetteChargeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JetteCharge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: const MapScreen(),
    );
  }
}