import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/accessibility_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AppAccessibilityService _accessibilityService = AppAccessibilityService();
  bool _bioAuth = false;
  bool _pinLock = false;
  bool _isAccessibilityActive = false;
  bool _isUsageStatsActive = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final acc = await _accessibilityService.isAccessibilityServiceEnabled();
    final usg = await _accessibilityService.hasUsageStatsPermission();
    if (mounted) {
      setState(() {
        _isAccessibilityActive = acc;
        _isUsageStatsActive = usg;
      });
    }
  }

  void _openAccessibility() async {
    await _accessibilityService.openAccessibilitySettings();
    Future.delayed(const Duration(seconds: 1), _checkPermissions);
  }

  void _openUsageStats() async {
    await _accessibilityService.openUsageStatsSettings();
    Future.delayed(const Duration(seconds: 1), _checkPermissions);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontFamily: 'Space Grotesk')),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Security', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            _buildTile(
              icon: Icons.fingerprint,
              color: AppTheme.accent,
              title: 'Biometric Lock',
              subtitle: 'Require fingerprint to open GateKeeper',
              trailing: Switch(
                value: _bioAuth,
                onChanged: (val) => setState(() => _bioAuth = val),
                activeColor: AppTheme.accent,
              ),
            ),
            _buildTile(
              icon: Icons.password,
              color: AppTheme.accent2,
              title: 'PIN Lock',
              subtitle: 'Fallback PIN protection',
              trailing: Switch(
                value: _pinLock,
                onChanged: (val) => setState(() => _pinLock = val),
                activeColor: AppTheme.accent,
              ),
            ),
            
            const SizedBox(height: 32),
            Text('Permissions', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            
            _buildTile(
              icon: Icons.accessibility,
              color: Colors.blue,
              title: 'Accessibility Service',
              subtitle: 'Required to detect when guarded apps are opened.',
              onTap: _openAccessibility,
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (_isAccessibilityActive ? AppTheme.success : AppTheme.danger).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _isAccessibilityActive ? 'Active' : 'Not granted',
                  style: TextStyle(color: _isAccessibilityActive ? AppTheme.success : AppTheme.danger, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            
            _buildTile(
              icon: Icons.bar_chart,
              color: Colors.orange,
              title: 'Usage Stats',
              subtitle: 'Allows the app to display usage information.',
              onTap: _openUsageStats,
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (_isUsageStatsActive ? AppTheme.success : AppTheme.danger).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _isUsageStatsActive ? 'Active' : 'Not granted',
                  style: TextStyle(color: _isUsageStatsActive ? AppTheme.success : AppTheme.danger, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            
            const SizedBox(height: 48),
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.surface),
                    child: const Icon(Icons.shield, color: AppTheme.textSecondary, size: 40),
                  ),
                  const SizedBox(height: 16),
                  const Text('GateKeeper v1.0.0', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Guard your focus', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({required IconData icon, required Color color, required String title, required String subtitle, Widget? trailing, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        trailing: trailing,
      ),
    );
  }
}