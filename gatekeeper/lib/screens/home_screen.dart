import 'package:flutter/material.dart';
import 'package:device_apps/device_apps.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/guarded_app.dart';
import '../services/app_service.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/app_list_tile.dart';
import 'app_detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AppService _appService = AppService();
  List<GuardedApp> _allApps = [];
  List<GuardedApp> _filteredApps = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  Future<void> _loadApps() async {
    final apps = await _appService.getInstalledApps();
    final guardedList = storageService.getGuardedApps();

    final List<GuardedApp> guardedApps = [];
    for (var app in apps) {
      if (app.packageName == 'com.example.gatekeeper') continue;
      
      final isGuarded = guardedList.contains(app.packageName);
      final stats = storageService.getAppStats(app.packageName);

      guardedApps.add(
        GuardedApp(
          packageName: app.packageName,
          label: app.appName,
          icon: app.icon, // Uint8List
          isEnabled: isGuarded,
          customMessage: storageService.getCustomMessage(app.packageName),
          exitCount: stats.exitCount,
          continueCount: stats.continueCount,
        ),
      );
    }
    
    // sort guarded apps first
    guardedApps.sort((a, b) {
      if (a.isEnabled && !b.isEnabled) return -1;
      if (!a.isEnabled && b.isEnabled) return 1;
      return a.label.compareTo(b.label);
    });

    await Future.delayed(const Duration(milliseconds: 600));

    if (mounted) {
      setState(() {
        _allApps = guardedApps;
        _filteredApps = guardedApps;
        _isLoading = false;
      });
    }
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
      _filteredApps = _allApps
          .where((app) =>
              app.label.toLowerCase().contains(query.toLowerCase()) ||
              app.packageName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _onToggleApp(GuardedApp app, bool isEnabled) async {
    await storageService.setGuardedApp(app.packageName, isEnabled);
    setState(() {
      final index = _allApps.indexWhere((a) => a.packageName == app.packageName);
      if (index != -1) {
        _allApps[index] = _allApps[index].copyWith(isEnabled: isEnabled);
      }
      final filteredIndex = _filteredApps.indexWhere((a) => a.packageName == app.packageName);
      if (filteredIndex != -1) {
        _filteredApps[filteredIndex] = _filteredApps[filteredIndex].copyWith(isEnabled: isEnabled);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final int guardedCount = _allApps.where((a) => a.isEnabled).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.surface2,
        onPressed: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => const SettingsScreen(),
              transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
            ),
          );
        },
        child: const Icon(Icons.settings, color: AppTheme.accent),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.accent.withOpacity(0.2),
                    AppTheme.accent2.withOpacity(0.2),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.shield, color: AppTheme.accent, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GateKeeper', style: Theme.of(context).textTheme.displayLarge),
                      Text('Guard your focus', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accent.withOpacity(0.2),
                          blurRadius: 10,
                        )
                      ],
                    ),
                    child: Text(
                      '$guardedCount apps guarded',
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: _onSearch,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search apps...',
                  hintStyle: const TextStyle(color: AppTheme.textSecondary),
                  prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                  filled: true,
                  fillColor: AppTheme.surface2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            Expanded(
              child: _isLoading
                  ? _buildShimmer()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredApps.length,
                      itemBuilder: (context, index) {
                        final app = _filteredApps[index];
                        return AppListTile(
                          app: app,
                          index: index,
                          onToggle: (val) => _onToggleApp(app, val),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              PageRouteBuilder(
                                transitionDuration: const Duration(milliseconds: 300),
                                pageBuilder: (_, __, ___) => AppDetailScreen(app: app),
                                transitionsBuilder: (_, animation, __, child) {
                                  return FadeTransition(opacity: animation, child: child);
                                },
                              ),
                            );
                            _loadApps(); // refresh on pop
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: AppTheme.surface,
      highlightColor: AppTheme.surface2,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 8,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}