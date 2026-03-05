import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const VolumeApp());
}

class VolumeApp extends StatelessWidget {
  const VolumeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Volume Bangun Ruang",
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
      ),
      home: const HomePage(),
    );
  }
}

enum Bangun { kubus, tabung, bola }

extension BangunExt on Bangun {
  String get label {
    switch (this) {
      case Bangun.kubus: return 'Kubus';
      case Bangun.tabung: return 'Tabung';
      case Bangun.bola: return 'Bola';
    }
  }

  String get formula {
    switch (this) {
      case Bangun.kubus: return 'V = s³';
      case Bangun.tabung: return 'V = π × r² × t';
      case Bangun.bola: return 'V = ⁴⁄₃ × π × r³';
    }
  }

  Color get color {
    switch (this) {
      case Bangun.kubus: return const Color(0xFF7C3AED);
      case Bangun.tabung: return const Color(0xFF0EA5E9);
      case Bangun.bola: return const Color(0xFFEC4899);
    }
  }

  Color get colorLight {
    switch (this) {
      case Bangun.kubus: return const Color(0xFFA78BFA);
      case Bangun.tabung: return const Color(0xFF38BDF8);
      case Bangun.bola: return const Color(0xFFF9A8D4);
    }
  }

  Color get colorBg => Color.fromARGB(77, _r(color), _g(color), _b(color));
  Color get colorBorder => Color.fromARGB(102, _r(color), _g(color), _b(color));
  Color get colorShadow => Color.fromARGB(128, _r(color), _g(color), _b(color));

  int _r(Color c) => (c.value >> 16) & 0xFF;
  int _g(Color c) => (c.value >> 8) & 0xFF;
  int _b(Color c) => c.value & 0xFF;
}

