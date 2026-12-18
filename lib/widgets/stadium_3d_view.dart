import '../core/update_text.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/seat.dart';

// ---------------------------------------------------------------- 3D math
// Hand-written so it has no dependency on an external 3D package.

class _Vec3 {
  const _Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  _Vec3 operator -(_Vec3 o) => _Vec3(x - o.x, y - o.y, z - o.z);
  _Vec3 operator +(_Vec3 o) => _Vec3(x + o.x, y + o.y, z + o.z);

  double dot(_Vec3 o) => x * o.x + y * o.y + z * o.z;

  _Vec3 cross(_Vec3 o) =>
      _Vec3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);

  double get length => math.sqrt(x * x + y * y + z * z);

  _Vec3 get normalized {
    final l = length;
    return l == 0 ? this : _Vec3(x / l, y / l, z / l);
  }
}

/// A simple pinhole camera: builds its own look-at basis from [eye]/[target]
/// and projects world points to 2D screen points.
class _Camera {
  _Camera({
    required this.eye,
    required this.target,
    required this.fovY,
    required this.aspect,
    required this.near,
  }) {
    final forward = (target - eye).normalized;
    const worldUp = _Vec3(0, 1, 0);
    var right = forward.cross(worldUp);
    if (right.length < 1e-6) right = const _Vec3(1, 0, 0);
    right = right.normalized;
    final up = right.cross(forward).normalized;
    _right = right;
    _up = up;
    _forward = forward;
  }

  final _Vec3 eye;
  final _Vec3 target;
  final double fovY;
  final double aspect;
  final double near;

  late final _Vec3 _right;
  late final _Vec3 _up;
  late final _Vec3 _forward;

  _Vec3 _toViewSpace(_Vec3 world) {
    final rel = world - eye;
    return _Vec3(rel.dot(_right), rel.dot(_up), rel.dot(_forward));
  }

  /// Screen point for [world] inside a canvas of [size], or null if the
  /// point is behind the camera (it is then simply left out of the frame).
  Offset? project(_Vec3 world, Size size) {
    final v = _toViewSpace(world);
    if (v.z <= near) return null;
    final f = 1 / math.tan(fovY / 2);
    final ndcX = (f / aspect) * v.x / v.z;
    final ndcY = f * v.y / v.z;
    final sx = (ndcX * 0.5 + 0.5) * size.width;
    final sy = (1 - (ndcY * 0.5 + 0.5)) * size.height;
    return Offset(sx, sy);
  }

  double viewDepth(_Vec3 world) => _toViewSpace(world).z;
}

// --------------------------------------------------------------- the model

class _ZonePanel {
  _ZonePanel(this.section, this.corners)
    : center = _average(corners),
      normal = _computeNormal(corners);

  final StadiumSection section;
  final List<_Vec3> corners; // 4 planar points
  final _Vec3 center;
  final _Vec3 normal; // points toward the pitch

  static _Vec3 _average(List<_Vec3> c) {
    var sx = 0.0, sy = 0.0, sz = 0.0;
    for (final p in c) {
      sx += p.x;
      sy += p.y;
      sz += p.z;
    }
    return _Vec3(sx / c.length, sy / c.length, sz / c.length);
  }

  static _Vec3 _computeNormal(List<_Vec3> c) {
    final n = (c[1] - c[0]).cross(c[3] - c[0]).normalized;
    final towardCentre = const _Vec3(0, 0, 0) - _average(c);
    return n.dot(towardCentre) < 0 ? _Vec3(-n.x, -n.y, -n.z) : n;
  }
}

/// A simplified box-shaped stadium: a rectangular pitch with four raked
/// stands around it, each split into the real zones.
class _StadiumModel {
  _StadiumModel() {
    _build();
  }

  static const double _pitchHalfW = 0.55;
  static const double _pitchHalfL = 0.85;
  static const double _standHeight = 0.42;
  static const double _standDepth = 0.30;

