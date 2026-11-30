import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

class Artwork extends StatelessWidget {
  const Artwork({super.key, required this.path, this.size, this.radius = 16, this.fit = BoxFit.cover});
  final String path;
  final double? size;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: size,
          height: size,
          child: Image.asset(
            path,
            fit: fit,
            errorBuilder: (_, _, _) => Container(
              color: AppColors.surfaceHigh,
              alignment: Alignment.center,
              child: const Icon(Icons.graphic_eq_rounded, color: AppColors.accent, size: 32),
            ),
          ),
        ),
      );
}
