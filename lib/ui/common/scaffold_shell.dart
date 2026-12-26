/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'dart:ui';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mindful/config/app_constants.dart';
import 'package:mindful/config/navigation/app_routes.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/core/extensions/ext_num.dart';
import 'package:mindful/ui/common/styled_text.dart';
import 'package:mindful/ui/controllers/tab_controller_provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

@immutable
class NavbarItem {
  final IconData icon;
  final IconData filledIcon;
  final String? titleText;
  final Widget Function(double collapsingPercentage)? titleBuilder;
  final Widget? fab;
  final Widget sliverBody;
  final Widget? appBarBg;
  final List<Widget>? actions;

  const NavbarItem({
    required this.icon,
    required this.filledIcon,
    required this.sliverBody,
    this.titleText,
    this.titleBuilder,
    this.fab,
    this.appBarBg,
    this.actions,
  }) : assert(titleText != null || titleBuilder != null,
            "Title and TitleBuilder both can't be null, Specify at least one of them");
}

/// Global Scaffold navigation bar and tab bar used throughout the app for consistent ui/ux
class ScaffoldShell extends StatefulWidget {
  const ScaffoldShell({
    super.key,
    this.initialTab,
    this.canGoBack = true,
    this.appBarExpandedHeight = 200,
    this.bodyPadding = const EdgeInsets.symmetric(horizontal: 12),
    required this.items,
  });

  final int? initialTab;
  final bool canGoBack;
  final double appBarExpandedHeight;
  final EdgeInsets bodyPadding;
  final List<NavbarItem> items;

  @override
  State<ScaffoldShell> createState() => _ScaffoldShellState();
}

