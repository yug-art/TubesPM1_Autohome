import 'package:flutter/material.dart';

import '../utils/constants.dart';

class MorphingButton extends StatefulWidget {
  const MorphingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.expanded = true,
    this.height = 52,
    this.backgroundColor,
    this.foregroundColor,
    this.outlined = false,
    this.fontSize = 15,
    this.borderRadius = 14,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool expanded;
  final double height;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool outlined;
  final double fontSize;
  final double borderRadius;

  @override
  State<MorphingButton> createState() => _MorphingButtonState();
}

class _MorphingButtonState extends State<MorphingButton> {
  @override
  Widget build(BuildContext context) {
    final Color bg = widget.outlined
        ? Colors.transparent
        : (widget.backgroundColor ?? kAutoBlue);
    final Color fg = widget.outlined
        ? (widget.foregroundColor ?? kAutoBlue)
        : (widget.foregroundColor ?? Colors.white);
    final BorderSide side = widget.outlined
        ? BorderSide(color: widget.backgroundColor ?? kAutoBlue, width: 1.5)
        : BorderSide.none;

    final bool disabled = widget.isLoading || widget.onPressed == null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : (widget.expanded ? 320 : 150);
        final double targetWidth = widget.isLoading
            ? widget.height
            : (widget.expanded ? maxWidth : 150);

        return Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            width: targetWidth,
            height: widget.height,
            decoration: BoxDecoration(
              color: disabled && !widget.outlined
                  ? bg.withValues(alpha: 0.65)
                  : bg,
              borderRadius: BorderRadius.circular(
                widget.isLoading ? widget.height / 2 : widget.borderRadius,
              ),
              border: Border.fromBorderSide(side),
              boxShadow: widget.outlined
                  ? null
                  : [
                      BoxShadow(
                        color: (widget.backgroundColor ?? kAutoBlue)
                            .withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.isLoading ? null : widget.onPressed,
                borderRadius: BorderRadius.circular(
                  widget.isLoading ? widget.height / 2 : widget.borderRadius,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isLoading ? 0 : 20,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.85, end: 1.0)
                              .animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: widget.isLoading
                        ? SizedBox(
                            key: const ValueKey('loading'),
                            width: widget.height * 0.42,
                            height: widget.height * 0.42,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(fg),
                            ),
                          )
                        : Row(
                            key: const ValueKey('content'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: widget.expanded
                                ? MainAxisSize.max
                                : MainAxisSize.min,
                            children: [
                              if (widget.icon != null) ...[
                                Icon(widget.icon, color: fg, size: 20),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Text(
                                  widget.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: fg,
                                    fontSize: widget.fontSize,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
