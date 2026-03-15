import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';

/// The primary action button. Press animates a 0.95x scale for tactile feedback.
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;
  final bool isDisabled;
  final IconData? leadingIcon;
  final double? width;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.isDisabled = false,
    this.leadingIcon,
    this.width,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: AppMotion.springCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void handleTap() {
    if (widget.isLoading || widget.isDisabled) return;
    _controller.forward().then((_) {
      _controller.reverse();
      widget.onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          width: widget.width,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: widget.isDisabled
                ? AppColors.accentBlueMuted
                : AppColors.accentBlue,
            borderRadius: BorderRadius.circular(12),
            boxShadow: widget.isDisabled ? null : AppShadows.neonBlue,
          ),
          child: Row(
            mainAxisSize: widget.width != null ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.textPrimary,
                  ),
                )
              else ...[
                if (widget.leadingIcon != null) ...[
                  Icon(widget.leadingIcon, size: 18, color: AppColors.textPrimary),
                  const SizedBox(width: 8),
                ],
                Text(widget.label,
                    style: AppTypography.headingS.copyWith(
                      color: AppColors.textPrimary,
                    )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
