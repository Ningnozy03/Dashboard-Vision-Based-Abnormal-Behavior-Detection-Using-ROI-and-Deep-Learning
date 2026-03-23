import 'package:flutter/material.dart';

class DigitalPtzView extends StatefulWidget {
  final Widget streamWidget; // widget ที่แสดง /stream ของน้อง
  const DigitalPtzView({super.key, required this.streamWidget});

  @override
  State<DigitalPtzView> createState() => _DigitalPtzViewState();
}

class _DigitalPtzViewState extends State<DigitalPtzView> {
  final TransformationController _tc = TransformationController();

  static const double _minScale = 1.0;
  static const double _maxScale = 4.0;

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  void _reset() {
    _tc.value = Matrix4.identity();
    setState(() {});
  }

  void _zoom(double factor) {
    final m = _tc.value.clone();
    // ซูมจาก "กลางจอ"
    m.scale(factor);
    // จำกัด scale
    final currentScale = _getScale(m);
    if (currentScale < _minScale || currentScale > _maxScale) return;

    _tc.value = m;
    setState(() {});
  }

  double _getScale(Matrix4 m) {
    // โดยมาก scale จะอยู่ที่ entry(0,0)
    return m.storage[0];
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        InteractiveViewer(
          transformationController: _tc,
          minScale: _minScale,
          maxScale: _maxScale,
          constrained: true, // 🔥 เปลี่ยนเป็น true
          boundaryMargin: const EdgeInsets.all(80),

          child: SizedBox.expand(
            // 🔥 บังคับขนาด
            child: widget.streamWidget,
          ),
        ),

        // แถบปุ่มคุม
        Positioned(
          right: 12,
          bottom: 12,
          child: Column(
            children: [
              FloatingActionButton(
                heroTag: "zoomIn",
                onPressed: () => _zoom(1.15),
                child: const Icon(Icons.add),
              ),
              const SizedBox(height: 10),
              FloatingActionButton(
                heroTag: "zoomOut",
                onPressed: () => _zoom(1 / 1.15),
                child: const Icon(Icons.remove),
              ),
              const SizedBox(height: 10),
              FloatingActionButton(
                heroTag: "reset",
                onPressed: _reset,
                child: const Icon(Icons.center_focus_strong),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
