import 'dart:async';
import 'package:talqeen/const/constant.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:talqeen/features/quran/presentation/services/cash_top_bar_data.dart';

import '../../../../generated/l10n.dart';
import '../../../../core/utls/widgets/app_animations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _loadingProgress = 0.0;

  @override
  void initState() {
    super.initState();
    QuranTopBarCache.initialize();
    _initializeFonts();
  }

  void _initializeFonts() async {
    await QcfFontLoader.setupFontsAtStartup(
      onProgress: (double progress) {
        if (mounted) {
          setState(() {
            _loadingProgress = progress;
          });
        }
      },
    );

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    // ✅ مهم جدًا: لو حد عمل navigate فوقنا (مثلاً فتح ملف .talqeen من
    // بره التطبيق → main.dart عمل push لـ kImportLessonRoute)، ما نعملش
    // context.go(kHomeRoute) لأن ده هيمسح الـ import route.
    if (_isCoveredByAnotherRoute()) {
      return;
    }

    context.go(kHomeRoute);
  }

  /// بترجع true لو فيه route تاني فوق الـ splash (مثلاً import lesson).
  bool _isCoveredByAnotherRoute() {
    // 1) ModalRoute: أسهل وأكتر طريقة موثوقة
    try {
      final route = ModalRoute.of(context);
      if (route != null && !route.isCurrent) {
        return true;
      }
    } catch (_) {
      // ignore
    }

    // 2) GoRouter: احتياطي — نشوف آخر location في الـ stack
    try {
      final topPath = GoRouter.of(
        context,
      ).routerDelegate.currentConfiguration.uri.path;

      if (topPath.isNotEmpty && topPath != kSplashRoute && topPath != '/') {
        return true;
      }
    } catch (_) {
      // ignore
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              primaryColor.withValues(alpha: isDark ? 0.15 : 0.08),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 24,
                      ),
                      child: Column(
                        children: [
                          const Spacer(),
                          _buildLogo(primaryColor, isDark),
                          const SizedBox(height: 32),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child:
                                Text(
                                  s.app_name,
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: theme.textTheme.bodyLarge?.color,
                                    letterSpacing: 0.5,
                                  ),
                                ).animateBottomToTop(
                                  delay: const Duration(milliseconds: 400),
                                  duration: const Duration(milliseconds: 800),
                                ),
                          ),
                          const SizedBox(height: 12),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                              ),
                              child:
                                  Text(
                                    s.tagline,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: theme.textTheme.bodyMedium?.color
                                          ?.withValues(alpha: 0.6),
                                    ),
                                  ).animateDelayOnly(
                                    delay: const Duration(milliseconds: 600),
                                  ),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          Text(
                            '${s.preparing_fonts} '
                            '${(_loadingProgress * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.textTheme.bodyMedium?.color
                                  ?.withValues(alpha: 0.7),
                            ),
                          ).animateDelayOnly(
                            delay: const Duration(milliseconds: 500),
                          ),
                          const SizedBox(height: 16),
                          _CustomProgressBar(
                            progress: _loadingProgress,
                            primaryColor: primaryColor,
                            isDark: isDark,
                          ).animateScaleNFadeHorizontal(
                            duration: const Duration(milliseconds: 600),
                            delay: const Duration(milliseconds: 650),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            '${s.version} 1.0.1',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 0.5,
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.4),
                            ),
                          ).animateDelayOnly(
                            delay: const Duration(milliseconds: 800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(Color primaryColor, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: isDark ? 0.15 : 0.08),
            blurRadius: 30,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/play_store_512.png',
          width: 220,
          height: 220,
          fit: BoxFit.cover,
        ),
      ),
    ).animateZoomInStart(duration: const Duration(milliseconds: 900));
  }
}

class _CustomProgressBar extends StatelessWidget {
  final double progress;
  final Color primaryColor;
  final bool isDark;

  const _CustomProgressBar({
    required this.progress,
    required this.primaryColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 4,
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: progress > 0 ? progress : 0.05,
          child: Container(
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(alpha: isDark ? 0.5 : 0.3),
                  blurRadius: 4,
                  spreadRadius: 0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
