import 'package:flutter/material.dart';

import 'app_colors.dart';

const Color _skeletonSurface = Color(0xFFE1DED5);
const Color _skeletonBar = AppColors.divider;

/// Pulsing placeholder that mirrors the loaded Venues layout (hero card,
/// section header and two compact cards). Uses only a built-in
/// [AnimationController]; no extra packages.
class VenuesLoadingSkeleton extends StatefulWidget {
  const VenuesLoadingSkeleton({super.key});

  @override
  State<VenuesLoadingSkeleton> createState() => _VenuesLoadingSkeletonState();
}

class _VenuesLoadingSkeletonState extends State<VenuesLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 0.55,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading venues',
      child: FadeTransition(
        opacity: _opacity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            _HeroSkeleton(),
            SizedBox(height: 26),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Bar(width: 80, height: 12),
                _Bar(width: 54, height: 10),
              ],
            ),
            SizedBox(height: 16),
            _CardSkeleton(),
            SizedBox(height: 12),
            _CardSkeleton(),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double? width;
  final double height;

  const _Bar({this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _skeletonBar,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _Square extends StatelessWidget {
  final double size;
  final double radius;
  final Color color;

  const _Square({
    required this.size,
    this.radius = 4,
    this.color = _skeletonBar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: _skeletonSurface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 14,
            right: 14,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.inputFill,
                shape: BoxShape.circle,
              ),
              child: const Center(child: _Square(size: 18, radius: 5)),
            ),
          ),
          const Positioned(
            left: 20,
            bottom: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bar(width: 157, height: 14),
                SizedBox(height: 14),
                Row(
                  children: [
                    _Square(size: 14),
                    SizedBox(width: 7),
                    _Bar(width: 98, height: 8),
                    SizedBox(width: 14),
                    _Square(size: 14),
                    SizedBox(width: 7),
                    _Bar(width: 104, height: 8),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const _Square(size: 84, radius: 16, color: _skeletonSurface),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Bar(height: 10),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    _Square(size: 12),
                    SizedBox(width: 8),
                    Expanded(child: _Bar(height: 8)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: const [
                    _Square(size: 12),
                    SizedBox(width: 8),
                    Expanded(
                      child: FractionallySizedBox(
                        widthFactor: 0.7,
                        alignment: Alignment.centerLeft,
                        child: _Bar(height: 8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: _skeletonSurface,
              shape: BoxShape.circle,
            ),
            child: const Center(child: _Square(size: 14, radius: 4)),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
