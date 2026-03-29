import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/guarded_app.dart';
import '../theme/app_theme.dart';
import '../main.dart'; // storageService

class AppListTile extends StatefulWidget {
  final GuardedApp app;
  final int index;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  const AppListTile({
    super.key,
    required this.app,
    required this.index,
    required this.onTap,
    required this.onToggle,
  });

  @override
  State<AppListTile> createState() => _AppListTileState();
}

class _AppListTileState extends State<AppListTile> with SingleTickerProviderStateMixin {
  late AnimationController _rippleController;
  bool _isScaling = false;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  void _handleToggle(bool value) async {
    if (value) {
      HapticFeedback.lightImpact();
      _rippleController.forward(from: 0);
    }
    setState(() => _isScaling = true);
    widget.onToggle(value);
    await Future.delayed(const Duration(milliseconds: 125));
    if (mounted) setState(() => _isScaling = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _rippleController,
              builder: (context, child) {
                return Opacity(
                  opacity: (1 - _rippleController.value).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.accent.withOpacity(0.2 * _rippleController.value),
                          AppTheme.accent2.withOpacity(0.2 * _rippleController.value),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                );
              },
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Hero(
                      tag: 'app_icon_${widget.app.packageName}',
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppTheme.surface2,
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: widget.app.icon != null
                            ? Image.memory(widget.app.icon!)
                            : const Icon(Icons.android, color: AppTheme.accent),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.app.label,
                            style: Theme.of(context).textTheme.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.app.packageName,
                            style: Theme.of(context).textTheme.labelSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        widget.app.customMessage != null && widget.app.customMessage!.isNotEmpty
                            ? Icons.edit_note
                            : Icons.add_comment_outlined,
                        color: widget.app.customMessage != null && widget.app.customMessage!.isNotEmpty
                            ? AppTheme.accent
                            : AppTheme.textSecondary,
                        size: 20,
                      ),
                      onPressed: () => _showEditMessageSheet(context),
                    ),
                    const SizedBox(width: 4),
                    AnimatedScale(
                      scale: _isScaling ? 1.15 : 1.0,
                      duration: const Duration(milliseconds: 125),
                      child: GestureDetector(
                        onTap: () => _handleToggle(!widget.app.isEnabled),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: widget.app.isEnabled ? 100 : 50,
                          height: 32,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: widget.app.isEnabled
                                ? const LinearGradient(colors: [AppTheme.accent, AppTheme.accent2])
                                : null,
                            color: widget.app.isEnabled ? null : AppTheme.surface2,
                            border: widget.app.isEnabled
                                ? null
                                : Border.all(color: AppTheme.border),
                            boxShadow: widget.app.isEnabled
                                ? [
                                    BoxShadow(
                                      color: AppTheme.accent.withOpacity(0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : [],
                          ),
                          child: Stack(
                            children: [
                              if (widget.app.isEnabled)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 12),
                                    child: const Text(
                                      'GUARDED',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ).animate().fadeIn(duration: const Duration(milliseconds: 200)),
                                  ),
                                ),
                              AnimatedAlign(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOutBack,
                                alignment: widget.app.isEnabled
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.all(2.0),
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                    ),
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
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: widget.index * 30)).slideX(begin: 0.1);
  }

  void _showEditMessageSheet(BuildContext context) {
    final TextEditingController msgController = TextEditingController(text: widget.app.customMessage);
    final TextEditingController exitController = TextEditingController(
      text: storageService.getExitButtonText(widget.app.packageName),
    );
    final TextEditingController continueController = TextEditingController(
      text: storageService.getContinueButtonText(widget.app.packageName),
    );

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
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.edit_note, color: AppTheme.accent),
                      ),
                      const SizedBox(width: 12),
                      Text('Customize Popup', style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Set reminder and button labels for ${widget.app.label}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 24),
                  
                  _buildLabel('REMINDER MESSAGE'),
                  TextField(
                    controller: msgController,
                    maxLines: 2,
                    maxLength: 150,
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 15, color: AppTheme.textPrimary),
                    decoration: _inputDecoration('e.g., Do you really need this right now?'),
                  ),
                  
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('EXIT BUTTON'),
                            TextField(
                              controller: exitController,
                              style: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppTheme.textPrimary),
                              decoration: _inputDecoration('e.g., Not now'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('CONTINUE BUTTON'),
                            TextField(
                              controller: continueController,
                              style: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppTheme.textPrimary),
                              decoration: _inputDecoration('e.g., Open anyway'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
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
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [AppTheme.accent, AppTheme.accent2]),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accent.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextButton(
                            onPressed: () async {
                              final msg = msgController.text.trim();
                              final exitText = exitController.text.trim();
                              final contText = continueController.text.trim();
                              
                              await storageService.setCustomMessage(widget.app.packageName, msg);
                              await storageService.setExitButtonText(widget.app.packageName, exitText);
                              await storageService.setContinueButtonText(widget.app.packageName, contText);
                              
                              if (context.mounted) Navigator.pop(context, true);
                            },
                            child: const Text('Save Changes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ).animate().slideY(
            begin: 1.0, 
            end: 0, 
            curve: Curves.easeOutQuart, 
            duration: const Duration(milliseconds: 400)
          ),
        );
      },
    ).then((value) {
      if (value == true && mounted) {
        setState(() {}); // Refresh local UI state if changes happened
      }
    });
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
      filled: true,
      fillColor: AppTheme.surface2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppTheme.accent, width: 1),
      ),
    );
  }
}