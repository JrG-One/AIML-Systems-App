import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_text_styles.dart';

/// A gradient-filled button with optional glow shadow.
///
/// Supports full-width (default) or compact (shrinkWrap) layouts.
class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.gradient,
    this.isLoading = false,
    this.shrinkWrap = false,
    this.icon,
    this.height,
  });

  final String text;
  final VoidCallback? onPressed;
  final List<Color>? gradient;
  final bool isLoading;
  final bool shrinkWrap;
  final IconData? icon;
  final double? height;

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.gradient ?? AppColors.primaryGradient;
    final buttonHeight = widget.height ?? AppSpacing.buttonHeight;
    final enabled = widget.onPressed != null && !widget.isLoading;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: enabled ? (_) => _controller.forward() : null,
        onTapUp: enabled ? (_) => _controller.reverse() : null,
        onTapCancel: enabled ? () => _controller.reverse() : null,
        onTap: enabled ? widget.onPressed : null,
        child: Container(
          height: buttonHeight,
          width: widget.shrinkWrap ? null : double.infinity,
          padding: widget.shrinkWrap
              ? const EdgeInsets.symmetric(horizontal: AppSpacing.lg)
              : null,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: enabled
                  ? colors
                  : colors
                      .map((c) => c.withValues(alpha: 0.4))
                      .toList(),
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: colors.first.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.background,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: 20,
                          color: AppColors.background,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Text(
                        widget.text,
                        style: AppTextStyles.button.copyWith(
                          color: AppColors.background,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
