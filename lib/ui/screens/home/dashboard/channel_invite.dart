import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mindful/config/app_constants.dart';
import 'package:mindful/core/services/method_channel_service.dart';

/// An inline invitation, never a dialog. No Telegram request until a tap.
class ChannelInvite extends StatefulWidget {
  const ChannelInvite({super.key});

  @override
  State<ChannelInvite> createState() => _ChannelInviteState();
}

class _ChannelInviteState extends State<ChannelInvite> {
  bool visible = false;
  bool busy = false;
  final service = MethodChannelService.instance;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      if (await service.claimChannelInvite() && mounted) {
        setState(() => visible = true);
      }
    } on PlatformException {
      // A missing preference must not block the dashboard.
    } on MissingPluginException {
      // The optional invitation is Android only.
    }
  }

  Future<void> _dismiss({bool open = false}) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (open && !await service.launchUrl(AppConstants.telegramUrl)) {
        if (mounted) _error();
        return;
      }
      await service.hideChannelInvite();
      if (mounted) setState(() => visible = false);
    } on PlatformException {
      if (mounted) _error();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _error() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('درخواست انجام نشد. کمی بعد دوباره تلاش کنید.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Material(
        color: scheme.primaryContainer.withValues(alpha: 0.48),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: scheme.primary.withValues(alpha: 0.15))),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 12),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  CircleAvatar(
                      backgroundColor: scheme.primary,
                      radius: 17,
                      child: SvgPicture.asset('assets/vectors/telegram.svg',
                          width: 18,
                          colorFilter: ColorFilter.mode(
                              scheme.onPrimary, BlendMode.srcIn))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text('خبرهای مایندفول فارسی',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700))),
                  IconButton(
                      tooltip: 'فعلاً نه',
                      onPressed:
                          busy ? null : () => setState(() => visible = false),
                      icon: const Icon(Icons.close_rounded, size: 20)),
                ]),
                const Padding(
                    padding:
                        EdgeInsetsDirectional.only(top: 4, end: 12, bottom: 10),
                    child: Text(
                        'برای باخبر شدن از نسخه‌های تازه، به کانال تلگرام بپیوندید.',
                        style: TextStyle(height: 1.65))),
                Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton(
                          onPressed: busy ? null : () => _dismiss(open: true),
                          child: const Text('دیدن کانال تلگرام')),
                      TextButton(
                          onPressed: busy ? null : () => _dismiss(),
                          child: const Text('دیگر نشان نده')),
                    ]),
              ]),
        ),
      ),
    );
  }
}
