/// Composants d'interface : boutons biseautés, panneaux, écrans, dialogues.
library;

import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/audio.dart';
import 'art.dart';
import 'cards.dart';

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'Outfit',
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(primary: C.blue, secondary: C.violet, error: C.red, surface: C.bg2),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
  return base.copyWith(
    pageTransitionsTheme: PageTransitionsTheme(builders: {for (final p in TargetPlatform.values) p: const _Zoom()}),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: C.blue, selectionHandleColor: C.blue),
  );
}

class _Zoom extends PageTransitionsBuilder {
  const _Zoom();
  @override
  Widget buildTransitions<T>(PageRoute<T> r, BuildContext c, Animation<double> a, Animation<double> b, Widget child) {
    if (app.settings.reduceMotion) return child;
    final k = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: k,
      child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(k), child: child),
    );
  }
}

TextStyle display(double size, {Color color = C.white, double spacing = .5}) => TextStyle(fontFamily: 'Lilita', fontSize: size, height: 1.05, color: color, letterSpacing: spacing);
TextStyle body(double size, {Color color = C.white, FontWeight w = FontWeight.w600}) => TextStyle(fontFamily: 'Outfit', fontSize: size, color: color, fontWeight: w, height: 1.25);

/// Forme signature : deux coins opposés taillés, les deux autres arrondis.
Path shard(Rect r, double cut, [double rad = 10]) {
  final q = min(rad, min(r.width, r.height) / 2), k = min(cut, min(r.width, r.height) / 2);
  return Path()
    ..moveTo(r.left + k, r.top)
    ..lineTo(r.right - q, r.top)
    ..quadraticBezierTo(r.right, r.top, r.right, r.top + q)
    ..lineTo(r.right, r.bottom - k)
    ..lineTo(r.right - k, r.bottom)
    ..lineTo(r.left + q, r.bottom)
    ..quadraticBezierTo(r.left, r.bottom, r.left, r.bottom - q)
    ..lineTo(r.left, r.top + k)
    ..close();
}

class _ShardPainter extends CustomPainter {
  _ShardPainter(this.colors, this.cut, {this.lip = 0, this.border, this.down = 0});
  final List<Color> colors;
  final double cut, lip, down;
  final Color? border;
  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromLTWH(0, down * lip, s.width, s.height - lip);
    if (lip > 0) c.drawPath(shard(Rect.fromLTWH(0, down * lip, s.width, s.height - down * lip), cut), fill(shade(colors.last, -.45)));
    final p = shard(r, cut);
    c.drawPath(p, grad(r, colors, a: Alignment.topCenter, b: Alignment.bottomCenter));
    if (lip > 0) {
      c
        ..save()
        ..clipPath(p)
        ..drawPath(Path()..addPolygon([r.topLeft, r.topRight, Offset(r.right, r.top + r.height * .3), Offset(r.left, r.top + r.height * .55)], true), fill(Colors.white.withValues(alpha: .13)))
        ..restore();
    }
    if (border != null) c.drawPath(shard(r.deflate(.75), cut), line(border!, 1.5));
  }

  @override
  bool shouldRepaint(_ShardPainter o) => o.down != down || o.border != border || o.colors.first != colors.first || o.lip != lip;
}

/// Zone tactile avec retour visuel et sonore.
class Tap extends StatefulWidget {
  const Tap({super.key, required this.child, this.onTap, this.onLong, this.builder, this.label, this.sound = true});
  final Widget child;
  final Widget Function(double down)? builder;
  final VoidCallback? onTap, onLong;
  final String? label;
  final bool sound;
  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _down = false, _over = false;
  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    label: widget.label,
    child: MouseRegion(
      cursor: widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: widget.onTap == null ? null : (_) => setState(() => _over = true),
      onExit: (_) => _over ? setState(() => _over = false) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onLongPress: widget.onLong,
        onSecondaryTap: widget.onLong,
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.sound) audio.tap();
                widget.onTap!();
              },
        child: AnimatedOpacity(
          // Survol : léger éclat, sans bouger la mise en page.
          opacity: _over && !_down ? .84 : 1,
          duration: const Duration(milliseconds: 90),
          child: widget.builder?.call(_down ? 1 : 0) ?? AnimatedScale(scale: _down ? .95 : 1, duration: const Duration(milliseconds: 80), child: widget.child),
        ),
      ),
    ),
  );
}

