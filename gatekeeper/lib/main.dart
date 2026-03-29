import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'services/storage_service.dart';
import 'screens/home_screen.dart';
import 'screens/interstitial_screen.dart';

final StorageService storageService = StorageService();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await storageService.init();
  
  const channel = MethodChannel('com.example.gatekeeper/accessibility');
  String? initialRoute;
  String? guardedPackage;
  
  try {
    final String? launchedPkg = await channel.invokeMethod('getLaunchedPackage');
    if (launchedPkg != null && launchedPkg.isNotEmpty) {
      initialRoute = '/interstitial';
      guardedPackage = launchedPkg;
    }
  } catch (e) {
    // Ignore
  }

  runApp(GateKeeperApp(
    initialRoute: initialRoute,
    guardedPackage: guardedPackage,
  ));

  channel.setMethodCallHandler((call) async {
    if (call.method == 'showInterstitial') {
      final String pkg = call.arguments;
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => InterstitialScreen(packageName: pkg)),
      );
    }
  });
}

class GateKeeperApp extends StatelessWidget {
  final String? initialRoute;
  final String? guardedPackage;
  
  const GateKeeperApp({super.key, this.initialRoute, this.guardedPackage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GateKeeper',
      theme: AppTheme.darkTheme,
      navigatorKey: navigatorKey,
      home: initialRoute == '/interstitial' && guardedPackage != null
          ? InterstitialScreen(packageName: guardedPackage!)
          : const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}