import 'package:flutter/material.dart';

class BeforeAfterSlider extends StatefulWidget {
  final Widget beforeImage;
  final Widget afterImage;
  final double initialPosition;

  const BeforeAfterSlider({
    super.key,
    required this.beforeImage,
    required this.afterImage,
    this.initialPosition = 0.5,
  });

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  late double _position;

  @override
  void initState() {
    super.initState();
    _position = widget.initialPosition;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _position += details.delta.dx / width;
              _position = _position.clamp(0.0, 1.0);
            });
          },
          child: Stack(
            children: [
              // After image (background)
              SizedBox(
                width: width,
                height: height,
                child: widget.afterImage,
              ),
              // Before image (clipped)
              ClipRect(
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: _position,
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: widget.beforeImage,
                  ),
                ),
              ),
              // Slider line and thumb
              Positioned(
                left: width * _position - 15,
                top: 0,
                bottom: 0,
                child: _buildSliderThumb(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSliderThumb() {
    return Container(
      width: 30,
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Center(
        child: Container(
          height: double.infinity,
          width: 4,
          color: Colors.white,
          child: Center(
            child: Container(
              height: 30,
              width: 30,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
                ],
              ),
              child: const Icon(Icons.swap_horiz, size: 20, color: Colors.black54),
            ),
          ),
        ),
      ),
    );
  }
}
