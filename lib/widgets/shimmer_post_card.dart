import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// A shimmer placeholder that mimics a single post card while data is loading.
class ShimmerPostCard extends StatelessWidget {
  const ShimmerPostCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE0E0E0);
    final highlightColor =
        isDark ? const Color(0xFF3A3A3A) : const Color(0xFFF5F5F5);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                _circle(40),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _rect(width: 120, height: 12),
                    const SizedBox(height: 6),
                    _rect(width: 80, height: 10),
                  ],
                ),
              ],
            ),
          ),
          // Image placeholder
          Container(
            width: double.infinity,
            height: 380,
            color: baseColor,
          ),
          // Action bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _circle(24),
                const SizedBox(width: 14),
                _circle(24),
                const SizedBox(width: 14),
                _circle(24),
                const Spacer(),
                _circle(24),
              ],
            ),
          ),
          // Caption lines
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _rect(width: 100, height: 11),
                const SizedBox(height: 8),
                _rect(width: double.infinity, height: 10),
                const SizedBox(height: 6),
                _rect(width: 200, height: 10),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      );

  Widget _rect({required double width, required double height}) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
        ),
      );
}
