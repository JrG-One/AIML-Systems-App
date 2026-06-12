import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Animated neon glow effect wrapper.
///
/// Wraps a child widget with a pulsating neon glow border of the given colour.
class NeonGlow extends StatefulWidget {
  const NeonGlow({
    super.key,
    required this.child,
    this.color = AppColors.neonCyan,
    this.blurRadius = 20,
    this.spreadRadius = 2,
    this.borderRadius = 16,
    this.animate = true,
  });

  final Widget child;
  final Color color;
  final double blurRadius;
  final double spreadRadius;
  final double borderRadius;
  final bool animate;

  @override
  State<NeonGlow> createState() => _NeonGlowState();
}

class _NeonGlowState extends State<NeonGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _animation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    } else {
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _animation.value * 0.4),
                blurRadius: widget.blurRadius,
                spreadRadius: widget.spreadRadius,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