  static const List<String> north = [
    'L',
    'M',
    'M1',
    'N',
    'N1',
    'O',
    'O1',
    'P',
    'P1',
    'Q',
    'R',
  ];
  static const List<String> east = ['S', 'S1', 'T', 'U', 'U1', 'V'];
  static const List<String> south = [
    'W',
    'A',
    'A1',
    'B',
    'B1',
    'C',
    'D',
    'D1',
    'E',
    'E1',
    'F',
    'G',
  ];
  static const List<String> west = ['H', 'H1', 'I', 'J', 'J1', 'K'];

  final List<_ZonePanel> panels = [];
  late final List<_Vec3> pitchCorners;

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  void _addRun(
    List<String> ids,
    _Vec3 Function(double t0, double t1, int corner) corner,
  ) {
    for (var i = 0; i < ids.length; i++) {
      final t0 = i / ids.length;
      final t1 = (i + 1) / ids.length;
      final corners = [for (var k = 0; k < 4; k++) corner(t0, t1, k)];
      panels.add(_ZonePanel(StadiumSection.byId(ids[i]), corners));
    }
  }

  void _build() {
    pitchCorners = [
      const _Vec3(-_pitchHalfW, 0, -_pitchHalfL),
      const _Vec3(_pitchHalfW, 0, -_pitchHalfL),
      const _Vec3(_pitchHalfW, 0, _pitchHalfL),
      const _Vec3(-_pitchHalfW, 0, _pitchHalfL),
    ];

    _addRun(north, (t0, t1, k) {
      final x0 = _lerp(-_pitchHalfW, _pitchHalfW, t0);
      final x1 = _lerp(-_pitchHalfW, _pitchHalfW, t1);
      switch (k) {
        case 0:
          return _Vec3(x0, 0, -_pitchHalfL);
        case 1:
          return _Vec3(x1, 0, -_pitchHalfL);
        case 2:
          return _Vec3(x1, _standHeight, -_pitchHalfL - _standDepth);
        default:
          return _Vec3(x0, _standHeight, -_pitchHalfL - _standDepth);
      }
    });

    _addRun(south, (t0, t1, k) {
      final x0 = _lerp(-_pitchHalfW, _pitchHalfW, t0);
      final x1 = _lerp(-_pitchHalfW, _pitchHalfW, t1);
      switch (k) {
        case 0:
          return _Vec3(x0, 0, _pitchHalfL);
        case 1:
          return _Vec3(x1, 0, _pitchHalfL);
        case 2:
          return _Vec3(x1, _standHeight, _pitchHalfL + _standDepth);
        default:
          return _Vec3(x0, _standHeight, _pitchHalfL + _standDepth);
      }
    });

    _addRun(east, (t0, t1, k) {
      final z0 = _lerp(-_pitchHalfL, _pitchHalfL, t0);
      final z1 = _lerp(-_pitchHalfL, _pitchHalfL, t1);
      switch (k) {
        case 0:
          return _Vec3(_pitchHalfW, 0, z0);
        case 1:
          return _Vec3(_pitchHalfW, 0, z1);
        case 2:
          return _Vec3(_pitchHalfW + _standDepth, _standHeight, z1);
        default:
          return _Vec3(_pitchHalfW + _standDepth, _standHeight, z0);
      }
    });

    _addRun(west, (t0, t1, k) {
      final z0 = _lerp(-_pitchHalfL, _pitchHalfL, t0);
      final z1 = _lerp(-_pitchHalfL, _pitchHalfL, t1);
      switch (k) {
        case 0:
          return _Vec3(-_pitchHalfW, 0, z0);
        case 1:
          return _Vec3(-_pitchHalfW, 0, z1);
        case 2:
          return _Vec3(-_pitchHalfW - _standDepth, _standHeight, z1);
        default:
          return _Vec3(-_pitchHalfW - _standDepth, _standHeight, z0);
      }
    });
  }
}

// -------------------------------------------------------------- the widget

class _Projected {
  _Projected(this.section, this.path, this.depth);

  /// Null for the pitch (not tappable).
  final StadiumSection? section;
  final Path path;
  final double depth;
}

