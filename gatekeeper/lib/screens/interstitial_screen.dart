import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:device_apps/device_apps.dart';
import '../theme/app_theme.dart';
import '../main.dart'; // for storageService
import '../widgets/gradient_button.dart';
import 'package:flutter_animate/flutter_animate.dart';

class InterstitialScreen extends StatefulWidget {
  final String packageName;
  const InterstitialScreen({super.key, required this.packageName});

  @override
  State<InterstitialScreen> createState() => _InterstitialScreenState();
}

class _InterstitialScreenState extends State<InterstitialScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  ApplicationWithIcon? _appInfo;
  String? _customMessage;
  String _exitText = 'Exit';
  String _contText = 'Continue';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      // Force includeAppIcon: true to get the dynamic icon every time
      final app = await DeviceApps.getApp(widget.packageName, true);
      final msg = storageService.getCustomMessage(widget.packageName);
      final exit = storageService.getExitButtonText(widget.packageName);
      final cont = storageService.getContinueButtonText(widget.packageName);
      
      if (mounted) {
        setState(() {
          if (app != null && app is ApplicationWithIcon) {
            _appInfo = app;
          } else {
            // Handle apps that don't have a valid icon retrieved
            _appInfo = null; 
          }
          _customMessage = msg;
          _exitText = exit;
          _contText = cont;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onExit() async {
    await storageService.recordExit(widget.packageName);
    const channel = MethodChannel('com.example.gatekeeper/accessibility');
    try {
      await channel.invokeMethod('goHome');
    } catch (e) {
      SystemNavigator.pop();
    }
  }

  void _onContinue() async {
    await storageService.recordContinue(widget.packageName);
    const channel = MethodChannel('com.example.gatekeeper/accessibility');
    try {
      await channel.invokeMethod('allowApp', {'packageName': widget.packageName});
    } catch (e) {
      // ignore
    }
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: AppTheme.background);
    }

    final message = (_customMessage != null && _customMessage!.isNotEmpty)
        ? _customMessage!
        : "Do you really need this right now?";

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Glassmorphism background effect
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                color: AppTheme.background.withOpacity(0.85),
              ),
            ),
          ),
          // Subtle particle background
          Positioned.fill(
             child: CustomPaint(
               painter: ParticlePainter(),
             ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  
                  // App Icon & Pulse - Dynamic Center
                  Center(
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            final scale = 1.0 + (_pulseController.value * 0.08);
                            final op = 0.5 + (_pulseController.value * 0.5);
                            return Transform.scale(
                              scale: scale,
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.accent.withOpacity(op * 0.4),
                                      blurRadius: 50 * _pulseController.value + 25,
                                      spreadRadius: 8 * _pulseController.value,
                                    ),
                                  ]
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surface.withOpacity(0.5),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.2),
                                      width: 2,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(50),
                                    child: (_appInfo != null)
                                        ? Image.memory(
                                            _appInfo!.icon,
                                            fit: BoxFit.contain,
                                          )
                                        : const Icon(
                                            Icons.android_rounded,
                                            size: 60,
                                            color: AppTheme.accent,
                                          ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 32),
                        Text(
                          (_appInfo?.appName ?? widget.packageName).toUpperCase(),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Colors.white.withOpacity(0.7),
                            letterSpacing: 4,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack),
                  
                  const Spacer(flex: 2),
                  
                  // Reminder Message
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            color: Colors.white,
                          ),
                        ).animate().fadeIn(delay: 300.ms, duration: 800.ms).slideY(begin: 0.1),
                        const SizedBox(height: 16),
                        Container(
                          width: 40,
                          height: 3,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accent2]),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ).animate().fadeIn(delay: 500.ms).scaleX(begin: 0),
                      ],
                    ),
                  ),
                  
                  const Spacer(flex: 3),
                  
                  // Buttons
                  Column(
                    children: [
                      _buildModernButton(
                        onPressed: _onExit,
                        text: _exitText.toUpperCase(),
                        icon: Icons.close_rounded,
                        isPrimary: true,
                        baseColor: AppTheme.danger,
                      ),
                      const SizedBox(height: 16),
                      _buildModernButton(
                        onPressed: _onContinue,
                        text: _contText.toUpperCase(),
                        icon: Icons.arrow_forward_rounded,
                        isPrimary: false,
                        baseColor: Colors.white24,
                      ),
                    ],
                  ).animate().fadeIn(delay: 400.ms, duration: 600.ms).slideY(begin: 0.1),
                  
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernButton({
    required VoidCallback onPressed,
    required String text,
    required IconData icon,
    required bool isPrimary,
    required Color baseColor,
  }) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: isPrimary 
          ? LinearGradient(
              colors: [baseColor, baseColor.withBlue(100).withRed(255)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
        color: isPrimary ? null : AppTheme.surface.withOpacity(0.5),
        border: isPrimary ? null : Border.all(color: AppTheme.border),
        boxShadow: isPrimary ? [
          BoxShadow(
            color: baseColor.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ] : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            HapticFeedback.mediumImpact();
            onPressed();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.05);
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.3), 2, paint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.2), 3, paint);
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.8), 2.5, paint);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.7), 1.5, paint);
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.6), 2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}