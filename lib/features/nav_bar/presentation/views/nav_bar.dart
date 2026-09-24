import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../const/resource.dart';
import '../../../../core/utls/widgets/app_animations.dart';

class NavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const NavBar({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    final icons = [
      R.assetsImagesSvgHeartSvg,
      R.assetsImagesSvgHomeSvg,
      R.assetsImagesSvgSettingSvg,
    ];

    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 700;

            final double navWidth = isDesktop
                ? 320
                : (constraints.maxWidth - 64).clamp(260.0, 420.0);

            final double navHeight = isDesktop ? 64 : 60;

            return Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: navWidth,
                ),
                child: Container(
                  height: navHeight,
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 18 : 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .cardColor
                        .withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(
                      isDesktop ? 20 : 24,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).brightness ==
                            Brightness.dark
                            ? Colors.black.withValues(alpha: 0.3)
                            : Colors.black.withValues(alpha: 0.05),
                        offset: const Offset(0, 4),
                        blurRadius: 4,
                      ),
                      BoxShadow(
                        color: Theme.of(context).brightness ==
                            Brightness.dark
                            ? Colors.black.withValues(alpha: 0.4)
                            : Colors.black.withValues(alpha: 0.1),
                        offset: const Offset(0, 15),
                        blurRadius: 25,
                        spreadRadius: -5,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      icons.length,
                          (index) {
                        final isActive = currentIndex == index;

                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              navigationShell.goBranch(
                                index,
                                initialLocation:
                                index == navigationShell.currentIndex,
                              );
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration:
                                  const Duration(milliseconds: 350),
                                  curve: Curves.easeOut,
                                  height: 4,
                                  width: isActive ? 20 : 0,
                                  margin: const EdgeInsets.only(bottom: 6),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                    BorderRadius.circular(2),
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondary,
                                  ),
                                ),
                                isActive
                                    ? _buildSvgIcon(
                                  context,
                                  icons[index],
                                  true,
                                ).animateSlideTopToNormal(
                                  duration: const Duration(
                                    milliseconds: 350,
                                  ),
                                )
                                    : _buildSvgIcon(
                                  context,
                                  icons[index],
                                  false,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSvgIcon(
      BuildContext context,
      String iconPath,
      bool isActive,
      ) {
    final theme = Theme.of(context);

    const EdgeInsetsGeometry? padding = null;
    return SvgPicture.asset(
      iconPath,
      height: 25,
      width: 30,
      colorFilter: ColorFilter.mode(
        isActive
            ? theme.colorScheme.secondary
            : theme.brightness == Brightness.dark
            ? Colors.white
            : Colors.black,
        BlendMode.srcIn,
      ),
    );
  }
}