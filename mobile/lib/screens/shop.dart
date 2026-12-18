/// Boutique (pièces gagnées en jouant uniquement), inventaire et personnalisation.
library;

import 'dart:async';
import 'dart:math';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/audio.dart';
import '../ui/art.dart';
import '../ui/cards.dart';
import '../ui/fx.dart';
import '../ui/labels.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';

/// Aperçu d'un objet, dessiné avec les mêmes fonctions que le jeu.
class CosmeticView extends StatelessWidget {
  const CosmeticView(this.c, {super.key, this.size = 84});
  final Cosmetic c;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: size,
    width: size * 1.3,
    child: Center(
      child: switch (c.kind) {
        CosmeticKind.back => CardView(width: size * .68, back: c.id),
        CosmeticKind.table => ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(width: size * 1.25, height: size * .9, child: TableBackground(c.id)),
        ),
        CosmeticKind.avatar => AvatarView(c.id, size: size * .95),
        CosmeticKind.frame => AvatarView(app.profile.equipped['avatar']!, frame: c.id, size: size * .95),
        CosmeticKind.title => FittedBox(
          child: Text(playerTitle(c.id), style: display(19, color: const Color(0xFFFFE9B8))),
        ),
        CosmeticKind.emote => PaintBox(size * .85, (x, r) => paintEmote(x, r, c.id), id: c.id),
        CosmeticKind.effect => PaintBox(size * .9, (x, r) => paintVictory(x, r, c.id), id: 'fx.${c.id}'),
        CosmeticKind.banner => BannerView(c.id, width: size * 1.25, height: size * .6),
      },
    ),
  );
}

class BannerView extends StatelessWidget {
  const BannerView(this.id, {super.key, required this.width, required this.height, this.radius = 9, this.child});
  final String id;
  final double width, height, radius;
  final Widget? child;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _BannerPainter(id),
      foregroundPainter: _Rim(radius),
      child: SizedBox(width: width, height: height, child: child),
    ),
  );
}

class _BannerPainter extends CustomPainter {
  _BannerPainter(this.id);
  final String id;
  @override
  void paint(Canvas c, Size s) => paintBanner(c, Offset.zero & s, id);
  @override
  bool shouldRepaint(_BannerPainter o) => o.id != id;
}

class _Rim extends CustomPainter {
  _Rim(this.r);
  final double r;
  @override
  void paint(Canvas c, Size s) => c.drawRRect(RRect.fromRectXY((Offset.zero & s).deflate(.75), r, r), line(Colors.white24, 1.5));
  @override
  bool shouldRepaint(_Rim o) => o.r != r;
}

class _Kinds extends StatelessWidget {
  const _Kinds(this.v, this.onPick, {this.count});
  final CosmeticKind v;
  final void Function(CosmeticKind) onPick;
  final String Function(CosmeticKind)? count;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final k in CosmeticKind.values)
          Padding(
            padding: const EdgeInsets.only(right: 7),
            child: Panel(
              cut: 10,
              pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: k == v ? C.blue : C.panel,
              onTap: () => onPick(k),
              child: Text.rich(
                TextSpan(
                  text: kindName(k),
                  children: [
                    if (count case final f?)
                      TextSpan(
                        text: '  ${f(k)}',
                        style: body(12.5, color: k == v ? Colors.white70 : C.grey),
                      ),
                  ],
                ),
                style: body(15),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Grid extends StatelessWidget {
  const _Grid(this.l, {this.width = 165});
  final List<Widget> l;
  final double width;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) {
      final n = (b.maxWidth / width).floor().clamp(2, 6);
      return Wrap(
        spacing: 9,
        runSpacing: 9,
        children: [for (final w in l) SizedBox(width: (b.maxWidth - 9 * (n - 1) - .5) / n, child: w)],
      );
    },
  );
}

bool _visible(Cosmetic c) => app.profile.owned.contains(c.key) || !app.cloud.cosmeticHidden(c.key);

/// Achat avec confirmation ; [price] pour une offre du jour.
Future<void> buyItem(BuildContext context, Cosmetic c, {int? price}) async {
  final p = app.profile, cost = price ?? c.price;
  if (p.owned.contains(c.key)) {
    if (c.kind != CosmeticKind.emote) equipItem(c);
    return;
  }
  final ok = await popup<bool>(
    context,
    width: 330,
    (x) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CosmeticView(c, size: 170),
        const SizedBox(height: 12),
        Text(cosmeticName(c), textAlign: TextAlign.center, style: display(25)),
        const SizedBox(height: 2),
        Text('${kindName(c.kind)} · ${tierName(c.tier)}', style: body(14, color: tierColors[c.tier])),
        const SizedBox(height: 14),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cost != c.price) ...[_Struck(c.price), const SizedBox(width: 10)],
            Coins(cost, size: 24),
          ],
        ),
        const SizedBox(height: 14),
        Btn(
          p.level < c.level
              ? '${tr('NIVEAU', 'LEVEL')} ${c.level}'
              : p.coins < cost
              ? '${tr('IL MANQUE', 'MISSING')} ${cost - p.coins}'
              : tr('ACHETER', 'BUY'),
          p.level < c.level || p.coins < cost ? null : () => Navigator.pop(x, true),
          color: C.gold,
        ),
      ],
    ),
  );
  if (ok != true) return;
  final e = app.profile.buy(c, DateTime.now().millisecondsSinceEpoch, price: price);
  if (e != null) return toast(errText(e), color: C.red);
  audio.play('coin');
  if (c.kind != CosmeticKind.emote) app.profile.equip(c, DateTime.now().millisecondsSinceEpoch);
  app.touchProfile();
  toast('${cosmeticName(c)} ${tr('ajouté', 'added')}', color: C.green);
}

