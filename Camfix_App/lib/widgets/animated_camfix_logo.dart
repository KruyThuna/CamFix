import 'package:flutter/material.dart';

import '../theme/app_images.dart';
import '../theme/app_theme.dart';

/// Full CamFix mascot logo with transparent background, smooth spring entrance,
/// and breathing scale animation.
class AnimatedCamFixLogo extends StatefulWidget {
  const AnimatedCamFixLogo({super.key, this.size = 180.0});

  final double size;

  /// Soft light background matching Figma splash screen.
  static const backgroundColor = Color(0xFFEDEDF2);

  @override
  State<AnimatedCamFixLogo> createState() => _AnimatedCamFixLogoState();
}

class _AnimatedCamFixLogoState extends State<AnimatedCamFixLogo>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  late final Animation<double> _entranceScale =
      Tween<double>(begin: 0.82, end: 1.0).animate(
        CurvedAnimation(parent: _entranceController, curve: Curves.easeOutBack),
      );

  late final Animation<double> _entranceOpacity =
      Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _entranceController,
          curve: const Interval(0.0, 0.65, curve: Curves.easeIn),
        ),
      );

  late final Animation<double> _pulseScale = Tween<double>(
    begin: 0.98,
    end: 1.03,
  ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'CamFix Mascot Logo',
      image: true,
      child: FadeTransition(
        opacity: _entranceOpacity,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _entranceController,
              _pulseController,
            ]),
            builder: (context, child) {
              final scale = _entranceScale.value * _pulseScale.value;
              return Transform.scale(scale: scale, child: child);
            },
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: Image.asset(
                AppImages.splashTransparent,
                width: widget.size,
                height: widget.size,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  AppImages.mascotLogo,
                  width: widget.size,
                  height: widget.size,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.handyman_rounded,
                    size: 72,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
