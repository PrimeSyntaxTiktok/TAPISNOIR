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
        CosmeticKind.effect => Icon(
          switch (c.id) {
            'stars' => Icons.auto_awesome_rounded,
            'lightning' => Icons.bolt_rounded,
            'embers' => Icons.local_fire_department_rounded,
            'vortex' => Icons.cyclone_rounded,
            _ => Icons.celebration_rounded,
          },
          size: size * .62,
          color: switch (c.id) {
            'stars' => C.gold,
            'lightning' => const Color(0xFF7FD6FF),
            'embers' => const Color(0xFFFF8A1F),
            'vortex' => C.violet,
            _ => C.red,
          },
        ),
        CosmeticKind.banner => Container(
          width: size * 1.25,
          height: size * .6,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            gradient: LinearGradient(colors: bannerColors[c.id]!),
            border: Border.all(color: Colors.white24),
          ),
        ),
      },
    ),
  );
}

class _Kinds extends StatelessWidget {
  const _Kinds(this.v, this.onPick);
  final CosmeticKind v;
  final void Function(CosmeticKind) onPick;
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
              child: Text(kindName(k), style: body(15)),
            ),
          ),
      ],
    ),
  );
}

class _Grid extends StatelessWidget {
  const _Grid(this.l);
  final List<Widget> l;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) {
      final n = (b.maxWidth / 165).floor().clamp(2, 6);
      return Wrap(
        spacing: 9,
        runSpacing: 9,
        children: [for (final w in l) SizedBox(width: (b.maxWidth - 9 * (n - 1) - .5) / n, child: w)],
      );
    },
  );
}

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  CosmeticKind _k = CosmeticKind.back;

  Future<void> _open(Cosmetic c) async {
    final p = app.profile, owned = p.owned.contains(c.key);
    if (owned) {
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
          Text(cosmeticName(c), style: display(25)),
          Text(kindName(c.kind), style: body(14, color: C.grey)),
          const SizedBox(height: 14),
          Coins(c.price, size: 24),
          const SizedBox(height: 14),
          Btn(
            p.level < c.level
                ? '${tr('NIVEAU', 'LEVEL')} ${c.level}'
                : p.coins < c.price
                ? '${tr('IL MANQUE', 'MISSING')} ${c.price - p.coins}'
                : tr('ACHETER', 'BUY'),
            p.level < c.level || p.coins < c.price ? null : () => Navigator.pop(x, true),
            color: C.gold,
          ),
        ],
      ),
    );
    if (ok != true) return;
    final e = app.profile.buy(c, DateTime.now().millisecondsSinceEpoch);
    if (e != null) return toast(errText(e), color: C.red);
    audio.play('coin');
    if (c.kind != CosmeticKind.emote) app.profile.equip(c, DateTime.now().millisecondsSinceEpoch);
    app.touchProfile();
    toast('${cosmeticName(c)} ${tr('ajouté', 'added')}', color: C.green);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final p = app.profile;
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
            _Kinds(_k, (k) => setState(() => _k = k)),
            const SizedBox(height: 12),
            _Grid([
              for (final c in cosmetics)
                if (c.kind == _k && c.price > 0 && (p.owned.contains(c.key) || !app.cloud.cosmeticHidden(c.key)))
                  _Item(
                    c,
                    onTap: () => unawaited(_open(c)),
                    footer: p.owned.contains(c.key)
                        ? Text(_worn(c) ? tr('ÉQUIPÉ', 'EQUIPPED') : tr('POSSÉDÉ', 'OWNED'), style: display(14, color: C.green))
                        : p.level < c.level
                        ? Text('${tr('NIVEAU', 'LEVEL')} ${c.level}', style: display(14, color: C.grey))
                        : Coins(c.price, size: 16),
                  ),
            ]),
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
  const _Item(this.c, {required this.onTap, required this.footer});
  final Cosmetic c;
  final VoidCallback onTap;
  final Widget footer;
  @override
  Widget build(BuildContext context) => Panel(
    cut: 14,
    pad: const EdgeInsets.fromLTRB(8, 12, 8, 10),
    border: _worn(c) ? C.gold : null,
    onTap: onTap,
    child: Column(
      children: [
        CosmeticView(c),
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

/// Objets possédés, avec aperçu de la table et des cartes en situation.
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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final p = app.profile, e = p.equipped;
      return Screen(
        title: 'Style',
        maxWidth: pcNav.shown ? 1010 : 640,
        actions: [IconBtn(Icons.storefront_rounded, () => go(context, const ShopScreen()), label: tr('Boutique', 'Shop'))],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 210,
                child: LayoutBuilder(
                  builder: (_, b) => Stack(
                    fit: StackFit.expand,
                    children: [
                      TableBackground(e['table']!),
                      Align(
                        alignment: const Alignment(.75, 0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CardView(width: 84, back: e['back']!),
                            const SizedBox(width: 10),
                            const CardView(card: GameCard.number(0, Suit.blue, 7), width: 84),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 0,
                        bottom: 0,
                        width: max(80, b.maxWidth * .5 - 60),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AvatarView(e['avatar']!, frame: e['frame']!, size: 78),
                            const SizedBox(height: 8),
                            Column(
                              children: [
                                Text(
                                  p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: body(15, w: FontWeight.w800),
                                ),
                                Text(playerTitle(e['title']!), style: body(13, color: const Color(0xFFFFE9B8))),
                              ],
                            ),
                          ],
                        ),
                      ),
                      FxLayer(_fx),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Kinds(_k, (k) => setState(() => _k = k)),
            const SizedBox(height: 12),
            _Grid([
              for (final c in cosmetics)
                if (c.kind == _k && p.owned.contains(c.key))
                  _Item(
                    c,
                    onTap: () {
                      if (c.kind == CosmeticKind.emote) return;
                      equipItem(c);
                      if (c.kind == CosmeticKind.effect) {
                        _fx
                          ..clear()
                          ..victory(c.id, const Size(380, 210));
                      }
                    },
                    footer: c.kind == CosmeticKind.emote || _worn(c)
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
