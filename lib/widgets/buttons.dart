import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/motion.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';

/// Tactile press feedback: scales to 0.98 while pressed, gold glow on focus.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = 16,
    this.scale = 0.98,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double borderRadius;
  final double scale;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _focused = false;

  void _set(bool v) {
    if (widget.onTap == null && widget.onLongPress == null) return;
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return FocusableActionDetector(
      enabled: enabled,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
          widget.onTap?.call();
          return null;
        }),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) HapticFeedback.selectionClick();
                widget.onTap!();
              },
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: Motion.fast,
          curve: Motion.ease,
          child: AnimatedContainer(
            duration: Motion.medium,
            curve: Motion.ease,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              boxShadow: _focused
                  ? [BoxShadow(color: AppColors.brand.withValues(alpha: 0.55), blurRadius: 0, spreadRadius: 2.5)]
                  : const [],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Primary call-to-action: Marquee Gold fill with black label (Rapido-style).
class GoldButton extends StatelessWidget {
  const GoldButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.height = 54,
    this.pill = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final double height;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;
    final radius = pill ? height / 2 : 14.0;
    return Pressable(
      onTap: disabled ? null : onPressed,
      borderRadius: radius,
      child: AnimatedOpacity(
        duration: Motion.fast,
        opacity: onPressed == null ? 0.4 : 1,
        child: Container(
          height: height,
          width: expand ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: pill ? 16 : 24),
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(radius),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.onBrand),
                )
              else ...[
                if (icon != null) ...[Icon(icon, size: 18, color: AppColors.onBrand), const SizedBox(width: 8)],
                Flexible(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.ui(pill ? 13.5 : 15, weight: FontWeight.w700, color: AppColors.onBrand)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Secondary action: white with hairline border.
class OutlineAction extends StatelessWidget {
  const OutlineAction({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
    this.height = 54,
    this.color = AppColors.ink,
    this.borderColor = AppColors.border,
    this.pill = false,
    this.background = AppColors.surface,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final double height;
  final Color color;
  final Color borderColor;
  final bool pill;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final radius = pill ? height / 2 : 14.0;
    return Pressable(
      onTap: onPressed,
      borderRadius: radius,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Container(
          height: height,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 18, color: color), const SizedBox(width: 8)],
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis, style: AppText.ui(pill ? 13.5 : 15, weight: FontWeight.w600, color: color)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round icon button. [translucent] = for use over photography.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 40,
    this.active = false,
    this.tooltip,
    this.translucent = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final bool active;
  final String? tooltip;
  final bool translucent;

  @override
  Widget build(BuildContext context) {
    final Color bg, fg, line;
    if (translucent) {
      bg = active ? AppColors.gold : AppColors.shade.withValues(alpha: 0.45);
      fg = active ? AppColors.ink : AppColors.onMedia;
      line = active ? AppColors.gold : AppColors.mediaBorder;
    } else {
      bg = active ? AppColors.brandTint : AppColors.surface;
      fg = active ? AppColors.brandText : AppColors.ink;
      line = active ? AppColors.brandDeep.withValues(alpha: 0.5) : AppColors.border;
    }
    final btn = Pressable(
      onTap: onPressed,
      borderRadius: size,
      scale: 0.92,
      child: AnimatedContainer(
        duration: Motion.medium,
        curve: Motion.ease,
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: bg, border: Border.all(color: line)),
        child: Icon(icon, size: size * 0.48, color: fg),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}

/// Text-only link button (e.g. "Forgot password?").
class LinkText extends StatelessWidget {
  const LinkText(this.label, {super.key, this.onTap, this.color = AppColors.brandText, this.size = 14});
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        borderRadius: 6,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Text(label, style: AppText.ui(size, weight: FontWeight.w700, color: color)),
        ),
      );
}
