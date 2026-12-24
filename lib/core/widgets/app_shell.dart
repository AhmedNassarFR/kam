import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/biometric_lock_screen.dart';
import '../../l10n/generated/app_localizations.dart';
import '../di/injection.dart';
import '../router/app_router.dart';
import '../services/biometric_service.dart';
import '../theme/app_colors.dart';
import '../theme/text_styles.dart';
import 'app_scaffold.dart';

/// Hosts the three tabs under a floating nav bar and puts the biometric lock
/// in front of them when it is on.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  final BiometricService _biometricService = getIt<BiometricService>();
  late bool _isUnlocked = !_biometricService.isBiometricEnabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final leftApp =
        state == AppLifecycleState.paused || state == AppLifecycleState.hidden;
    if (leftApp && _biometricService.isBiometricEnabled && _isUnlocked) {
      setState(() => _isUnlocked = false);
    }
  }

  int _tabIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith(AppRoutes.reports)) return 1;
    if (location.startsWith(AppRoutes.settings)) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    if (_biometricService.isBiometricEnabled && !_isUnlocked) {
      return BiometricLockScreen(
        onSuccess: () => setState(() => _isUnlocked = true),
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final current = _tabIndex(context);
    final tabs = [
      (AppRoutes.home, l10n.home, Icons.home_outlined, Icons.home_rounded),
      (
        AppRoutes.reports,
        l10n.reports,
        Icons.pie_chart_outline_rounded,
        Icons.pie_chart_rounded,
      ),
      (
        AppRoutes.settings,
        l10n.settings,
        Icons.tune_rounded,
        Icons.tune_rounded,
      ),
    ];

    return AppScaffold(
      extendBody: true,
      body: widget.child,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 12),
        child: Center(
          heightFactor: 1,
          child: _NavBar(
            children: [
              for (var i = 0; i < tabs.length; i++)
                _NavItem(
                  label: tabs[i].$2,
                  icon: i == current ? tabs[i].$4 : tabs[i].$3,
                  isActive: i == current,
                  onTap: () {
                    if (i == current) return;
                    HapticFeedback.selectionClick();
                    context.go(tabs[i].$1);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: ShapeDecoration(
        color: p.bar,
        shape: StadiumBorder(side: BorderSide(color: p.glassBorder)),
        shadows: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final foreground = isActive ? p.bg : p.textSecondary;

    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 48,
          padding: EdgeInsets.symmetric(horizontal: isActive ? 18 : 16),
          decoration: ShapeDecoration(
            color: isActive ? p.textPrimary : Colors.transparent,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: foreground),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: isActive
                    ? Padding(
                        padding: const EdgeInsetsDirectional.only(start: 8),
                        child: ExcludeSemantics(
                          child: Text(
                            label,
                            style: AppTextStyles.labelLarge.copyWith(
                              color: foreground,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
