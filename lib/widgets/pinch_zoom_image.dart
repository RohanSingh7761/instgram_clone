import 'package:flutter/material.dart';

/// Wraps any widget with pinch-to-zoom behaviour.
/// When the user pinches, an overlay appears that scales over all other UI.
/// Releasing the gesture animates the overlay back to 1× and removes it.
class PinchZoomImage extends StatefulWidget {
  const PinchZoomImage({super.key, required this.child});

  final Widget child;

  @override
  State<PinchZoomImage> createState() => _PinchZoomImageState();
}

class _PinchZoomImageState extends State<PinchZoomImage>
    with SingleTickerProviderStateMixin {
  // The key we use to find the widget's position on screen.
  final GlobalKey _childKey = GlobalKey();

  late final AnimationController _animController;
  late Animation<double> _scaleAnimation;

  OverlayEntry? _overlayEntry;
  double _scale = 1.0;
  Offset _focalPointScene = Offset.zero; // focal point in local widget coords
  Rect _widgetRect = Rect.zero;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    _animController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Overlay helpers
  // ---------------------------------------------------------------------------

  void _insertOverlay(double initialScale) {
    _overlayEntry?.remove();
    _overlayEntry = OverlayEntry(builder: (_) => _OverlayZoom(
      rect: _widgetRect,
      scale: _scale,
      focalPoint: _focalPointScene,
      child: widget.child,
    ));
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _rebuildOverlay() => _overlayEntry?.markNeedsBuild();

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  // ---------------------------------------------------------------------------
  // Gesture callbacks
  // ---------------------------------------------------------------------------

  void _onScaleStart(ScaleStartDetails details) {
    if (details.pointerCount < 2) return;

    // Measure the widget's screen rect
    final box =
        _childKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final topLeft = box.localToGlobal(Offset.zero);
    _widgetRect = topLeft & box.size;
    _scale = 1.0;
    _focalPointScene = details.focalPoint;
    _insertOverlay(_scale);
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (_overlayEntry == null) return;
    _scale = details.scale.clamp(1.0, 4.0);
    _focalPointScene = details.focalPoint;
    _rebuildOverlay();
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (_overlayEntry == null) return;
    // Animate scale back to 1.0
    _scaleAnimation = Tween<double>(begin: _scale, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );
    _animController.forward(from: 0).then((_) {
      _removeOverlay();
      _scale = 1.0;
    });
    // Continuously rebuild overlay during animation
    _scaleAnimation.addListener(() {
      (_overlayEntry?.builder != null) ? _rebuildOverlay() : null;
      if (_animController.isCompleted) _removeOverlay();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onScaleEnd: _onScaleEnd,
      child: KeyedSubtree(key: _childKey, child: widget.child),
    );
  }
}

// ---------------------------------------------------------------------------
// The actual overlay widget drawn on top of everything
// ---------------------------------------------------------------------------

class _OverlayZoom extends StatelessWidget {
  const _OverlayZoom({
    required this.rect,
    required this.scale,
    required this.focalPoint,
    required this.child,
  });

  final Rect rect;
  final double scale;
  final Offset focalPoint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Translate so the focal point stays under the user's fingers
    final dx = focalPoint.dx - rect.center.dx;
    final dy = focalPoint.dy - rect.center.dy;
    final translateX = dx * (1 - 1 / scale);
    final translateY = dy * (1 - 1 / scale);

    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            // Dim the background
            AnimatedOpacity(
              opacity: ((scale - 1) / 3).clamp(0.0, 0.7),
              duration: Duration.zero,
              child: Container(color: Colors.black),
            ),
            // Zoomed image
            Positioned(
              left: rect.left,
              top: rect.top,
              width: rect.width,
              height: rect.height,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..translateByDouble(translateX, translateY, 0, 1.0)
                  ..scaleByDouble(scale, scale, 1.0, 1.0),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
