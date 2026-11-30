import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.busy = false, this.outlined = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final child = Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
      if (busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
      else if (icon != null) Icon(icon, size: 18),
      if (busy || icon != null) const SizedBox(width: 9),
      Text(label, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .1)),
    ]);
    return SizedBox(
      height: 52,
      child: outlined
          ? OutlinedButton(onPressed: onPressed, style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)), side: const BorderSide(color: AppColors.border)), child: child)
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.accent, AppColors.accentDeep]),
                borderRadius: BorderRadius.circular(AppRadius.md),
                boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: .22), blurRadius: 22, offset: const Offset(0, 8))],
              ),
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md))),
                child: child,
              ),
            ),
    );
  }
}
