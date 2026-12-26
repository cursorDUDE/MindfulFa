import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mindful/core/extensions/ext_build_context.dart';

/// Names and handles keep their natural reading order in every locale.
class ContributorsCard extends StatelessWidget {
  const ContributorsCard({super.key});
  static const handle = '@Im_troller';

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: handle));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.locale.handle_copied)));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: .55)),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Color.alphaBlend(cs.primary.withValues(alpha: .1), cs.surface),
            cs.surfaceContainerLow
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 18, 14),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                CircleAvatar(
                    radius: 24,
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    child: const ExcludeSemantics(
                        child: FittedBox(
                            child: Text('P',
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold))))),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      Text('Parsa',
                          textDirection: TextDirection.ltr,
                          textAlign:
                              Directionality.of(context) == TextDirection.rtl
                                  ? TextAlign.right
                                  : TextAlign.left,
                          style: text.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      Text(context.locale.persian_contributor,
                          style: text.bodyMedium
                              ?.copyWith(color: cs.onSurfaceVariant)),
                    ])),
              ]),
              const SizedBox(height: 10),
              Material(
                color: cs.surface.withValues(alpha: .78),
                borderRadius: BorderRadius.circular(16),
                child: Tooltip(
                  message: context.locale.copy_handle,
                  child: InkWell(
                    onTap: () => _copy(context),
                    borderRadius: BorderRadius.circular(16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        child: Row(textDirection: TextDirection.ltr, children: [
                          Expanded(
                              child: Text(handle,
                                  textDirection: TextDirection.ltr,
                                  style: text.titleMedium?.copyWith(
                                      color: cs.primary,
                                      fontWeight: FontWeight.w600))),
                          const SizedBox(width: 6),
                          Icon(Icons.copy_rounded, size: 19, color: cs.primary),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(context.locale.original_developer,
                        style: text.bodyMedium
                            ?.copyWith(color: cs.onSurfaceVariant)),
                    Text('Pawan Nagar',
                        textDirection: TextDirection.ltr,
                        style: text.titleSmall),
                  ]),
            ]),
      ),
    );
  }
}
