import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class ScanServeButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? width;

  const ScanServeButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.width,
  });

  @override
  State<ScanServeButton> createState() => _ScanServeButtonState();
}

class _ScanServeButtonState extends State<ScanServeButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;
    final bg = widget.backgroundColor ??
        (widget.isOutlined ? Colors.transparent : AppColors.burgundy);
    final fg = widget.foregroundColor ??
        (widget.isOutlined ? AppColors.burgundy : AppColors.ivory);

    return GestureDetector(
      onTapDown: isDisabled
          ? null
          : (_) {
              HapticFeedback.lightImpact();
              setState(() => _pressed = true);
            },
      onTapUp: isDisabled ? null : (_) => setState(() => _pressed = false),
      onTapCancel: isDisabled ? null : () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: widget.width,
          height: 50,
          child: widget.isOutlined
              ? OutlinedButton(
                  onPressed: isDisabled ? null : widget.onPressed,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: fg,
                    side: BorderSide(
                      color: isDisabled ? AppColors.border : fg,
                      width: 1.3,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  child: _buildChild(fg),
                )
              : ElevatedButton(
                  onPressed: isDisabled ? null : widget.onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDisabled ? AppColors.creamDark : bg,
                    foregroundColor: fg,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  child: _buildChild(isDisabled ? AppColors.textMuted : fg),
                ),
        ),
      ),
    );
  }

  Widget _buildChild(Color fg) {
    if (widget.isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(fg),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