class Btn extends StatelessWidget {
  const Btn(this.text, this.onTap, {super.key, this.color = C.blue, this.icon, this.paint, this.height = 54, this.size = 18, this.sub, this.expand = true, this.busy = false});
  final String text;
  final String? sub;
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;
  final void Function(Canvas, Rect)? paint;
  final double height, size;
  final bool expand, busy;

  @override
  Widget build(BuildContext context) {
    final on = onTap != null && !busy, k = on ? color : C.panel2;
    final fg = on ? (k.computeLuminance() > .55 ? C.bg : C.white) : C.grey.withValues(alpha: .6);
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          SizedBox.square(
            dimension: size,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
          )
        else if (paint != null)
          PaintBox(size * 1.5, paint!, id: text)
        else if (icon != null)
          Icon(icon, size: size * 1.25, color: fg),
        if ((busy || icon != null || paint != null) && text.isNotEmpty) SizedBox(width: size * .5),
        if (text.isNotEmpty)
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(text, maxLines: 1, style: display(size, color: fg, spacing: .8)),
                  if (sub != null) Text(sub!, maxLines: 1, style: body(size * .55, color: fg.withValues(alpha: .85))),
                ],
              ),
            ),
          ),
      ],
    );
    return Tap(
      onTap: on ? onTap : null,
      label: text,
      builder: (d) => CustomPaint(
        painter: _ShardPainter([shade(k, .18), shade(k, -.12)], height * .24, lip: height * .09, down: d),
        child: Container(height: height, padding: EdgeInsets.fromLTRB(height * .3, height * .09 * d, height * .3, height * .09 * (1 - d)), alignment: expand ? Alignment.center : null, child: row),
      ),
      child: const SizedBox(),
    );
  }
}

class IconBtn extends StatelessWidget {
  const IconBtn(this.icon, this.onTap, {super.key, required this.label, this.badge = 0, this.size = 46, this.color = C.white});
  final IconData icon;
  final VoidCallback? onTap;
  final String label;
  final int badge;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    label: label,
    child: Badged(
      badge,
      CustomPaint(
        painter: _ShardPainter(const [Color(0xE6283355), Color(0xE6161D33)], size * .24, border: const Color(0x33FFFFFF)),
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: size * .52, color: onTap == null ? C.grey.withValues(alpha: .5) : color),
        ),
      ),
    ),
  );
}

class Badged extends StatelessWidget {
  const Badged(this.n, this.child, {super.key});
  final int n;
  final Widget child;
  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      if (n > 0)
        Positioned(
          right: -5,
          top: -5,
          child: IgnorePointer(
            child: Container(
              constraints: const BoxConstraints(minWidth: 20),
              height: 20,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.red,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: C.bg, width: 2),
              ),
              child: Text(
                n > 99 ? '99+' : '$n',
                textScaler: TextScaler.noScaling,
                style: body(10, w: FontWeight.w800),
              ),
            ),
          ),
        ),
    ],
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.pad = const EdgeInsets.all(14), this.color, this.border, this.onTap, this.cut = 16, this.flat = false});
  final bool flat;
  final Widget child;
  final EdgeInsets pad;
  final Color? color, border;
  final VoidCallback? onTap;
  final double cut;
  @override
  Widget build(BuildContext context) {
    final k = color ?? C.panel;
    final p = CustomPaint(
      painter: _ShardPainter(flat ? [k, k] : [shade(k, .06), shade(k, -.16)], cut, border: border ?? const Color(0x1FFFFFFF)),
      child: Padding(padding: pad, child: child),
    );
    return onTap == null ? p : Tap(onTap: onTap, child: p);
  }
}

class AvatarView extends StatelessWidget {
  const AvatarView(this.id, {super.key, this.frame = 'plain', this.size = 48, this.grey = false});
  final String id, frame;
  final double size;
  final bool grey;
  @override
  Widget build(BuildContext context) {
    final w = Padding(
      padding: EdgeInsets.all(size * .05),
      child: PaintBox(size * .9, (c, r) {
        paintAvatar(c, r, id);
        paintFrame(c, r, frame);
      }, id: '$id$frame'),
    );
    return grey ? Opacity(opacity: .45, child: w) : w;
  }
}

class Coins extends StatelessWidget {
  const Coins(this.n, {super.key, this.size = 16, this.plus = false});
  final int n;
  final double size;
  final bool plus;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      PaintBox(size * 1.3, paintCoin, id: 'coin'),
      SizedBox(width: size * .35),
      Text('${plus && n > 0 ? '+' : ''}$n', style: display(size, color: C.gold)),
    ],
  );
}

