/// MediasfuMotion: the one shared motion layer for MediaSFU surfaces.
///
/// The Flutter twin of the React `MediasfuMotion` module. Tokens (durations,
/// curves, elevations, the focus ring) build on [MediasfuAnimations] so the
/// tour, setup, modals, buttons, the control bar and toasts all move the same
/// way. Widgets here animate transforms and opacity only, own their tickers,
/// sit behind a [RepaintBoundary] where they repeat, and stand still when
/// [MediaQueryData.disableAnimations] is set. Platform-neutral: no dart:io,
/// no web-only APIs.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'mediasfu_animations.dart';

/// Shared motion tokens.
class MsMotion {
  MsMotion._();

  static const Duration press = Duration(milliseconds: 120);
  static const Duration quick = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 240);
  static const Duration emphasis = Duration(milliseconds: 380);
  static const Duration morph = Duration(milliseconds: 480);
  static const Duration exit = Duration(milliseconds: 180);

  /// Same cubic curves as the React tokens.
  static const Curve standard = Cubic(0.65, 0, 0.35, 1);
  static const Curve enter = Cubic(0.16, 1, 0.3, 1);
  static const Curve exitCurve = Cubic(0.7, 0, 0.84, 0);
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1);

  /// Keyboard focus ring, teal on both themes.
  static const Color ring = Color(0xD92DD4BF);

  /// Elevation shadows, levels 1 to 5.
  static List<BoxShadow> elevation(int level, bool isDarkMode) {
    final l = level.clamp(1, 5);
    final a = isDarkMode ? 0.32 + 0.06 * l : 0.08 + 0.03 * l;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: a),
        blurRadius: 6.0 * l + 4,
        offset: Offset(0, 2.0 * l + 1),
        spreadRadius: -1.0 * l,
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: a * 0.5),
        blurRadius: 2,
        offset: const Offset(0, 1),
      ),
    ];
  }

  /// Fallback durations reuse the existing scale where they match.
  static const Duration instant = MediasfuAnimations.instant;
}

/// Whether motion is on: false when the platform asks to reduce motion.
bool msMotionOn(BuildContext context) =>
    !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

/// True when focus came from a keyboard, so a ring should show.
bool msKeyboardFocus() =>
    FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

/// A teal focus ring drawn around [child] while [visible].
class MsFocusRing extends StatelessWidget {
  const MsFocusRing({
    super.key,
    required this.visible,
    required this.child,
    this.radius = 12,
  });

  final bool visible;
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: msMotionOn(context) ? MsMotion.quick : Duration.zero,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius + 2),
        border: Border.all(
          color: visible ? MsMotion.ring : const Color(0x002DD4BF),
          width: 2,
        ),
      ),
      padding: EdgeInsets.zero,
      child: child,
    );
  }
}

/// Modal and sheet entrance: rises in with a fade and a slight scale, once.
/// Under reduced motion the child shows at once.
class MsSurfaceIn extends StatefulWidget {
  const MsSurfaceIn({
    super.key,
    required this.child,
    this.duration = MsMotion.emphasis,
    this.offset = 10,
  });

  final Widget child;
  final Duration duration;

  /// Vertical travel in logical pixels.
  final double offset;

  @override
  State<MsSurfaceIn> createState() => _MsSurfaceInState();
}

class _MsSurfaceInState extends State<MsSurfaceIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (msMotionOn(context)) {
      _c.forward();
    } else {
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CurvedAnimation(parent: _c, curve: MsMotion.enter);
    return AnimatedBuilder(
      animation: t,
      child: widget.child,
      builder: (context, child) {
        final v = t.value;
        if (v >= 1) return child!;
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, widget.offset * (1 - v)),
            child: Transform.scale(scale: 0.96 + 0.04 * v, child: child),
          ),
        );
      },
    );
  }
}

/// A hairline of light along the top edge of a surface.
class MsEdgeLight extends StatelessWidget {
  const MsEdgeLight({super.key, this.inset = 0.14});

  /// Horizontal inset as a fraction of the width, each side.
  final double inset;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: FractionallySizedBox(
        widthFactor: 1 - inset * 2,
        child: Container(
          height: 1,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0x005EEAD4),
                Color(0xBF5EEAD4),
                Color(0x9938BDF8),
                Color(0x0038BDF8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A bar that runs down over [duration], for toasts that hide themselves.
/// Hidden under reduced motion.
class MsTimerBar extends StatelessWidget {
  const MsTimerBar({
    super.key,
    required this.duration,
    this.color = const Color(0xFF2DD4BF),
    this.height = 2,
  });

  final Duration duration;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (!msMotionOn(context) || duration <= Duration.zero) {
      return const SizedBox.shrink();
    }
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 0),
        duration: duration,
        builder: (context, v, _) => Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: v,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(height),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog keyboard handling for overlay modals: focus moves in, Tab stays
/// inside, Escape calls [onDismiss].
class MsDialogScope extends StatelessWidget {
  const MsDialogScope({
    super.key,
    required this.child,
    this.onDismiss,
    this.label,
  });

  final Widget child;
  final VoidCallback? onDismiss;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      scopesRoute: true,
      namesRoute: label != null,
      explicitChildNodes: true,
      label: label,
      // Shortcuts sit above the scope so Escape works whether the scope
      // itself or a control inside it holds focus.
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): ?onDismiss,
        },
        child: FocusScope(
          autofocus: true,
          child: FocusTraversalGroup(child: child),
        ),
      ),
    );
  }
}

/// The shared modal surface: the modal's own scale-in, keyboard handling from
/// [MsDialogScope] (focus moves in, Tab stays inside, Escape closes), and an
/// edge light along the top. Under reduced motion it skips the scale.
class MsModalSurface extends StatelessWidget {
  const MsModalSurface({
    super.key,
    required this.scale,
    required this.child,
    this.onDismiss,
    this.label,
    this.edgeLight = true,
  });

  final Animation<double> scale;
  final Widget child;
  final VoidCallback? onDismiss;
  final String? label;

  /// Off when the child carries an outer margin, so the light would float.
  final bool edgeLight;

  @override
  Widget build(BuildContext context) {
    Widget surface = child;
    if (edgeLight) {
      surface = Stack(
        children: [
          child,
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Align(child: MsEdgeLight()),
          ),
        ],
      );
    }
    if (msMotionOn(context)) {
      surface = ScaleTransition(scale: scale, child: surface);
    }
    return MsDialogScope(onDismiss: onDismiss, label: label, child: surface);
  }
}
