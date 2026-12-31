import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Tactile springy scale animation for interactive pastel cards & buttons.
class PastelPressable extends StatefulWidget {
  const PastelPressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.965,
    this.haptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;

  @override
  State<PastelPressable> createState() => _PastelPressableState();
}

class _PastelPressableState extends State<PastelPressable> {
  bool _pressed = false;

  void _handleDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    setState(() => _pressed = true);
  }

  void _handleUp(TapUpDetails _) {
    if (!_pressed) return;
    setState(() => _pressed = false);
  }

  void _handleCancel() {
    if (!_pressed) return;
    setState(() => _pressed = false);
  }

  void _handleTap() {
    if (widget.onTap == null) return;
    if (widget.haptic) {
      HapticFeedback.lightImpact();
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleDown,
      onTapUp: _handleUp,
      onTapCancel: _handleCancel,
      onTap: _handleTap,
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