class _Struck extends StatelessWidget {
  const _Struck(this.n);
  final int n;
  @override
  Widget build(BuildContext context) => Text(
    '$n',
    style: display(15, color: C.grey).copyWith(decoration: TextDecoration.lineThrough, decorationColor: C.grey, decorationThickness: 2),
  );
}

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  CosmeticKind _k = CosmeticKind.back;

  Widget _footer(Cosmetic c, {int? price}) {
    final p = app.profile;
    if (p.owned.contains(c.key)) return Text(_worn(c) ? tr('ÉQUIPÉ', 'EQUIPPED') : tr('POSSÉDÉ', 'OWNED'), style: display(14, color: C.green));
    if (p.level < c.level) return Text('${tr('NIVEAU', 'LEVEL')} ${c.level}', style: display(14, color: C.grey));
    if (price == null) return Coins(c.price, size: 16);
    return Row(mainAxisSize: MainAxisSize.min, children: [_Struck(c.price), const SizedBox(width: 6), Coins(price, size: 16)]);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final p = app.profile, offers = dailyOffers(DateTime.now()).where(_visible).toList();
      final items = [
        for (final c in cosmetics)
          if (c.kind == _k && c.price > 0 && _visible(c)) c,
      ];
      return Screen(
        title: tr('Boutique', 'Shop'),
        maxWidth: pcNav.shown ? 1010 : 640,
        actions: [
          Coins(p.coins, size: 19),
          IconBtn(Icons.style_rounded, () => go(context, const InventoryScreen()), label: 'Style'),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (offers.isNotEmpty) ...[
              Section(
                tr('OFFRES DU JOUR', 'DAILY DEALS'),
                trailing: Text('-30 %', style: display(16, color: C.red)),
              ),
              _Grid(width: 150, [
                for (final c in offers)
                  _Item(
                    c,
                    onTap: () => unawaited(buyItem(context, c, price: offerPrice(c))),
                    footer: _footer(c, price: offerPrice(c)),
                    deal: true,
                  ),
              ]),
              const SizedBox(height: 14),
            ],
            _Kinds(_k, (k) => setState(() => _k = k)),
            const SizedBox(height: 12),
            _Grid([for (final c in items) _Item(c, onTap: () => unawaited(buyItem(context, c)), footer: _footer(c))]),
          ],
        ),
      );
    },
  );
}

bool _worn(Cosmetic c) => app.profile.equipped[c.kind.name] == c.id;

void equipItem(Cosmetic c) {
  if (!app.profile.equip(c, DateTime.now().millisecondsSinceEpoch)) return;
  audio.play('select');
  app.touchProfile();
}

