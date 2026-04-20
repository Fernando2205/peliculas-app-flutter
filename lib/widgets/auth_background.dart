import 'dart:ui';

import 'package:flutter/material.dart';

class AuthBackgroundScaffold extends StatelessWidget {
  const AuthBackgroundScaffold({
    super.key,
    required this.child,
    this.backgroundColor = const Color(0xFF02111B),
    this.primaryGlowColor = const Color(0xFFA78BFA),
    this.secondaryGlowColor = const Color(0xFF22D3EE),
    this.scrollPhysics = const BouncingScrollPhysics(),
  });

  final Widget child;
  final Color backgroundColor;
  final Color primaryGlowColor;
  final Color secondaryGlowColor;
  final ScrollPhysics scrollPhysics;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -100,
            left: -50,
            child: _GlowCircle(
              color: primaryGlowColor.withValues(alpha: 0.15),
              shadowColor: primaryGlowColor.withValues(alpha: 0.3),
              width: 300,
              height: 300,
              blurRadius: 100,
              spreadRadius: 80,
            ),
          ),
          Positioned(
            bottom: -50,
            right: -80,
            child: _GlowCircle(
              color: secondaryGlowColor.withValues(alpha: 0.1),
              shadowColor: secondaryGlowColor.withValues(alpha: 0.2),
              width: 250,
              height: 250,
              blurRadius: 80,
              spreadRadius: 60,
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: const SizedBox(),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: scrollPhysics,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: child,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({
    required this.color,
    required this.shadowColor,
    required this.width,
    required this.height,
    required this.blurRadius,
    required this.spreadRadius,
  });

  final Color color;
  final Color shadowColor;
  final double width;
  final double height;
  final double blurRadius;
  final double spreadRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: blurRadius,
            spreadRadius: spreadRadius,
          ),
        ],
      ),
    );
  }
}
