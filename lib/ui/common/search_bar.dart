/*
 *
 *  * Copyright (c) 2024 Mindful (https://github.com/akaMrNagar/Mindful)
 *  * Author : Pawan Nagar (https://github.com/akaMrNagar)
 *  *
 *  * This source code is licensed under the GPL-2.0 license license found in the
 *  * LICENSE file in the root directory of this source tree.
 *
 */

import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mindful/ui/common/rounded_container.dart';

class DefaultSearchBar extends StatefulWidget {
  const DefaultSearchBar({
    super.key,
    this.hintText = "",
    required this.onSubmitted,
    this.debounceDelay = const Duration(milliseconds: 250),
  });

  final String hintText;
  final Duration debounceDelay;

  /// Will be call instantly when submitted otherwise it will be called after
  /// the debounce delay when the query is changed but haven't submitted.
  final ValueChanged<String> onSubmitted;

  @override
  State<DefaultSearchBar> createState() => _DefaultSearchBarState();
}

class _DefaultSearchBarState extends State<DefaultSearchBar> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debouncer;

  @override
  void dispose() {
    _debouncer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RoundedContainer(
      circularRadius: 28,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: isDark
          ? cs.secondaryContainer.withValues(alpha: 0.45)
          : cs.secondaryContainer.withValues(alpha: 0.55),
      child: Row(
        children: [
          Icon(
            FluentIcons.search_20_filled,
            color: cs.onSecondaryContainer.withValues(alpha: 0.72),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration.collapsed(
                hintText: widget.hintText,
              ),
              onChanged: (v) {
                setState(() {});
                _debouncer?.cancel();
                _debouncer =
                    Timer(widget.debounceDelay, () => widget.onSubmitted(v));
              },
              onSubmitted: widget.onSubmitted,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          if (_controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _controller.clear();
                setState(() {});
                widget.onSubmitted("");
              },
              child: Icon(
                FluentIcons.dismiss_circle_20_filled,
                size: 18,
                color: cs.onSecondaryContainer.withValues(alpha: 0.6),
              ),
            ),
        ],
      ),
    );
  }
}
