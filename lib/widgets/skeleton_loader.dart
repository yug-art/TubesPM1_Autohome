import 'package:flutter/material.dart';

class SkeletonLoader extends StatefulWidget {
  const SkeletonLoader({
    super.key,
    this.width,
    this.height = 14,
    this.borderRadius = 8,
    this.baseColor,
    this.highlightColor,
  });

  final double? width;
  final double height;
  final double borderRadius;
  final Color? baseColor;
  final Color? highlightColor;

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color base = widget.baseColor ?? const Color(0xFFE6E8EB);
    final Color highlight = widget.highlightColor ?? const Color(0xFFF5F6F7);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final double slide = (_animation.value * 2) - 1;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + slide, 0),
              end: Alignment(1.0 + slide, 0),
              colors: [base, highlight, base],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    this.height = 76,
    this.lines = 2,
    this.avatar = true,
  });

  final double height;
  final int lines;
  final bool avatar;

  @override
  Widget build(BuildContext context) {
    final int lineCount = lines < 1 ? 1 : lines;
    return Container(
      height: height,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (avatar) ...[
            const SkeletonLoader(
              width: 44,
              height: 44,
              borderRadius: 22,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(lineCount, (index) {
                final bool isLast = index == lineCount - 1;
                final double widthFactor = isLast ? 0.55 : 0.85;
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                  child: FractionallySizedBox(
                    widthFactor: widthFactor,
                    alignment: Alignment.centerLeft,
                    child: const SkeletonLoader(height: 12, borderRadius: 6),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class PackageListSkeleton extends StatelessWidget {
  const PackageListSkeleton({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(count, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == count - 1 ? 0 : 10),
          child: const SkeletonCard(height: 88, lines: 2, avatar: true),
        );
      }),
    );
  }
}

class OrderListSkeleton extends StatelessWidget {
  const OrderListSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(count, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == count - 1 ? 0 : 10),
          child: const SkeletonCard(height: 96, lines: 3, avatar: true),
        );
      }),
    );
  }
}

class DiagnosaSkeleton extends StatelessWidget {
  const DiagnosaSkeleton({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(count, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == count - 1 ? 0 : 10),
          child: const SkeletonCard(height: 72, lines: 2, avatar: false),
        );
      }),
    );
  }
}

class SettingsSkeleton extends StatelessWidget {
  const SettingsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonLoader(height: 18, width: 160, borderRadius: 6),
        const SizedBox(height: 16),
        ...List.generate(5, (index) {
          return Padding(
            padding: EdgeInsets.only(bottom: index == 4 ? 0 : 10),
            child: const SkeletonCard(height: 68, lines: 2, avatar: true),
          );
        }),
      ],
    );
  }
}
