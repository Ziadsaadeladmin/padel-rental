import 'package:flutter/material.dart';

import '../theme.dart';

/// Sweeps a soft highlight across the [Bone]s inside it. Holds still under
/// reduced motion.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final x = -1.5 + 3 * _controller.value;
            return LinearGradient(
              begin: Alignment(x - .6, -.2),
              end: Alignment(x + .6, .2),
              colors: const [
                Color(0x00FFFFFF),
                Color(0x99FFFFFF),
                Color(0x00FFFFFF),
              ],
            ).createShader(bounds);
          },
          child: child,
        ),
      ),
    ),
  );
}

class Bone extends StatelessWidget {
  const Bone({super.key, this.width, this.height, this.radius = 8});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.bone,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class _BoneCard extends StatelessWidget {
  const _BoneCard({required this.child, this.padding = 16});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );
}

/// Same shape as a product card in the browse grid.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const _BoneCard(
    padding: 8,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Bone(width: double.infinity, radius: 10)),
        SizedBox(height: 12),
        Bone(width: 110, height: 14),
        SizedBox(height: 10),
        Bone(width: 70, height: 14),
        SizedBox(height: 12),
        Bone(width: 84, height: 20),
        SizedBox(height: 4),
      ],
    ),
  );
}

class CategoryRowSkeleton extends StatelessWidget {
  const CategoryRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Shimmer(
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 12,
        children: [
          for (var i = 0; i < 6; i++)
            const Column(
              spacing: 8,
              children: [
                Bone(width: 72, height: 60, radius: 14),
                Bone(width: 48, height: 12),
              ],
            ),
        ],
      ),
    ),
  );
}

/// Rows with a thumbnail: equipment and categories.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Shimmer(
    child: ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: 7,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, _) => const _BoneCard(
        padding: 12,
        child: Row(
          children: [
            Bone(width: 60, height: 60, radius: 12),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Bone(width: 150, height: 14),
                  Bone(width: 90, height: 12),
                  Bone(width: 120, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Rental tickets.
class TicketSkeleton extends StatelessWidget {
  const TicketSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Shimmer(
    child: ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const _BoneCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Bone(width: 140, height: 16),
                Bone(width: 76, height: 16),
              ],
            ),
            SizedBox(height: 12),
            Bone(width: 120, height: 22),
            SizedBox(height: 28),
            Bone(width: 170, height: 14),
            SizedBox(height: 10),
            Bone(width: 130, height: 14),
          ],
        ),
      ),
    ),
  );
}
