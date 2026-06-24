import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class ChildMapMarker extends StatelessWidget {
  final String initials;
  final bool hasAlert;

  const ChildMapMarker({
    super.key,
    required this.initials,
    required this.hasAlert,
  });

  @override
  Widget build(BuildContext context) {
    final markerColor = hasAlert ? AppColors.danger : AppColors.primary;
    
    return Stack(
      alignment: Alignment.center,
      children: [
        // Pulsing background ring
        _PulsingRing(color: markerColor),
        // Pin base
        Icon(
          Icons.pin_drop_rounded,
          color: markerColor,
          size: 45,
        ),
        // Child avatar initials inside the pin
        Positioned(
          top: 6,
          child: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initials,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: markerColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PulsingRing extends StatefulWidget {
  final Color color;

  const _PulsingRing({required this.color});

  @override
  State<_PulsingRing> createState() => _PulsingRingState();
}

class _PulsingRingState extends State<_PulsingRing> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 50 * _controller.value,
          height: 50 * _controller.value,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.color.withOpacity(1.0 - _controller.value),
              width: 2,
            ),
          ),
        );
      },
    );
  }
}