void paintCoin(Canvas c, Rect r) => inBox(c, r, () {
  c
    ..drawCircle(const Offset(50, 54), 46, fill(const Color(0xFF9A5A10)))
    ..drawCircle(const Offset(50, 48), 46, grad(unit, const [Color(0xFFFFF0BE), C.gold, Color(0xFFE08E1A)]))
    ..drawCircle(const Offset(50, 48), 36, line(const Color(0xFFB8701A), 4));
  paintVortex(c, const Rect.fromLTWH(22, 20, 56, 56), colors: const [Color(0xFF9A5A10), Color(0xFFB8701A), Color(0xFF9A5A10)]);
});

class Bar extends StatelessWidget {
  const Bar(this.v, {super.key, this.color = C.blue, this.height = 8});
  final double v, height;
  final Color color;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height / 2),
    child: Container(
      height: height,
      color: const Color(0x40000000),
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: v.clamp(0, 1).toDouble()),
        duration: Duration(milliseconds: app.settings.reduceMotion ? 0 : 600),
        curve: Curves.easeOutCubic,
        builder: (_, x, _) => FractionallySizedBox(
          widthFactor: x,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(colors: [color, shade(color, .4)])),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

// ------------------------------------------------------------------ Décor animé

class Backdrop extends StatefulWidget {
  const Backdrop({super.key, this.cards = true, this.child});
  final bool cards;
  final Widget? child;
  @override
  State<Backdrop> createState() => _BackdropState();
}

class _BackdropState extends State<Backdrop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 60));
  @override
  void initState() {
    super.initState();
    if (widget.cards && !app.settings.reduceMotion) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(child: CustomPaint(painter: _BackdropPainter(_c, widget.cards))),
      ?widget.child,
    ],
  );
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.t, this.cards) : super(repaint: t);
  final Animation<double> t;
  final bool cards;

  static const _faces = [
    GameCard.number(0, Suit.red, 7), GameCard.french(1, Pip.spade, 14), GameCard.number(2, Suit.blue, 4), //
    GameCard.special(3, Special.plus, value: 15), GameCard.french(4, Pip.heart, 12), null, GameCard.number(5, Suit.yellow, 9),
    GameCard.french(6, Pip.club, 13), null, GameCard.special(7, Special.wild),
  ];

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c.drawRect(r, grad(r, const [Color(0xFF131B33), C.bg, Color(0xFF120B22)], a: Alignment.topCenter, b: Alignment.bottomCenter));
    for (final (x, y, k, a) in [(.0, .1, C.blue, .24), (1.0, .45, C.violet, .22), (.2, 1.0, C.red, .14)]) {
      final o = Rect.fromCircle(center: Offset(s.width * x, s.height * y), radius: s.longestSide * .5);
      c.drawOval(
        o,
        Paint()
          ..shader = RadialGradient(
            colors: [
              k.withValues(alpha: a),
              k.withValues(alpha: 0),
            ],
          ).createShader(o),
      );
    }
    if (!cards) return;
    final n = app.settings.level == 0 ? 5 : _faces.length;
    for (var i = 0; i < n; i++) {
      final depth = .45 + (i * 37 % 10) / 18, w = 74.0 * depth, h = w / cardRatio, v = 1 + i % 3;
      final y = 1 - ((t.value * v + i / n) % 1), x = (i * 61 % 100) / 100;
      c
        ..save()
        ..translate(x * s.width + sin((t.value * v + i) * 2 * pi) * 18, y * (s.height + h * 2) - h)
        ..rotate(sin((t.value * 2 * v + i) * 2 * pi) * .35 + i);
      drawCard(
        c,
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        _faces[i],
        alpha: .16 + depth * .12,
      );
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter o) => false;
}

// ------------------------------------------------------------------ Écran

