import 'package:flutter/widgets.dart';

class StickyCard extends StatelessWidget {
  const StickyCard({
    super.key,
    required this.height,
    required this.child,
    this.floating = false,
  });

  final double height;
  final Widget child;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      floating: floating,
      delegate: _StickyCardDelegate(
        height: height,
        child: child,
      ),
    );
  }
}

class _StickyCardDelegate extends SliverPersistentHeaderDelegate {
  _StickyCardDelegate({
    required this.height,
    required this.child,
  });

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _StickyCardDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}
