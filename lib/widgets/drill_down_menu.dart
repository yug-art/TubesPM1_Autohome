import 'package:flutter/material.dart';

class DrillDownItem {
  const DrillDownItem({
    required this.label,
    this.icon,
    this.subtitle,
    this.children = const <DrillDownItem>[],
    this.onTap,
    this.trailing,
    this.value,
  });

  final String label;
  final IconData? icon;
  final String? subtitle;
  final List<DrillDownItem> children;
  final VoidCallback? onTap;
  final Widget? trailing;
  final String? value;
}

class DrillDownMenu extends StatefulWidget {
  const DrillDownMenu({
    super.key,
    required this.item,
    this.initiallyExpanded = false,
    this.depth = 0,
    this.accent,
  });

  final DrillDownItem item;
  final bool initiallyExpanded;
  final int depth;
  final Color? accent;

  @override
  State<DrillDownMenu> createState() => _DrillDownMenuState();
}

class _DrillDownMenuState extends State<DrillDownMenu> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  bool get _hasChildren => widget.item.children.isNotEmpty;

  void _handleTap() {
    if (_hasChildren) {
      setState(() {
        _expanded = !_expanded;
      });
      return;
    }
    widget.item.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = widget.accent ?? const Color(0xFF0D47A1);
    final double leftPadding = widget.depth * 18.0 + 12.0;
    final DrillDownItem item = widget.item;
    final String semanticsLabel = _hasChildren
        ? '${item.label}, ${_expanded ? 'expanded' : 'collapsed'}'
        : item.label;
    final String semanticsHint = _hasChildren
        ? 'Double tap to ${_expanded ? 'collapse' : 'expand'}'
        : (item.onTap != null ? 'Double tap to activate' : '');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: semanticsLabel,
          hint: semanticsHint,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _handleTap,
              child: Padding(
                padding: EdgeInsets.fromLTRB(leftPadding, 10, 12, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _LeadingIcon(icon: item.icon, accent: accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: widget.depth == 0
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: const Color(0xFF1F2937),
                            ),
                          ),
                          if (item.subtitle != null &&
                              item.subtitle!.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              item.subtitle!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (item.value != null && item.value!.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          item.value!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF4B5563),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    if (item.trailing != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: item.trailing!,
                      ),
                    const SizedBox(width: 8),
                    _TrailingIndicator(
                      hasChildren: _hasChildren,
                      expanded: _expanded,
                      accent: accent,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        ClipRect(
          child: AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _expanded && _hasChildren
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final DrillDownItem child in item.children)
                        DrillDownMenu(
                          item: child,
                          depth: widget.depth + 1,
                          accent: accent,
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon({required this.icon, required this.accent});

  final IconData? icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final IconData effectiveIcon = icon ?? Icons.circle_outlined;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        effectiveIcon,
        size: 20,
        color: accent,
      ),
    );
  }
}

class _TrailingIndicator extends StatelessWidget {
  const _TrailingIndicator({
    required this.hasChildren,
    required this.expanded,
    required this.accent,
  });

  final bool hasChildren;
  final bool expanded;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (!hasChildren) {
      return Icon(
        Icons.chevron_right,
        size: 20,
        color: Colors.grey.shade400,
      );
    }

    return AnimatedRotation(
      turns: expanded ? 0.25 : 0.0,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      child: Icon(
        Icons.chevron_right,
        size: 22,
        color: accent,
      ),
    );
  }
}

class DrillDownGroup extends StatelessWidget {
  const DrillDownGroup({
    super.key,
    required this.title,
    required this.items,
    this.icon,
  });

  final String title;
  final List<DrillDownItem> items;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    const Color accent = Color(0xFF0D47A1);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 18, color: accent),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFEFF1F4)),
          for (int i = 0; i < items.length; i++) ...[
            DrillDownMenu(item: items[i], accent: accent),
            if (i != items.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: Color(0xFFF0F2F5),
              ),
          ],
        ],
      ),
    );
  }
}