class _Item extends StatelessWidget {
  const _Item(this.c, {required this.onTap, required this.footer, this.locked = false, this.deal = false});
  final Cosmetic c;
  final VoidCallback onTap;
  final Widget footer;
  final bool locked, deal;
  @override
  Widget build(BuildContext context) {
    final k = tierColors[c.tier];
    return Panel(
      cut: 14,
      pad: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      color: c.tier == 0 ? null : Color.lerp(C.panel, k, .09),
      border: _worn(c) ? C.green : (c.tier == 0 ? null : k.withValues(alpha: .7)),
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: k, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  tierName(c.tier).toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: body(10.5, color: k, w: FontWeight.w800),
                ),
              ),
              if (deal) Text('-30 %', style: display(12.5, color: C.red)),
              if (locked) const Icon(Icons.lock_rounded, size: 14, color: C.grey),
            ],
          ),
          const SizedBox(height: 6),
          Opacity(opacity: locked ? .45 : 1, child: CosmeticView(c)),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(cosmeticName(c), style: body(14.5, w: FontWeight.w800)),
          ),
          const SizedBox(height: 4),
          SizedBox(height: 22, child: Center(child: footer)),
        ],
      ),
    );
  }
}

/// Tous les objets : ceux possédés s'équipent, les autres s'achètent.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> with TickerProviderStateMixin {
  CosmeticKind _k = CosmeticKind.back;
  late final Fx _fx = Fx(this);

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  void _tap(Cosmetic c) {
    if (!app.profile.owned.contains(c.key)) {
      unawaited(buyItem(context, c));
      return;
    }
    if (c.kind == CosmeticKind.emote) return;
    equipItem(c);
    if (c.kind == CosmeticKind.effect) {
      _fx
        ..clear()
        ..victory(c.id, const Size(380, 230));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final p = app.profile, e = p.equipped;
      String count(CosmeticKind k) {
        final l = cosmetics.where((c) => c.kind == k && _visible(c));
        return '${l.where((c) => p.owned.contains(c.key)).length}/${l.length}';
      }

      final items = [
        for (final c in cosmetics)
          if (c.kind == _k && _visible(c)) c,
      ]..sort((a, b) => (p.owned.contains(a.key) ? 0 : 1).compareTo(p.owned.contains(b.key) ? 0 : 1));
      return Screen(
        title: 'Style',
        maxWidth: pcNav.shown ? 1010 : 640,
        actions: [
          Coins(p.coins, size: 19),
          IconBtn(Icons.storefront_rounded, () => go(context, const ShopScreen()), label: tr('Boutique', 'Shop')),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 230,
                child: LayoutBuilder(
                  builder: (_, b) {
                    final w = min(260.0, b.maxWidth * .52);
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        TableBackground(e['table']!),
                        Align(
                          alignment: const Alignment(.82, 0),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CardView(width: b.maxWidth < 420 ? 62 : 84, back: e['back']!),
                              const SizedBox(width: 8),
                              CardView(card: const GameCard.number(0, Suit.blue, 7), width: b.maxWidth < 420 ? 62 : 84),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 14,
                          top: 0,
                          bottom: 0,
                          width: w,
                          child: Center(
                            child: BannerView(
                              e['banner']!,
                              width: w,
                              height: 170,
                              radius: 14,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AvatarView(e['avatar']!, frame: e['frame']!, size: 82),
                                  const SizedBox(height: 8),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    child: Text(
                                      p.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: body(15.5, w: FontWeight.w800).copyWith(shadows: const [Shadow(blurRadius: 6)]),
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      playerTitle(e['title']!),
                                      style: body(13, color: const Color(0xFFFFE9B8)).copyWith(shadows: const [Shadow(blurRadius: 6)]),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        FxLayer(_fx),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Kinds(_k, (k) => setState(() => _k = k), count: count),
            const SizedBox(height: 12),
            _Grid([
              for (final c in items)
                _Item(
                  c,
                  locked: !p.owned.contains(c.key),
                  onTap: () => _tap(c),
                  footer: !p.owned.contains(c.key)
                      ? (p.level < c.level ? Text('${tr('NIVEAU', 'LEVEL')} ${c.level}', style: display(14, color: C.grey)) : Coins(c.price, size: 16))
                      : c.kind == CosmeticKind.emote || _worn(c)
                      ? const Icon(Icons.check_circle_rounded, size: 20, color: C.green)
                      : Text(tr('ÉQUIPER', 'EQUIP'), style: display(14, color: C.blue)),
                ),
            ]),
          ],
        ),
      );
    },
  );
}
