import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/shared/widgets/appBottomNavBar/app_bottom_nav_item.dart';

/// Room to leave after the last thing on a page, so it can be scrolled clear
/// of the floating bar. Pages in a [SafeArea], and lists without a padding of
/// their own, already leave it. Nothing in apps with the attached bar.
double floatingNavSpace(BuildContext context) =>
    Brand.featureFloatingNav ? MediaQuery.paddingOf(context).bottom : 0;

/// The tabs in a frosted pill above the bottom edge, with the page passing
/// behind it. A soft grey pill slides to the selected tab.
class FloatingBottomNavBar<T> extends StatelessWidget {
  const FloatingBottomNavBar({
    super.key,
    required this.items,
    required this.onChanged,
    required this.type,
    required this.selectedColor,
  });

  final T type;
  final ValueChanged<T> onChanged;
  final List<AppBottomBarItemModel<T>> items;

  /// Of the selected tab's icon and name. On the dark theme they are white.
  final Color selectedColor;

  static const _radius = BorderRadius.all(Radius.circular(36));
  static const _maxWidth = 460.0;
  static const _inset = 4.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        // As high as the bar, not the page.
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: _radius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.16),
                    blurRadius: 20,
                    // Around the glass, not under it.
                    blurStyle: BlurStyle.outer,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: _radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: _radius,
                      color:
                          isDark
                              ? AppColors.surfaceDark.withValues(alpha: 0.78)
                              : AppColors.surfaceWhite.withValues(alpha: 0.74),
                      border: Border.all(
                        color: Colors.white.withValues(
                          alpha: isDark ? 0.12 : 0.7,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(_inset),
                      child: _buildTabs(isDark),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs(bool isDark) {
    // A tab hidden in this app shows Home, which is first.
    final selected = max(0, items.indexWhere((item) => item.type == type));
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: AlignmentDirectional(
              items.length < 2 ? 0 : 2 * selected / (items.length - 1) - 1,
              0,
            ),
            child: FractionallySizedBox(
              widthFactor: 1 / items.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: _radius,
                  color: (isDark ? Colors.white : Colors.black).withValues(
                    alpha: isDark ? 0.14 : 0.09,
                  ),
                ),
              ),
            ),
          ),
        ),
        Row(
          children: [
            for (final (index, item) in items.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: index == selected,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(item.type),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: AppBottomNavItem<T>(
                        model: item,
                        selectedType: items[selected].type,
                        activeColor: isDark ? Colors.white : selectedColor,
                        inactiveColor:
                            isDark ? AppColors.grey300 : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