const w06  = Color(0x0FFFFFFF);
const w08  = Color(0x14FFFFFF);
const w12  = Color(0x1FFFFFFF);
const w20  = Color(0x33FFFFFF);
const w30  = Color(0x4DFFFFFF);
const w40  = Color(0x66FFFFFF);
const w50  = Color(0x80FFFFFF);
const w54  = Color(0x8AFFFFFF);
const wBg  = Color(0x0DFFFFFF);
const black30 = Color(0x4D000000);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  Bangun _selected = Bangun.kubus;

  final _sisiCtrl   = TextEditingController();
  final _jariCtrl   = TextEditingController();
  final _tinggiCtrl = TextEditingController();

  double _hasil = 0;
  bool _hasResult = false;

  late AnimationController _shapeAnim;
  late AnimationController _resultAnim;
  late Animation<double> _resultScale;
  late Animation<double> _shapeSpin;

  @override
  void initState() {
    super.initState();
    _shapeAnim = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _resultAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _resultScale = CurvedAnimation(parent: _resultAnim, curve: Curves.elasticOut);
    _shapeSpin = Tween<double>(begin: 0, end: 2 * math.pi)
        .animate(CurvedAnimation(parent: _shapeAnim, curve: Curves.linear));
  }

  @override
  void dispose() {
    _shapeAnim.dispose();
    _resultAnim.dispose();
    _sisiCtrl.dispose();
    _jariCtrl.dispose();
    _tinggiCtrl.dispose();
    super.dispose();
  }

  void _selectBangun(Bangun b) => setState(() { _selected = b; _reset(); });

  void _reset() {
    _sisiCtrl.clear(); _jariCtrl.clear(); _tinggiCtrl.clear();
    _hasil = 0; _hasResult = false; _resultAnim.reset();
  }

  void _hitung() {
    double result = 0;
    if (_selected == Bangun.kubus) {
      final s = double.tryParse(_sisiCtrl.text) ?? 0;
      result = s * s * s;
    } else if (_selected == Bangun.tabung) {
      final r = double.tryParse(_jariCtrl.text) ?? 0;
      final t = double.tryParse(_tinggiCtrl.text) ?? 0;
      result = math.pi * r * r * t;
    } else {
      final r = double.tryParse(_jariCtrl.text) ?? 0;
      result = (4 / 3) * math.pi * r * r * r;
    }
    setState(() { _hasil = result; _hasResult = true; });
    _resultAnim.forward(from: 0);
    FocusScope.of(context).unfocus();
  }

  Widget _buildInput(String label, TextEditingController ctrl, {String? suffix}) {
    return Container(
      decoration: BoxDecoration(
        color: w06,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: w12),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: w50),
          suffixText: suffix,
          suffixStyle: TextStyle(color: _selected.colorLight),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          focusedBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
        ),
        cursorColor: _selected.colorLight,
      ),
    );
  }

  Widget _inputForm() {
    if (_selected == Bangun.kubus) return _buildInput('Panjang Sisi', _sisiCtrl, suffix: 'cm');
    if (_selected == Bangun.tabung) {
      return Column(children: [
        _buildInput('Jari-jari', _jariCtrl, suffix: 'cm'),
        const SizedBox(height: 12),
        _buildInput('Tinggi', _tinggiCtrl, suffix: 'cm'),
      ]);
    }
    return _buildInput('Jari-jari', _jariCtrl, suffix: 'cm');
  }

  Widget _shapeVisual() {
    return AnimatedBuilder(
      animation: _shapeSpin,
      builder: (_, __) => SizedBox(
        width: 100, height: 100,
        child: CustomPaint(painter: _ShapePainter(bangun: _selected, angle: _shapeSpin.value)),
      ),
    );
  }

  Widget _tabButton(Bangun b) {
    final sel = _selected == b;
    return GestureDetector(
      onTap: () => _selectBangun(b),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: sel ? b.color : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          boxShadow: sel ? [BoxShadow(color: b.colorShadow, blurRadius: 16, offset: const Offset(0, 4))] : [],
        ),
        child: Text(b.label, textAlign: TextAlign.center,
          style: TextStyle(
            color: sel ? Colors.white : w54,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // Header
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: w08, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.calculate_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 14),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Kalkulator Volume',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  Text('Bangun Ruang 3D', style: TextStyle(color: w40, fontSize: 12)),
                ]),
              ]),

              const SizedBox(height: 28),

              // Tab selector
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: wBg,
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(color: w08),
                ),
                child: Row(
                  children: Bangun.values.map((b) => Expanded(child: _tabButton(b))).toList(),
                ),
              ),

              const SizedBox(height: 28),

              // Shape card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [_selected.colorBg, _selected.colorBorder],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _selected.colorBorder, width: 1.5),
                ),
                child: Row(children: [
                  _shapeVisual(),
                  const SizedBox(width: 20),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_selected.label,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: black30, borderRadius: BorderRadius.circular(8)),
                      child: Text(_selected.formula,
                          style: TextStyle(color: _selected.colorLight, fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ]),
              ),

              const SizedBox(height: 22),

              const Text('Masukkan Nilai',
                  style: TextStyle(color: w50, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const SizedBox(height: 10),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: KeyedSubtree(key: ValueKey(_selected), child: _inputForm()),
              ),

              const SizedBox(height: 20),

              // Hitung button
              SizedBox(
                width: double.infinity, height: 56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [_selected.color, _selected.colorLight]),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: _selected.colorShadow, blurRadius: 20, offset: const Offset(0, 6))],
                  ),
                  child: ElevatedButton(
                    onPressed: _hitung,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
                      SizedBox(width: 8),
                      Text('Hitung Volume',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Result card
              ScaleTransition(
                scale: _hasResult ? _resultScale : const AlwaysStoppedAnimation(1.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                  decoration: BoxDecoration(
                    color: wBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _hasResult ? _selected.colorBorder : w08,
                      width: 1.5,
                    ),
                  ),
                  child: Column(children: [
                    const Text('HASIL VOLUME',
                        style: TextStyle(color: w40, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2)),
                    const SizedBox(height: 12),
                    _hasResult
                        ? Column(children: [
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(children: [
                          TextSpan(
                            text: _hasil.toStringAsFixed(2),
                            style: TextStyle(color: _selected.colorLight, fontSize: 42,
                                fontWeight: FontWeight.w800, letterSpacing: -1),
                          ),
                          const TextSpan(
                            text: ' cm³',
                            style: TextStyle(color: w40, fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 8),
                      Text(_selected.formula, style: const TextStyle(color: w30, fontSize: 13)),
                    ])
                        : const Text('—', style: TextStyle(color: w20, fontSize: 42, fontWeight: FontWeight.w300)),
                  ]),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  final Bangun bangun;
  final double angle;
  _ShapePainter({required this.bangun, required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final int cr = (bangun.color.value >> 16) & 0xFF;
    final int cg = (bangun.color.value >> 8) & 0xFF;
    final int cb = bangun.color.value & 0xFF;
    final int lr = (bangun.colorLight.value >> 16) & 0xFF;
    final int lg = (bangun.colorLight.value >> 8) & 0xFF;
    final int lb = bangun.colorLight.value & 0xFF;

    final paintFill = Paint()
      ..color = Color.fromARGB(64, cr, cg, cb)
      ..style = PaintingStyle.fill;

    final paintStroke = Paint()
      ..color = bangun.colorLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final paintDash = Paint()
      ..color = Color.fromARGB(102, lr, lg, lb)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    if (bangun == Bangun.kubus) {
      _drawCube(canvas, cx, cy, 32, angle, paintFill, paintStroke);
    } else if (bangun == Bangun.tabung) {
      _drawCylinder(canvas, cx, cy, 28, 36, angle, paintFill, paintStroke, paintDash);
    } else {
      _drawSphere(canvas, cx, cy, 34, angle, paintStroke, lr, lg, lb, cr, cg, cb);
    }
  }

  void _drawCube(Canvas canvas, double cx, double cy, double s, double angle, Paint fill, Paint stroke) {
    final cos = math.cos(angle * 0.3);
    final sin = math.sin(angle * 0.3);
    final verts = [
      [-s,-s,-s],[s,-s,-s],[s,s,-s],[-s,s,-s],
      [-s,-s, s],[s,-s, s],[s,s, s],[-s,s, s],
    ];
    Offset proj(List<double> v) {
      final x = v[0]*cos - v[2]*sin;
      final z = v[0]*sin + v[2]*cos;
      return Offset(cx+x, cy+v[1]+z*0.4);
    }
    final pts = verts.map(proj).toList();
    for (var f in [[0,1,2,3],[4,5,6,7],[1,5,6,2],[3,2,6,7]]) {
      canvas.drawPath(Path()
        ..moveTo(pts[f[0]].dx, pts[f[0]].dy)
        ..lineTo(pts[f[1]].dx, pts[f[1]].dy)
        ..lineTo(pts[f[2]].dx, pts[f[2]].dy)
        ..lineTo(pts[f[3]].dx, pts[f[3]].dy)
        ..close(), fill);
    }
    for (var e in [[0,1],[1,2],[2,3],[3,0],[4,5],[5,6],[6,7],[7,4],[0,4],[1,5],[2,6],[3,7]]) {
      canvas.drawLine(pts[e[0]], pts[e[1]], stroke);
    }
  }

  void _drawCylinder(Canvas canvas, double cx, double cy, double r, double h,
      double angle, Paint fill, Paint stroke, Paint dash) {
    final cosT = math.cos(angle * 0.4).abs();
    final topC = Offset(cx, cy - h/2);
    final botC = Offset(cx, cy + h/2);
    final topR = Rect.fromCenter(center: topC, width: r*2, height: r*cosT*1.2+6);
    final botR = Rect.fromCenter(center: botC, width: r*2, height: r*cosT*1.2+6);
    canvas.drawPath(Path()
      ..moveTo(cx-r, cy-h/2)..lineTo(cx-r, cy+h/2)
      ..arcTo(botR, math.pi, math.pi, false)
      ..lineTo(cx+r, cy-h/2)
      ..arcTo(topR, 0, -math.pi, false)..close(), fill);
    canvas.drawOval(botR, fill); canvas.drawOval(botR, stroke);
    canvas.drawLine(Offset(cx-r, cy-h/2), Offset(cx-r, cy+h/2), stroke);
    canvas.drawLine(Offset(cx+r, cy-h/2), Offset(cx+r, cy+h/2), stroke);
    canvas.drawOval(topR, fill); canvas.drawOval(topR, stroke);
    const dl = 4.0, gl = 3.0;
    final cnt = ((botC.dy - topC.dy)/(dl+gl)).floor();
    for (int i = 0; i < cnt; i++) {
      final y0 = topC.dy + i*(dl+gl);
      canvas.drawLine(Offset(cx, y0), Offset(cx, y0+dl), dash);
    }
  }

  void _drawSphere(Canvas canvas, double cx, double cy, double r, double angle,
      Paint stroke, int lr, int lg, int lb, int cr, int cg, int cb) {
    final center = Offset(cx, cy);
    canvas.drawCircle(center, r, Paint()
      ..shader = RadialGradient(
        colors: [Color.fromARGB(128, lr, lg, lb), Color.fromARGB(26, cr, cg, cb)],
      ).createShader(Rect.fromCircle(center: center, radius: r)));
    canvas.drawCircle(center, r, stroke);
    for (int i = -1; i <= 1; i++) {
      final yOff = i * r * 0.5;
      final rr = math.sqrt(math.max(0, r*r - yOff*yOff));
      if (rr > 2) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy+yOff), width: rr*2, height: rr*0.35),
          Paint()..color = Color.fromARGB(77, lr, lg, lb)..style = PaintingStyle.stroke..strokeWidth = 1,
        );
      }
    }
    canvas.drawOval(
      Rect.fromCenter(center: center, width: r*2*math.cos(angle).abs()+2, height: r*2),
      Paint()..color = Color.fromARGB(102, lr, lg, lb)..style = PaintingStyle.stroke..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _ShapePainter old) => old.bangun != bangun || old.angle != angle;
}