import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

class AnimatedVisualizer extends StatefulWidget {
  const AnimatedVisualizer({super.key, this.active = true, this.height = 22, this.barCount = 4});
  final bool active;
  final double height;
  final int barCount;

  @override
  State<AnimatedVisualizer> createState() => _AnimatedVisualizerState();
}

class _AnimatedVisualizerState extends State<AnimatedVisualizer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 920))..repeat();
  }
  @override
  void didUpdateWidget(covariant AnimatedVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) _controller.repeat();
    if (!widget.active && _controller.isAnimating) _controller.stop();
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (_, _) => SizedBox(
          height: widget.height,
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: List.generate(widget.barCount, (index) {
            final wave = math.sin((_controller.value * math.pi * 2) + index * .9).abs();
            final barHeight = widget.active ? 5 + wave * (widget.height - 6) : 4.0;
            return Container(width: 3.5, height: barHeight, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(5)));
          })),
        ),
      );
}