class Screen extends StatelessWidget {
  const Screen({super.key, required this.title, required this.child, this.actions = const [], this.bottom, this.maxWidth = 640, this.scroll = true, this.onBack});
  final String title;
  final Widget child;
  final List<Widget> actions;
  final Widget? bottom;
  final double maxWidth;
  final bool scroll;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    Widget center(Widget w) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: w,
      ),
    );
    return Scaffold(
      body: Backdrop(
        cards: false,
        child: SafeArea(
          child: Column(
            children: [
              center(
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                  child: Row(
                    children: [
                      IconBtn(Icons.arrow_back_rounded, onBack ?? () => Navigator.maybePop(context), label: tr('Retour', 'Back')),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(title, style: display(25)),
                          ),
                        ),
                      ),
                      for (final a in actions) Padding(padding: const EdgeInsets.only(left: 8), child: a),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: scroll
                    ? SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 24), child: center(child))
                    : center(Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: child)),
              ),
              if (bottom != null) center(Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 14), child: bottom)),
            ],
          ),
        ),
      ),
    );
  }
}

Future<T?> go<T>(BuildContext c, Widget w) => Navigator.push<T>(c, MaterialPageRoute(builder: (_) => w));

class Section extends StatelessWidget {
  const Section(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 9),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: display(16, color: C.grey)),
        ),
        ?trailing,
      ],
    ),
  );
}

class Empty extends StatelessWidget {
  const Empty(this.icon, this.text, {super.key});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
    child: Column(
      children: [
        Icon(icon, size: 50, color: C.grey.withValues(alpha: .6)),
        const SizedBox(height: 10),
        Text(
          text,
          textAlign: TextAlign.center,
          style: body(15, color: C.grey),
        ),
      ],
    ),
  );
}

// ------------------------------------------------------------------ Réglages

class Choice<T> extends StatelessWidget {
  const Choice(this.options, this.value, this.onPick, {super.key, this.color = C.blue, this.height = 40});
  final Map<T, String> options;
  final T value;
  final void Function(T)? onPick;
  final Color color;
  final double height;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ShardPainter(const [Color(0xFF0C1120), Color(0xFF0C1120)], 10),
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: Row(
        children: [
          for (final e in options.entries)
            Expanded(
              child: Tap(
                onTap: onPick == null ? null : () => onPick!(e.key),
                label: e.value,
                child: CustomPaint(
                  painter: _ShardPainter(e.key == value ? [shade(color, .1), shade(color, -.1)] : const [Color(0x00000000), Color(0x00000000)], 8),
                  child: Container(
                    height: height - 6,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(e.value, style: body(14, color: e.key == value ? C.white : C.grey)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class Toggle extends StatelessWidget {
  const Toggle(this.text, this.value, this.onChanged, {super.key});
  final String text;
  final bool value;
  final void Function(bool)? onChanged;
  @override
  Widget build(BuildContext context) => Tap(
    onTap: onChanged == null ? null : () => onChanged!(!value),
    label: text,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(child: Text(text, style: body(15.5))),
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 50,
            height: 28,
            padding: const EdgeInsets.all(3),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(color: value ? C.blue : const Color(0xFF0C1120), borderRadius: BorderRadius.circular(9)),
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(color: value ? C.white : C.grey, borderRadius: BorderRadius.circular(6)),
            ),
          ),
        ],
      ),
    ),
  );
}

class SliderRow extends StatelessWidget {
  const SliderRow(this.text, this.value, this.onChanged, {super.key, this.min = 0, this.max = 1, this.divisions, this.show});
  final String text;
  final double value, min, max;
  final int? divisions;
  final String Function(double)? show;
  final void Function(double) onChanged;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 112, child: Text(text, style: body(15.5))),
      Expanded(
        child: SliderTheme(
          data: const SliderThemeData(trackHeight: 6, activeTrackColor: C.blue, inactiveTrackColor: Color(0xFF0C1120), thumbColor: C.white, overlayColor: Color(0x223478FF)),
          child: Slider(value: value.clamp(min, max), min: min, max: max, divisions: divisions, onChanged: onChanged),
        ),
      ),
      SizedBox(
        width: 46,
        child: Text(
          show?.call(value) ?? '${(value * 100).round()} %',
          textAlign: TextAlign.right,
          style: body(13.5, color: C.grey),
        ),
      ),
    ],
  );
}

class Stepper2 extends StatelessWidget {
  const Stepper2(this.text, this.value, this.lo, this.hi, this.onChanged, {super.key, this.step = 1, this.show});
  final String text;
  final int value, lo, hi, step;
  final String Function(int)? show;
  final void Function(int)? onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text(text, style: body(15.5))),
        IconBtn(Icons.remove_rounded, value > lo && onChanged != null ? () => onChanged!(max(lo, value - step)) : null, label: '$text −', size: 38),
        SizedBox(
          width: 62,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(show?.call(value) ?? '$value', style: display(19)),
          ),
        ),
        IconBtn(Icons.add_rounded, value < hi && onChanged != null ? () => onChanged!(min(hi, value + step)) : null, label: '$text +', size: 38),
      ],
    ),
  );
}