/// A real, rotatable 3D stadium: drag to spin and tilt, pinch to zoom, tap
/// a stand to select it. Built from simple flat panels, not a textured model.
class Stadium3DView extends StatefulWidget {
  const Stadium3DView({
    super.key,
    required this.selectedZoneId,
    required this.availableIn,
    required this.onZoneTap,
  });

  final String? selectedZoneId;
  final int Function(StadiumSection section) availableIn;
  final ValueChanged<StadiumSection> onZoneTap;

  @override
  State<Stadium3DView> createState() => _Stadium3DViewState();
}

class _Stadium3DViewState extends State<Stadium3DView> {
  final _StadiumModel _model = _StadiumModel();

  static const double _defaultYaw = math.pi * 0.25;
  static const double _defaultElevation = math.pi * 0.32;
  static const double _defaultDistance = 2.1;

  static const double _minElevation = math.pi * 0.06;
  static const double _maxElevation = math.pi * 0.46;
  static const double _minDistance = 1.1;
  static const double _maxDistance = 3.2;

  double _yaw = _defaultYaw;
  double _elevation = _defaultElevation;
  double _distance = _defaultDistance;

  Offset? _lastFocal;
  double _lastScale = 1;

  List<_Projected> _projectedBackToFront = const [];

  void _resetView() {
    setState(() {
      _yaw = _defaultYaw;
      _elevation = _defaultElevation;
      _distance = _defaultDistance;
    });
  }

  void _onScaleStart(ScaleStartDetails details) {
    _lastFocal = details.focalPoint;
    _lastScale = 1;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final last = _lastFocal;
    setState(() {
      if (last != null) {
        final delta = details.focalPoint - last;
        _yaw -= delta.dx * 0.01;
        _elevation = (_elevation + delta.dy * 0.01).clamp(
          _minElevation,
          _maxElevation,
        );
      }
      _lastFocal = details.focalPoint;

      final scaleDelta = details.scale / _lastScale;
      _lastScale = details.scale;
      _distance = (_distance / scaleDelta).clamp(_minDistance, _maxDistance);
    });
  }

  _Camera _buildCamera(Size size) {
    final eye = _Vec3(
      _distance * math.cos(_elevation) * math.sin(_yaw),
      _distance * math.sin(_elevation),
      _distance * math.cos(_elevation) * math.cos(_yaw),
    );
    return _Camera(
      eye: eye,
      target: const _Vec3(0, 0.12, 0),
      fovY: math.pi / 4,
      aspect: size.width / size.height,
      near: 0.05,
    );
  }

  List<_Projected> _project(_Camera camera, Size size) {
    final items = <_Projected>[];

    final pitchScreen = <Offset>[];
    var pitchVisible = true;
    for (final corner in _model.pitchCorners) {
      final p = camera.project(corner, size);
      if (p == null) {
        pitchVisible = false;
        break;
      }
      pitchScreen.add(p);
    }
    if (pitchVisible) {
      final depth =
          _model.pitchCorners.map(camera.viewDepth).reduce((a, b) => a + b) / 4;
      items.add(_Projected(null, Path()..addPolygon(pitchScreen, true), depth));
    }

    for (final panel in _model.panels) {
      // Back-face cull: only this zone's seat-facing side is drawn/tappable.
      final toCamera = camera.eye - panel.center;
      if (panel.normal.dot(toCamera) <= 0) continue;

      final screen = <Offset>[];
      var visible = true;
      for (final corner in panel.corners) {
        final p = camera.project(corner, size);
        if (p == null) {
          visible = false;
          break;
        }
        screen.add(p);
      }
      if (!visible) continue;

      final depth =
          panel.corners.map(camera.viewDepth).reduce((a, b) => a + b) / 4;
      items.add(
        _Projected(panel.section, Path()..addPolygon(screen, true), depth),
      );
    }

    // Farthest first, so nearer panels paint over farther ones.
    items.sort((a, b) => b.depth.compareTo(a.depth));
    return items;
  }

