import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Isolates keyboard `viewInsets.bottom` rebuilds to a leaf widget so
/// surrounding bottom sheet inputs and selectors do not rebuild per frame.
class KeyboardInsetSpacer extends StatelessWidget {
  const KeyboardInsetSpacer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: MediaQuery.viewInsetsOf(context).bottom);
  }
}

/// Requests focus on a managed [FocusNode] after [delay] so route/dialog/sheet
/// entrance animations settle before the soft keyboard opens (eliminating IME
/// resize jank).
class DelayedFocusField extends StatefulWidget {
  const DelayedFocusField({
    super.key,
    required this.builder,
    this.enabled = true,
    this.delay = const Duration(milliseconds: 280),
  });

  final Widget Function(BuildContext context, FocusNode focusNode) builder;
  final bool enabled;
  final Duration delay;

  @override
  State<DelayedFocusField> createState() => _DelayedFocusFieldState();
}

class _DelayedFocusFieldState extends State<DelayedFocusField> {
  final FocusNode _focusNode = FocusNode();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _timer = Timer(widget.delay, () {
        if (mounted) {
          _focusNode.requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _focusNode);
}