class Field extends StatelessWidget {
  const Field(this.ctrl, this.hint, {super.key, this.icon, this.secret = false, this.type, this.onSubmit, this.max, this.caps = false, this.error, this.auto = false, this.onChanged, this.formatters});
  final TextEditingController ctrl;
  final String hint;
  final IconData? icon;
  final bool secret, caps, auto;
  final TextInputType? type;
  final void Function(String)? onSubmit, onChanged;
  final int? max;
  final String? error;
  final List<TextInputFormatter>? formatters;
  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    obscureText: secret,
    autofocus: auto,
    keyboardType: type,
    maxLength: max,
    inputFormatters: formatters,
    textCapitalization: caps ? TextCapitalization.characters : TextCapitalization.none,
    autocorrect: !secret && type != TextInputType.emailAddress,
    enableSuggestions: !secret,
    onSubmitted: onSubmit,
    onChanged: onChanged,
    style: body(17),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: body(16, color: C.grey.withValues(alpha: .7), w: FontWeight.w400),
      counterText: '',
      errorText: error,
      errorStyle: body(13, color: C.red),
      errorMaxLines: 3,
      prefixIcon: icon == null ? null : Icon(icon, color: C.grey),
      filled: true,
      fillColor: const Color(0xFF0C1120),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: C.blue, width: 2),
      ),
    ),
  );
}

// ------------------------------------------------------------------ Dialogues

Future<T?> popup<T>(BuildContext context, Widget Function(BuildContext) child, {bool dismiss = true, double width = 400}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: dismiss,
  barrierLabel: tr('Fermer', 'Close'),
  barrierColor: const Color(0xB3050810),
  transitionDuration: Duration(milliseconds: app.settings.reduceMotion ? 0 : 200),
  transitionBuilder: (_, a, _, w) => FadeTransition(
    opacity: a,
    child: ScaleTransition(
      scale: Tween(begin: .88, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
      child: w,
    ),
  ),
  pageBuilder: (c, _, _) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + MediaQuery.viewInsetsOf(c).bottom),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: Material(
            type: MaterialType.transparency,
            child: Panel(
              pad: const EdgeInsets.all(20),
              color: C.panel,
              border: const Color(0x40FFFFFF),
              child: SingleChildScrollView(child: child(c)),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<bool> confirm(BuildContext c, String title, String yes, {String? text, Color color = C.red, String? no}) async =>
    await popup<bool>(
      c,
      (x) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, textAlign: TextAlign.center, style: display(22)),
          if (text != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: body(15, color: C.grey),
              ),
            ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Btn(no ?? tr('Annuler', 'Cancel'), () => Navigator.pop(x, false), color: C.panel2, size: 16)),
              const SizedBox(width: 10),
              Expanded(child: Btn(yes, () => Navigator.pop(x, true), color: color, size: 16)),
            ],
          ),
        ],
      ),
    ) ??
    false;

final GlobalKey<NavigatorState> navKey = GlobalKey();
OverlayEntry? _toast;

/// Message bref en haut de l'écran.
void toast(String text, {Color color = C.panel2}) {
  final o = navKey.currentState?.overlay;
  if (o == null) return;
  _toast?.remove();
  late final OverlayEntry e;
  e = _toast = OverlayEntry(
    builder: (_) => _Toast(text, color, () {
      if (_toast == e) {
        e.remove();
        _toast = null;
      }
    }),
  );
  o.insert(e);
}

class _Toast extends StatefulWidget {
  const _Toast(this.text, this.color, this.done);
  final String text;
  final Color color;
  final VoidCallback done;
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward().whenComplete(widget.done);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    top: MediaQuery.paddingOf(context).top + 62,
    left: 24,
    right: 24,
    child: IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, w) => Opacity(opacity: min(1, min(_c.value * 12, (1 - _c.value) * 8)), child: w),
        child: Center(
          child: Material(
            type: MaterialType.transparency,
            child: Panel(
              color: widget.color,
              cut: 10,
              pad: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              border: const Color(0x55FFFFFF),
              child: Text(widget.text, textAlign: TextAlign.center, style: body(15)),
            ),
          ),
        ),
      ),
    ),
  );
}