  void _handleTap(TapUpDetails details) {
    for (final item in _projectedBackToFront.reversed) {
      if (item.section != null && item.path.contains(details.localPosition)) {
        widget.onZoneTap(item.section!);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 1.4,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                final camera = _buildCamera(size);
                _projectedBackToFront = _project(camera, size);

                return GestureDetector(
                  onScaleStart: _onScaleStart,
                  onScaleUpdate: _onScaleUpdate,
                  onTapUp: _handleTap,
                  child: CustomPaint(
                    size: size,
                    painter: _Stadium3DPainter(
                      items: _projectedBackToFront,
                      selectedZoneId: widget.selectedZoneId,
                      availableIn: widget.availableIn,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Expanded(
                child: UpdateText(
                  'Drag to rotate • Pinch to zoom',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              IconButton(
                tooltip: local(context,'Reset view'),
                icon: const Icon(Icons.replay, size: 18),
                onPressed: _resetView,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stadium3DPainter extends CustomPainter {
  _Stadium3DPainter({
    required this.items,
    required this.selectedZoneId,
    required this.availableIn,
  });

  final List<_Projected> items;
  final String? selectedZoneId;
  final int Function(StadiumSection) availableIn;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF14161A),
    );

    for (final item in items) {
      final section = item.section;
      if (section == null) {
        canvas.drawPath(item.path, Paint()..color = const Color(0xFF2F9E44));
        canvas.drawPath(
          item.path,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
        continue;
      }

      final isSelected = section.id == selectedZoneId;
      final left = availableIn(section);
      final soldOut = left <= 0;

      final Color fill;
      if (soldOut) {
        fill = const Color(0xFF3A3D42);
      } else if (isSelected) {
        fill = section.color;
      } else {
        fill = section.color.withValues(alpha: 0.82);
      }

      canvas.drawPath(item.path, Paint()..color = fill);
      canvas.drawPath(
        item.path,
        Paint()
          ..color = isSelected
              ? Colors.white
              : Colors.black.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 2.5 : 0.6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Stadium3DPainter oldDelegate) => true;
}

class SeatView extends StatefulWidget {
  const SeatView(this.seat, {super.key});
  final Seat seat;
  @override
  State<SeatView> createState() => _SeatViewState();
}

class _SeatViewState extends State<SeatView> {
  final model = _StadiumModel();
  double yaw = 0, tilt = 0, zoom = 1, start = 1;
  @override
  Widget build(BuildContext context) {
    final seat = widget.seat;
    final p = model.panels
        .firstWhere((p) => p.section.id == seat.sectionId)
        .corners;
    final u = (seat.number - .5) / seat.section.seatsPerRow,
        v = (seat.row - .5) / seat.section.rows;
    double axis(double a, double b, double d) => a + (b - a) * u + (d - a) * v;
    final eye = _Vec3(
      axis(p[0].x, p[1].x, p[3].x),
      .035 + p[3].y * v,
      axis(p[0].z, p[1].z, p[3].z),
    );
    final a = math.atan2(-eye.x, -eye.z) + yaw;
    final b =
        (math.atan2(-eye.y, math.sqrt(eye.x * eye.x + eye.z * eye.z)) + tilt)
            .clamp(-1.4, 1.4);
    final target =
        eye +
        _Vec3(
          math.sin(a) * math.cos(b),
          math.sin(b),
          math.cos(a) * math.cos(b),
        );
    return Scaffold(
      backgroundColor: const Color(0xff092333),
      appBar: AppBar(
        title: UpdateText('${seat.sectionId} · ${seat.label}'),
        actions: [
          IconButton(
            tooltip: local(context,'Face pitch'),
            onPressed: () => setState(() {
              yaw = tilt = 0;
              zoom = 1;
            }),
            icon: const Icon(Icons.center_focus_strong),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ClipRect(
                child: GestureDetector(
                  onScaleStart: (_) => start = zoom,
                  onScaleUpdate: (d) => setState(() {
                    yaw -= d.focalPointDelta.dx * .006 / zoom;
                    tilt = (tilt + d.focalPointDelta.dy * .005 / zoom)
                        .clamp(-1.2, 1.2)
                        .toDouble();
                    zoom = (start * d.scale).clamp(.75, 3).toDouble();
                  }),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _SeatPainter(model, eye, target, zoom),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(12),
              child: UpdateText(
                '360° simulation  ·  Drag to look around',
                style: TextStyle(color: Colors.white),
              ),
            ),
            Slider(
              value: zoom,
              min: .75,
              max: 3,
              onChanged: (z) => setState(() => zoom = z),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatPainter extends CustomPainter {
  _SeatPainter(this.model, this.eye, this.target, this.zoom);
  final _StadiumModel model;
  final _Vec3 eye, target;
  final double zoom;
  @override
  void paint(Canvas canvas, Size size) {
    final cam = _Camera(
      eye: eye,
      target: target,
      fovY: 1.32 / zoom,
      aspect: size.aspectRatio,
      near: .001,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff205782), Color(0xffa4e1ed), Color(0xff203947)],
        ).createShader(Offset.zero & size),
    );
    void poly(List<_Vec3> points, Color color, {bool line = false}) {
      final path = <Offset>[];
      var prev = points.last;
      for (final cur in points) {
        final a = cam.viewDepth(prev), b = cam.viewDepth(cur);
        if ((a > .003) != (b > .003)) {
          final t = (.003 - a) / (b - a);
          final d = cur - prev;
          path.add(cam.project(prev + _Vec3(t * d.x, t * d.y, t * d.z), size)!);
        }
        if (b > .003) path.add(cam.project(cur, size)!);
        prev = cur;
      }
      if (path.length >= 3)
        canvas.drawPath(
          Path()..addPolygon(path, true),
          Paint()
            ..color = color
            ..style = line ? PaintingStyle.stroke : PaintingStyle.fill
            ..strokeWidth = 1.6,
        );
    }

    void field(
      double x,
      double z,
      double w,
      double l,
      Color c, {
      bool line = false,
    }) => poly(
      [
        _Vec3(x, 0, z),
        _Vec3(x + w, 0, z),
        _Vec3(x + w, 0, z + l),
        _Vec3(x, 0, z + l),
      ],
      c,
      line: line,
    );
    for (int i = 0; i < 16; i++) {
      field(
        -.55,
        -.85 + i * 1.7 / 16,
        1.1,
        1.7 / 16,
        i.isEven ? const Color(0xff208657) : const Color(0xff25965c),
      );
    }
    field(-.49, -.78, .98, 1.56, Colors.white, line: true);
    field(-.49, 0, .98, .003, Colors.white);
    poly(
      List.generate(
        64,
        (i) => _Vec3(
          .13 * math.cos(i * math.pi / 32),
          0,
          .13 * math.sin(i * math.pi / 32),
        ),
      ),
      Colors.white,
      line: true,
    );
    for (final z in [-.78, .55]) {
      field(-.28, z, .56, .23, Colors.white, line: true);
    }
    for (final z in [-.78, .78]) {
      poly(
        [
          _Vec3(-.06, 0, z),
          _Vec3(-.06, .04, z),
          _Vec3(.06, .04, z),
          _Vec3(.06, 0, z),
        ],
        Colors.white,
        line: true,
      );
    }
    for (final panel in model.panels) {
      final p = panel.corners;
      poly(p, panel.section.color);
      _Vec3 step(int i, double t) {
        final d = p[3 - i] - p[i];
        return p[i] + _Vec3(d.x * t, d.y * t, d.z * t);
      }

      for (var i = 0; i < panel.section.rows; i++) {
        final a = i / panel.section.rows, b = (i + .28) / panel.section.rows;
        poly([step(0, a), step(1, a), step(1, b), step(0, b)], Colors.black38);
      }
      poly(p, Colors.white54, line: true);
    }
  }

  @override
  bool shouldRepaint(_SeatPainter old) => true;
}