class _ScaffoldShellState extends State<ScaffoldShell>
    with SingleTickerProviderStateMixin {
  final _isBottomNavVisible = ValueNotifier<bool>(true);
  final _appBarScrollOffSet = ValueNotifier<double>(0);
  late final TabController _tabController;

  late final bool _haveMultiTabs = widget.items.length > 1;
  int _selectedTabIndex = 0;
  double _wholeScreenScrollOffSet = 0;

  @override
  void initState() {
    super.initState();

    /// Resolve initial tab index
    _selectedTabIndex = (widget.initialTab ?? 0) % widget.items.length;

    /// Handle tab controller
    _tabController = TabController(
      length: widget.items.length,
      initialIndex: _selectedTabIndex,
      vsync: this,
    );

    _tabController.addListener(() {
      if (mounted && _selectedTabIndex != _tabController.index) {
        setState(() {
          _selectedTabIndex = _tabController.index;
          _isBottomNavVisible.value = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _appBarScrollOffSet.dispose();
    _isBottomNavVisible.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Edge-to-edge Android can put system controls at the bottom or on
    // either side. The glass bar has no built-in insets. Keep the floating
    // button, tabs and scroll viewport in the same safe rectangle.
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(top: false, child: _buildScaffold()),
    );
  }

  Widget _buildScaffold() {
    return Scaffold(
      floatingActionButton:
          widget.items[_selectedTabIndex].fab ?? const SizedBox.shrink(),
      floatingActionButtonAnimator: FloatingActionButtonAnimator.scaling,
      extendBody: true,
      extendBodyBehindAppBar: true,
      bottomNavigationBar: _haveMultiTabs ? _bottomNavBar() : null,
      body: TabBarView(
        controller: _tabController,
        physics: const BouncingScrollPhysics(),
        children: List.generate(
          widget.items.length,
          (i) => NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (i == _selectedTabIndex &&
                  notification.metrics.axis == Axis.vertical &&
                  notification is ScrollUpdateNotification) {
                /// Add app bar offset if current scroll offset is from body
                final currentOffset = notification.metrics.pixels +
                    (notification.depth == 1 ? _appBarScrollOffSet.value : 0);

                /// Show/Hide bottom bar
                if (currentOffset >= widget.appBarExpandedHeight &&
                    (currentOffset >= _wholeScreenScrollOffSet + 1)) {
                  _isBottomNavVisible.value = false;
                } else if (currentOffset <= _wholeScreenScrollOffSet - 1) {
                  _isBottomNavVisible.value = true;
                }

                /// Cache offset for whole screen
                _wholeScreenScrollOffSet = currentOffset;

                /// Cache offset for just the app bar only
                if (notification.depth == 0) {
                  _appBarScrollOffSet.value = currentOffset;
                }
              }
              return false;
            },
            child: NestedScrollView(
              physics: const BouncingScrollPhysics(),
              headerSliverBuilder: (_, innerBoxIsScrolled) =>
                  [_sliverAppBar(i, innerBoxIsScrolled)],
              body: TabControllerProvider(
                controller: _tabController,
                child: Padding(
                  padding: widget.bodyPadding,
                  child: widget.items[i].sliverBody,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sliverAppBar(
    int tabIndex,
    bool innerBoxIsScrolled,
  ) {
    final navItem = widget.items[tabIndex];
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _appBarScrollOffSet,
      builder: (context, constraints) {
        // Calculate the scroll percentage
        final percentage = (_appBarScrollOffSet.value /
                (widget.appBarExpandedHeight - kToolbarHeight))
            .clamp(0.0, 1.0);

        // Interpolate the translucent glass tint for the collapsed AppBar
        final appBarColor = Color.lerp(
          cs.surface.withValues(alpha: 0.0),
          (isDark ? cs.surfaceContainerHigh : cs.surfaceContainerLowest)
              .withValues(alpha: 0.78),
          percentage,
        );

        // Interpolate start padding for the AppBar's title to clear back button
        final startPadding = widget.canGoBack ? 48 * percentage : 0.0;

        return SliverAppBar(
          expandedHeight: widget.appBarExpandedHeight,
          collapsedHeight: kToolbarHeight,
          pinned: !_haveMultiTabs,
          stretch: true,
          primary: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: _haveMultiTabs ? cs.surface : appBarColor,
          surfaceTintColor: Colors.transparent,
          automaticallyImplyLeading: false,
          actions: [
            ...navItem.actions ?? [],
            (isRtl ? widget.bodyPadding.left : widget.bodyPadding.right).hBox,
          ],
          leading: widget.canGoBack
              ? Center(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: widget.bodyPadding.left / 2,
                    ),
                    child: GlassIconButton(
                      useOwnLayer: true,
                      size: 40,
                      iconSize: 20,
                      iconColor: cs.onSurface,
                      icon: const Icon(FluentIcons.chevron_left_24_filled),
                      onPressed: () =>
                          context.popOrPushReplace(AppRoutes.homePath),
                    ),
                  ),
                )
              : null,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              enabled: !_haveMultiTabs && percentage > 0,
              filter: ImageFilter.blur(
                sigmaX: _haveMultiTabs ? 0 : 12 * percentage,
                sigmaY: _haveMultiTabs ? 0 : 12 * percentage,
              ),
              child: FlexibleSpaceBar(
                expandedTitleScale: 1.7,
                background: innerBoxIsScrolled ? null : navItem.appBarBg,
                collapseMode: CollapseMode.parallax,
                titlePadding: EdgeInsetsDirectional.only(
                  bottom: 13,
                  start: widget.bodyPadding.left + startPadding,
                  end: widget.bodyPadding.right,
                ),
                title: navItem.titleBuilder?.call(1 - percentage) ??
                    AppBarTitle(titleText: navItem.titleText!),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _bottomNavBar() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ValueListenableBuilder<bool>(
      valueListenable: _isBottomNavVisible,
      builder: (context, isVisible, child) => IgnorePointer(
        ignoring: !isVisible,
        child: AnimatedSlide(
          offset: isVisible ? Offset.zero : const Offset(0, 1.35),
          duration: reduceMotion ? Duration.zero : 320.ms,
          curve: isVisible ? Curves.easeOutCubic : Curves.easeInCubic,
          child: AnimatedOpacity(
            opacity: isVisible ? 1.0 : 0.0,
            duration: reduceMotion ? Duration.zero : 240.ms,
            child: child,
          ),
        ),
      ),
      child: GlassTabBar.bottom(
        selectedIndex: _selectedTabIndex,
        barHeight: 64,
        horizontalPadding: 14,
        verticalPadding: 12,
        labelFontSize: 11.5,
        selectedIconColor: cs.onPrimaryContainer,
        unselectedIconColor: cs.onSurfaceVariant,
        selectedLabelColor: cs.onPrimaryContainer,
        unselectedLabelColor: cs.onSurfaceVariant,
        indicatorColor: cs.primaryContainer.withValues(alpha: 0.42),
        selectedLabelStyle: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: cs.onPrimaryContainer,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: cs.onSurfaceVariant,
        ),
        onTabSelected: (index) => _tabController.animateTo(
          index,
          duration:
              reduceMotion ? Duration.zero : AppConstants.defaultAnimDuration,
          curve: AppConstants.defaultCurve,
        ),
        tabs: widget.items.map((e) {
          final title = e.titleText ?? '';
          final trimmedTitle =
              title.length >= 14 ? "${title.substring(0, 10)}…" : title;

          return GlassTab(
            label: trimmedTitle,
            icon: Icon(e.icon, size: 22),
            activeIcon: Icon(e.filledIcon, size: 22),
            glowColor: cs.primary.withValues(alpha: 0.25),
          );
        }).toList(),
      ),
    );
  }
}

class AppBarTitle extends StatelessWidget {
  const AppBarTitle({
    super.key,
    required this.titleText,
  });

  final String titleText;

  @override
  Widget build(BuildContext context) {
    return Skeleton.leaf(
      child: StyledText(
        titleText.isEmpty ? "Title" : titleText,
        fontSize: 24,
        maxLines: 2,
        fontWeight: FontWeight.w600,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
