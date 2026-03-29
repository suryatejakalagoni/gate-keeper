import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/guarded_app.dart';
import '../theme/app_theme.dart';
import '../main.dart'; // storageService
import '../widgets/stat_card.dart';

class AppDetailScreen extends StatefulWidget {
  final GuardedApp app;
  const AppDetailScreen({super.key, required this.app});

  @override
  State<AppDetailScreen> createState() => _AppDetailScreenState();
}

class _AppDetailScreenState extends State<AppDetailScreen> {
  late GuardedApp _app;
  bool _isScaling = false;

  @override
  void initState() {
    super.initState();
    _app = widget.app;
  }

  void _onToggle(bool value) async {
    await storageService.setGuardedApp(_app.packageName, value);
    setState(() {
      _isScaling = true;
      _app = _app.copyWith(isEnabled: value);
    });
    await Future.delayed(const Duration(milliseconds: 125));
    if (mounted) setState(() => _isScaling = false);
  }

  void _editMessage() {
    final TextEditingController controller = TextEditingController(text: _app.customMessage);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Custom Reminder', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  maxLines: 3,
                  maxLength: 200,
                  style: const TextStyle(fontFamily: 'Inter', fontSize: 16, color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'e.g., Do you really need to open this?',
                    hintStyle: const TextStyle(color: AppTheme.textSecondary),
                    filled: true,
                    fillColor: AppTheme.surface2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accent2]),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TextButton(
                          onPressed: () async {
                            final msg = controller.text.trim();
                            await storageService.setCustomMessage(_app.packageName, msg);
                            setState(() => _app = _app.copyWith(customMessage: msg));
                            Navigator.pop(context);
                          },
                          child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).animate().slideY(
            begin: 1.0, 
            end: 0, 
            curve: Curves.elasticOut, 
            duration: const Duration(milliseconds: 500)
          ),
        );
      },
    );
  }

  void _resetStats() async {
    await storageService.resetStats(_app.packageName);
    setState(() {
      _app = _app.copyWith(exitCount: 0, continueCount: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final stats = storageService.getAppStats(_app.packageName);
    final int total = _app.exitCount + _app.continueCount;
    final List<String> last7Days = List.generate(7, (index) {
      final date = DateTime.now().subtract(Duration(days: 6 - index));
      return date.toIso8601String().split('T').first;
    });

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  height: 260,
                  decoration: const BoxDecoration(
                    color: AppTheme.surface,
                    border: Border(bottom: BorderSide(color: AppTheme.border)),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.accent.withOpacity(0.15),
                                AppTheme.accent2.withOpacity(0.15),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Hero(
                                tag: 'app_icon_${_app.packageName}',
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: _app.icon != null
                                      ? Image.memory(_app.icon!)
                                      : const Icon(Icons.android, size: 40, color: AppTheme.accent),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(_app.label, style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text(_app.packageName, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Guard this app', style: Theme.of(context).textTheme.titleMedium),
                      AnimatedScale(
                        scale: _isScaling ? 1.15 : 1.0,
                        duration: const Duration(milliseconds: 125),
                        child: GestureDetector(
                          onTap: () => _onToggle(!_app.isEnabled),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: _app.isEnabled ? 120 : 60,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: _app.isEnabled
                                  ? const LinearGradient(colors: [AppTheme.accent, AppTheme.accent2])
                                  : null,
                              color: _app.isEnabled ? null : AppTheme.surface2,
                              border: _app.isEnabled ? null : Border.all(color: AppTheme.border),
                            ),
                            child: Stack(
                              children: [
                                if (_app.isEnabled)
                                  const Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: EdgeInsets.only(left: 16),
                                      child: Text(
                                        'GUARDED',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                AnimatedAlign(
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOutBack,
                                  alignment: _app.isEnabled ? Alignment.centerRight : Alignment.centerLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Reminder Message', style: Theme.of(context).textTheme.titleMedium),
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppTheme.accent),
                        onPressed: _editMessage,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _editMessage,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        (_app.customMessage != null && _app.customMessage!.isNotEmpty)
                            ? _app.customMessage!
                            : 'Tap to add a reminder...',
                        style: TextStyle(
                          color: (_app.customMessage != null && _app.customMessage!.isNotEmpty)
                              ? AppTheme.textPrimary
                              : AppTheme.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  Text('Your Stats', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Resisted',
                          value: _app.exitCount.toString(),
                          baseColor: AppTheme.success,
                          icon: Icons.shield,
                        ).animate().slideY(begin: 0.2).fadeIn(duration: 400.ms),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: StatCard(
                          title: 'Continued',
                          value: _app.continueCount.toString(),
                          baseColor: AppTheme.danger,
                          icon: Icons.arrow_right_alt,
                        ).animate().slideY(begin: 0.2).fadeIn(delay: 100.ms, duration: 400.ms),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  Container(
                    height: 200,
                    padding: const EdgeInsets.only(top: 24, left: 16, right: 16, bottom: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: _buildChart(last7Days, stats.dailyAttempts),
                  ).animate().scaleY(begin: 0.8, alignment: Alignment.bottomCenter).fadeIn(duration: 600.ms),
                  
                  const SizedBox(height: 16),
                  Center(
                    child: Text('$total total attempts', style: Theme.of(context).textTheme.bodySmall),
                  ),
                  
                  const SizedBox(height: 32),
                  Center(
                    child: TextButton(
                      onPressed: _resetStats,
                      child: const Text('Reset stats for this app', style: TextStyle(color: AppTheme.danger)),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(List<String> last7Days, Map<String, int> dailyAttempts) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: dailyAttempts.values.fold<int>(0, (p, c) => p > c ? p : c).toDouble() + 2,
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value >= 0 && value < last7Days.length) {
                  final parts = last7Days[value.toInt()].split('-');
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('${parts[1]}/${parts[2]}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        barGroups: List.generate(last7Days.length, (index) {
          final count = dailyAttempts[last7Days[index]]?.toDouble() ?? 0.0;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: count,
                gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accent2]),
                width: 12,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }),
      ),
      swapAnimationCurve: Curves.easeOut,
      swapAnimationDuration: const Duration(milliseconds: 600),
    );
  }
}