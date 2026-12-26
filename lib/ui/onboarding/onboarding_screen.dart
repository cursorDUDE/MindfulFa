/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindful/config/navigation/navigation_service.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';
import 'package:mindful/config/app_constants.dart';
import 'package:mindful/models/permissions_model.dart';
import 'package:mindful/providers/system/mindful_settings_provider.dart';
import 'package:mindful/providers/system/permissions_provider.dart';
import 'package:mindful/ui/onboarding/onboarding_page.dart';
import 'package:mindful/ui/onboarding/permission_page.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({
    required this.isOnboardingDone,
    super.key,
  });

  final bool isOnboardingDone;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _OnboardingState();
}

class _OnboardingState extends ConsumerState<OnboardingScreen> {
  late int _currentPage = widget.isOnboardingDone ? 3 : 0;
  bool _finishing = false;
  ProviderSubscription? _subscription;
  late final PageController _controller =
      PageController(initialPage: _currentPage);

  List<Widget> get _pages => [
        OnboardingPage(
          title: context.locale.onboarding_page_one_title,
          imgArtPath: "assets/illustrations/onboarding_1.png",
          description: context.locale.onboarding_page_one_info,
        ),
        OnboardingPage(
          title: context.locale.onboarding_page_two_title,
          imgArtPath: "assets/illustrations/onboarding_2.png",
          description: context.locale.onboarding_page_two_info,
        ),
        OnboardingPage(
          title: context.locale.onboarding_page_three_title,
          imgArtPath: "assets/illustrations/onboarding_3.png",
          description: context.locale.onboarding_page_three_info,
        ),
        const PermissionsPage(),
      ];

  @override
  void initState() {
    super.initState();

    /// Listen to permission changes an finish onboarding when
    /// user have granted all essential permissions
    _subscription = ref.listenManual<PermissionsModel>(
      permissionProvider,
      (_, perms) {
        if (!perms.hasEssentialPermissions) return;
        _finishOnboarding();
        _subscription?.close();
      },
    );
  }

  @override
  void dispose() {
    _subscription?.close();
    _controller.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    if (mounted && !_finishing) {
      _finishing = true;
      ref.read(mindfulSettingsProvider.notifier).markOnboardingDone();

      Future.delayed(
        200.ms,
        () {
          if (!mounted) return;
          NavigationService.instance
              .init(showChangeLogsToo: !widget.isOnboardingDone);
        },
      );
    }
  }

  void _goTo(int page) {
    if (!_controller.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(page,
          duration: AppConstants.defaultAnimDuration,
          curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    final last = _currentPage == pages.length - 1;
    final ready =
        ref.watch(permissionProvider.select((p) => p.hasEssentialPermissions));
    final cs = Theme.of(context).colorScheme;
    final labels = MaterialLocalizations.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) => SystemNavigator.pop(),
      child: Scaffold(
          body: SafeArea(
              child: Center(
                  child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Column(children: [
          SizedBox(
              height: 52,
              child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: last
                        ? IconButton(
                            tooltip: labels.previousPageTooltip,
                            onPressed: () => _goTo(_currentPage - 1),
                            icon: const Icon(Icons.arrow_back_rounded))
                        : TextButton(
                            onPressed: () => _goTo(pages.length - 1),
                            child:
                                Text(context.locale.onboarding_skip_btn_label)),
                  ))),
          Expanded(
              child: PageView.builder(
            controller: _controller,
            itemCount: pages.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: pages[index]),
          )),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            padding: const EdgeInsetsDirectional.fromSTEB(18, 8, 8, 8),
            decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(34),
                border:
                    Border.all(color: cs.outlineVariant.withValues(alpha: .5))),
            child: Row(children: [
              SmoothPageIndicator(
                  controller: _controller,
                  count: pages.length,
                  effect: ExpandingDotsEffect(
                      dotWidth: 8,
                      dotHeight: 8,
                      spacing: 6,
                      expansionFactor: 2.75,
                      dotColor: cs.outline,
                      activeDotColor: cs.primary)),
              const SizedBox(width: 12),
              Expanded(
                  child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: last
                    ? FilledButton(
                        style: FilledButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8)),
                        onPressed: ready ? _finishOnboarding : null,
                        child: Text(
                            context.locale.onboarding_finish_setup_btn_label,
                            textAlign: TextAlign.center))
                    : Row(mainAxisSize: MainAxisSize.min, children: [
                        if (_currentPage > 0)
                          IconButton(
                              tooltip: labels.previousPageTooltip,
                              onPressed: () => _goTo(_currentPage - 1),
                              icon: const Icon(Icons.arrow_back_rounded)),
                        IconButton.filled(
                            tooltip: labels.nextPageTooltip,
                            style: IconButton.styleFrom(
                                minimumSize: const Size.square(48)),
                            onPressed: () => _goTo(_currentPage + 1),
                            icon: const Icon(Icons.arrow_forward_rounded)),
                      ]),
              )),
            ]),
          ),
        ]),
      )))),
    );
  }
}
