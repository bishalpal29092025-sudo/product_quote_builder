import 'package:flutter/material.dart';

class GradientButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;
  final double borderRadius;
  final EdgeInsets padding;
  final Alignment begin;
  final Alignment end;
  final List<Color> colors;

  const GradientButton({
    required this.onPressed,
    required this.child,
    this.borderRadius = 12.0,
    this.padding = const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
    this.colors = const [Color(0xFF0A62A7), Color(0xFF39A0ED)],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: begin, end: end, colors: colors),
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: [
              BoxShadow(
                color: colors.last.withOpacity(0.18),
                blurRadius: 12,
                offset: const Offset(0, 6),
              )
            ],
          ),
          padding: padding,
          child: Center(
            child: DefaultTextStyle(
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                child: child),
          ),
        ),
      ),
    );
  }
}
