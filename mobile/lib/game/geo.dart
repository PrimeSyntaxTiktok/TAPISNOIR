/// Disposition de la table : calcul pur, vérifié par les tests pour 2 à 8 joueurs.
library;

import 'dart:math';
import 'dart:ui';

import 'package:chaos_engine/chaos_engine.dart';

const double kCardRatio = .7;

class TableGeo {
  TableGeo(this.size, {required this.seats, required this.me, this.top = 0, this.bottom = 0, this.left = 0, this.right = 0}) {
    final w = size.width - left - right, h = size.height - top - bottom;
    wide = w > h * 1.05;
    cardW = wide ? (h * .165).clamp(48.0, 150.0) : min(w * .205, h * .118).clamp(56.0, 104.0);
    final cardH = cardW / kCardRatio;
    final handH = cardH + 24;
    final base = size.height - bottom;
    if (wide) {
      final act = (w * .19).clamp(132.0, h > 640 ? 250.0 : 210.0);
      hand = Rect.fromLTRB(left + 130, base - handH, size.width - right - act - 10, base);
      actions = Rect.fromLTRB(size.width - right - act, base - handH - 18, size.width - right - 6, base - 6);
      meBox = Rect.fromLTWH(left + 8, base - 84, 70, 76);
      sort = Rect.fromLTWH(left + 84, base - 56, 42, 42);
      table = Rect.fromLTRB(left + 4, top + 4, size.width - right - 4, base - handH - 12);
    } else {
      hand = Rect.fromLTRB(left, base - handH, size.width - right, base);
      actions = Rect.fromLTRB(left + 76, hand.top - 62, size.width - right - 10, hand.top - 6);
      meBox = Rect.fromLTWH(left + 8, hand.top - 70, 62, 68);
      sort = Rect.fromLTWH(size.width - right - 102, top + 6, 42, 42);
      table = Rect.fromLTRB(left + 4, top + 56, size.width - right - 4, hand.top - 74);
    }
    final others = me < 0 ? seats : seats - 1;
    scale = wide ? (table.height / 290).clamp(.62, 1.8) : min(w / (others < 3 ? 330 : 375), table.height / (others > 5 ? 345 : 300)).clamp(.7, 1.5);
    seatSize = Size(80, 80) * scale;
    final inner = Rect.fromLTRB(table.left + seatSize.width / 2, table.top + seatSize.height / 2, table.right - seatSize.width / 2, table.bottom - seatSize.height / 2);
    final slots = (wide ? _wide : _tall)[others.clamp(1, 8) - 1];
    seatRects = List.filled(seats, meBox);
    for (var i = 0; i < others; i++) {
      final seat = me < 0 ? i : (me + 1 + i) % seats;
      final (x, y) = slots[i];
      seatRects[seat] = Rect.fromCenter(center: Offset(inner.left + inner.width * x, inner.top + inner.height * y), width: seatSize.width, height: seatSize.height);
    }
    // La pile occupe l'espace libre sous la rangée du haut.
    final freeTop = table.top + seatSize.height + 4, free = table.bottom - freeTop;
    final side = !wide && others < 3 ? table.width / 3.1 : (table.width - 2 * seatSize.width) / 2.5;
    pileW = min(min(cardW * (wide ? 1.12 : 1.45), free * .62 * kCardRatio), side);
    final c = Offset(table.center.dx, freeTop + free * .46);
    pile = Rect.fromCenter(center: c + Offset(pileW * .5, 0), width: pileW, height: pileW / kCardRatio);
    final dw = pileW * .74;
    deck = Rect.fromCenter(center: c - Offset(pileW * .78, 0), width: dw, height: dw / kCardRatio);
  }

  final Size size;
  final int seats, me;
  final double top, bottom, left, right;
  late final bool wide;
  late final double cardW, scale, pileW;
  late final Size seatSize;
  late final Rect hand, actions, meBox, sort, table, pile, deck;
  late final List<Rect> seatRects;

  Offset seatCenter(int seat) => seat == me ? Offset(hand.center.dx, hand.center.dy) : seatRects[seat].center;

  // Places dans le sens horaire, en partant du voisin de gauche.
  static const List<List<(double, double)>> _tall = [
    [(.5, 0)],
    [(.1, 0), (.9, 0)],
    [(0, .42), (.5, 0), (1, .42)],
    [(0, .56), (.18, 0), (.82, 0), (1, .56)],
    [(0, .72), (0, .24), (.5, 0), (1, .24), (1, .72)],
    [(0, .8), (0, .36), (.28, 0), (.72, 0), (1, .36), (1, .8)],
    [(0, .86), (0, .43), (.16, 0), (.5, 0), (.84, 0), (1, .43), (1, .86)],
    [(0, .88), (0, .45), (.08, 0), (.36, 0), (.64, 0), (.92, 0), (1, .45), (1, .88)],
  ];
  static const List<List<(double, double)>> _wide = [
    [(.5, 0)],
    [(.22, .04), (.78, .04)],
    [(.1, .5), (.5, 0), (.9, .5)],
    [(.06, .62), (.3, 0), (.7, 0), (.94, .62)],
    [(.05, .72), (.22, 0), (.5, 0), (.78, 0), (.95, .72)],
    [(.04, .8), (.17, 0), (.39, 0), (.61, 0), (.83, 0), (.96, .8)],
    [(.04, .82), (.15, 0), (.325, 0), (.5, 0), (.675, 0), (.85, 0), (.96, .82)],
    [(.04, .82), (.14, 0), (.284, 0), (.428, 0), (.572, 0), (.716, 0), (.86, 0), (.96, .82)],
  ];
}

/// Pas horizontal entre deux cartes de la main.
double handStep(double width, double cardW, int n) => n < 2 ? 0 : ((width - 20 - cardW) / (n - 1)).clamp(cardW * .46, cardW * 1.04);

List<GameCard> sortHand(List<GameCard> hand, String mode) {
  final l = List.of(hand);
  int power(GameCard c) => c.isPower ? 100 + c.power!.index : 0;
  return switch (mode) {
    'color' => l..sort((a, b) => (power(a) + (a.suit?.index ?? 0) * 13 + a.value).compareTo(power(b) + (b.suit?.index ?? 0) * 13 + b.value)),
    'none' => l,
    _ => l..sort((a, b) => (power(a) * 10 + a.value * 4 + (a.suit?.index ?? 0)).compareTo(power(b) * 10 + b.value * 4 + (b.suit?.index ?? 0))),
  };
}

/// Sélection après un appui sur [c] : groupe les cartes de même valeur quand c'est utile.
Set<int> nextSelection(GameView v, Set<int> sel, GameCard c) {
  if (sel.contains(c.id)) return {...sel}..remove(c.id);
  if (c.isPower || v.mustExchange || v.config.maxCombo < 2) return {c.id};
  final size = v.table.size;
  if (size > 1) {
    final same = v.hand.where((x) => !x.isPower && x.value == c.value && x.id != c.id);
    final keep = same.where((x) => sel.contains(x.id));
    if (keep.isNotEmpty && keep.length < size) return {...keep.map((x) => x.id), c.id};
    return {c.id, ...same.take(size - 1).map((x) => x.id)};
  }
  if (size == 1) return {c.id};
  final keep = v.hand.where((x) => sel.contains(x.id) && !x.isPower && x.value == c.value);
  return {...keep.take(v.config.maxCombo - 1).map((x) => x.id), c.id};
}
