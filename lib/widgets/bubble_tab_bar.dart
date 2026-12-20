import 'package:flutter/material.dart';

import '../utils/constants.dart';

class BubbleTabItem {
  const BubbleTabItem({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.badge,
  });

  final IconData icon;
  final String label;
  final IconData? activeIcon;
  final String? badge;
}

class BubbleTabBar extends StatelessWidget {
  const BubbleTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<BubbleTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final int safeIndex =
        items.isEmpty ? 0 : currentIndex.clamp(0, items.length - 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: kAutoBlue.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double itemWidth = constraints.maxWidth / items.length;
            const double bubbleInset = 8;
            final double bubbleWidth = itemWidth - (bubbleInset * 2);
            final double bubbleLeft = (safeIndex * itemWidth) + bubbleInset;

            return Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutBack,
                  left: bubbleLeft,
                  top: 8,
                  width: bubbleWidth,
                  height: 56,
                  child: Container(
                    decoration: BoxDecoration(
                      color: kAutoBlue,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: kAutoBlue.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: List.generate(items.length, (index) {
                    final BubbleTabItem item = items[index];
                    final bool active = index == safeIndex;
                    final Color contentColor =
                        active ? Colors.white : const Color(0xFF5C6B7A);
                    final IconData iconData =
                        active ? (item.activeIcon ?? item.icon) : item.icon;

                    return Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => onTap(index),
                          borderRadius: BorderRadius.circular(28),
                          splashColor: kAutoBlue.withValues(alpha: 0.08),
                          highlightColor: kAutoBlue.withValues(alpha: 0.04),
                          child: SizedBox(
                            height: 72,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    AnimatedScale(
                                      scale: active ? 1.15 : 1.0,
                                      duration:
                                          const Duration(milliseconds: 260),
                                      curve: Curves.easeOutBack,
                                      child: Icon(
                                        iconData,
                                        size: 24,
                                        color: contentColor,
                                      ),
                                    ),
                                    if (item.badge != null &&
                                        item.badge!.isNotEmpty)
                                      Positioned(
                                        right: -10,
                                        top: -6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 1,
                                          ),
                                          constraints: const BoxConstraints(
                                            minWidth: 16,
                                            minHeight: 16,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE53935),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: active
                                                  ? kAutoBlue
                                                  : Colors.white,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Text(
                                            item.badge!,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              height: 1.2,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOut,
                                  style: TextStyle(
                                    color: contentColor,
                                    fontSize: 11,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    height: 1.1,
                                  ),
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
