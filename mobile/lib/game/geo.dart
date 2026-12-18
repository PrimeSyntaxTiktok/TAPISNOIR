/// Disposition de la table : calcul pur, vérifié par les tests pour 2 à 8 joueurs.
library;

import 'dart:math';
import 'dart:ui';

import 'package:chaos_engine/chaos_engine.dart';

const double kCardRatio = .7;

class TableGeo {
  TableGeo(this.size, {required this.seats, required this.me, this.top = 0, this.bottom = 0, this.left = 0, this.right = 0, this.game = Game.chaos}) {
    final w = size.width - left - right, h = size.height - top - bottom;
    wide = w > h * 1.05;
    if (game == Game.chevaux) {
      _horses(w, h);
      return;
    }
    if (gridGame(game)) {
      _grid(w, h);
      return;
    }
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
    final solo = !hasDeck, pw = min(min(cardW * (wide ? 1.12 : 1.45), free * .62 * kCardRatio), side);
    pileW = game == Game.rami
        ? min(pw * .82, free * .3 * kCardRatio)
        : solo
        ? min(pw * 1.12, side * 1.2)
        : pw;
    final c = Offset(table.center.dx, freeTop + free * .46);
    if (game == Game.rami) {
      // Rami : pioche et défausse en haut, les combinaisons posées dessous.
      final rw = pileW, rc = Offset(table.center.dx, freeTop + rw / kCardRatio / 2 + 2);
      pile = Rect.fromCenter(center: rc + Offset(rw * .62, 0), width: rw, height: rw / kCardRatio);
      deck = Rect.fromCenter(center: rc - Offset(rw * .62, 0), width: rw, height: rw / kCardRatio);
      final mx = wide ? seatSize.width * 1.1 : (others < 3 ? 6.0 : seatSize.width * .95);
      melds = Rect.fromLTRB(table.left + mx, pile.bottom + 10, table.right - mx, table.bottom - 26);
      board = Rect.zero;
      return;
    }
    pile = Rect.fromCenter(center: c + Offset(solo ? 0 : pileW * .5, 0), width: pileW, height: pileW / kCardRatio);
    board = Rect.zero;
    final dw = pileW * .74;
    deck = Rect.fromCenter(center: c - Offset(pileW * .78, 0), width: dw, height: dw / kCardRatio);
  }

  /// Les Petits chevaux : un plateau carré, chaque joueur assis dans son écurie.
  void _horses(double w, double h) {
    final base = size.height - bottom;
    cardW = 60;
    if (wide) {
      final side = min(h - 16, w - 2 * 200);
      board = Rect.fromCenter(center: Offset(left + w / 2, top + h / 2), width: side, height: side);
      actions = Rect.fromLTRB(board.right + 16, base - 74, size.width - right - 12, base - 12);
      hand = Rect.fromLTRB(board.right + 16, actions.top - 150, size.width - right - 12, actions.top - 12);
      sort = Rect.fromLTWH(left + 8, base - 56, 42, 42);
    } else {
      actions = Rect.fromLTRB(left + w * .42, base - 70, size.width - right - 12, base - 10);
      hand = Rect.fromLTRB(left + 12, base - 80, actions.left - 12, base);
      final room = Rect.fromLTRB(left + 4, top + 56, size.width - right - 4, hand.top - 8), side = min(room.width - 4, room.height - 4);
      board = Rect.fromCenter(center: room.center, width: side, height: side);
      sort = Rect.fromLTWH(size.width - right - 102, top + 6, 42, 42);
    }
    table = board;
    pile = deck = Rect.fromCenter(center: board.center, width: 1, height: 1);
    pileW = 1;
    final stable = board.width * 6 / 15;
    scale = (stable * .6 / 80).clamp(.5, 1.6);
    seatSize = Size(80, 80) * scale;
    seatRects = [for (var i = 0; i < seats; i++) Rect.fromCenter(center: stableOf(i).center, width: seatSize.width, height: seatSize.height)];
    meBox = me < 0 ? Rect.zero : Rect.fromCenter(center: stableOf(me).center, width: 62 * scale + 8, height: 68 * scale + 8);
  }

  /// Jeux de plateau à grille (et Yams) : le plateau au centre, les adversaires au-dessus.
  void _grid(double w, double h) {
    final base = size.height - bottom;
    cardW = 60;
    if (wide) {
      meBox = Rect.fromLTWH(left + 8, base - 84, 70, 76);
      actions = Rect.fromLTRB(size.width - right - 200, base - 70, size.width - right - 6, base - 6);
      table = Rect.fromLTRB(left + 4, top + 4, size.width - right - 4, base - 4);
      scale = (table.height / 420).clamp(.62, 1.4);
    } else {
      meBox = Rect.fromLTWH(left + 8, base - 76, 62, 68);
      actions = Rect.fromLTRB(left + 80, base - 60, size.width - right - 10, base - 8);
      table = Rect.fromLTRB(left + 4, top + 56, size.width - right - 4, base - 84);
      scale = min(w / 330, table.height / 300).clamp(.7, 1.5);
    }
    hand = actions;
    sort = Rect.fromLTWH(size.width - right - 102, top + 6, 42, 42);
    seatSize = Size(80, 80) * scale;
    // Adversaires en rang au-dessus du plateau.
    final mine = max(me, 0), row = [for (var k = 1; k < seats; k++) (mine + k) % seats];
    seatRects = List.filled(seats, meBox);
    for (final (k, i) in row.indexed) {
      final x = table.left + table.width * (k + 1) / (row.length + 1);
      seatRects[i] = Rect.fromCenter(center: Offset(x, table.top + seatSize.height / 2), width: seatSize.width, height: seatSize.height);
    }
    final room = Rect.fromLTRB(table.left + (wide ? 6 : 12), table.top + seatSize.height + 6, table.right - (wide ? 6 : 12), table.bottom - (wide ? 34 : 24));
    board2 = Rect.zero;
    switch (game) {
      case Game.navale:
        // La grille visée en grand, sa propre flotte en petit.
        const small = .62;
        if (wide) {
          final u = min(room.width / (10 + .8 + 10 * small), room.height / 10);
          final x0 = room.center.dx - u * (10 + .8 + 10 * small) / 2, y0 = room.center.dy - u * 5;
          board2 = Rect.fromLTWH(x0, y0 + u * 10 * (1 - small), u * 10 * small, u * 10 * small);
          board = Rect.fromLTWH(x0 + u * (10 * small + .8), y0, u * 10, u * 10);
        } else {
          final u = min(room.width / 10, room.height / (10 + .5 + 10 * small));
          final y0 = room.center.dy - u * (10 + .5 + 10 * small) / 2;
          board = Rect.fromLTWH(room.center.dx - u * 5, y0, u * 10, u * 10);
          board2 = Rect.fromLTWH(room.center.dx - u * 5 * small, y0 + u * 10.5, u * 10 * small, u * 10 * small);
        }
      case Game.yams:
        // Les dés, puis la feuille de marque.
        if (wide) {
          final sw = min(room.width * .56, 120 + 84.0 * seats);
          board = Rect.fromLTWH(room.right - sw, room.top, sw, room.height - 44);
          final dw = min(room.width - sw - 24, 430.0);
          board2 = Rect.fromCenter(center: Offset((room.left + board.left) / 2, room.center.dy), width: dw, height: dw / 5 * 1.25);
        } else {
          final d = min(room.width / 5.6, 70.0);
          board2 = Rect.fromLTWH(room.left, room.top, room.width, d * 1.25);
          board = Rect.fromLTRB(room.left, board2.bottom + 10, room.right, room.bottom);
        }
      default:
        final (cols, rows, head) = switch (game) {
          Game.dames => (damesN, damesN, 0),
          Game.reversi => (reversiN, reversiN, 0),
          Game.morpion => (morpionN, morpionN, 0),
          _ => (p4Cols, p4Rows, 1),
        };
        final u = min(room.width / cols, room.height / (rows + head)).clamp(8.0, wide ? 96.0 : 70.0);
        board = Rect.fromLTWH(room.center.dx - u * cols / 2, room.top + u * head + (room.height - u * (rows + head)) / 2, u * cols, u * rows);
    }
    pile = deck = Rect.fromCenter(center: board.center, width: 1, height: 1);
    pileW = 1;
  }

  /// Bas du plateau (et du second plateau s'il y en a un).
  double get boardBottom => max(board.bottom, board2.bottom);

  /// Coin du plateau vu par ce joueur : il a toujours son écurie en bas à gauche.
  int cornerOf(int seat) => (horseCorner(seat, seats) - (me < 0 ? 2 : horseCorner(me, seats)) + 2) % 4;

  /// Écurie d'un joueur : coin de 6 cases sur 15.
  Rect stableOf(int seat) {
    final u = board.width / 15, d = cornerOf(seat);
    return Rect.fromLTWH(board.left + (d == 0 || d == 1 ? 9 : 0) * u, board.top + (d == 1 || d == 2 ? 9 : 0) * u, 6 * u, 6 * u);
  }

  bool get hasDeck => game == Game.quinze || game == Game.huit || game == Game.chaos || game == Game.rami;

  final Size size;
  final Game game;
  late final Rect board;

  /// Bataille navale : sa propre flotte. Yams : les dés.
  Rect board2 = Rect.zero;

  /// Rami : zone des combinaisons posées.
  Rect melds = Rect.zero;
  final int seats, me;
  final double top, bottom, left, right;
  late final bool wide;
  late final double cardW, scale, pileW;
  late final Size seatSize;
  late final Rect hand, actions, meBox, sort, table, pile, deck;
  late final List<Rect> seatRects;

  Offset seatCenter(int seat) => seat == me && game != Game.chevaux && !gridGame(game) ? Offset(hand.center.dx, hand.center.dy) : seatRects[seat].center;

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
/// Écart entre deux cartes de la main ; les cartes françaises se lisent au coin et se serrent plus.
double handStep(double width, double cardW, int n, {bool tight = false}) => n < 2 ? 0 : ((width - 20 - cardW) / (n - 1)).clamp(cardW * (tight ? .3 : .46), cardW * 1.04);

List<GameCard> sortHand(List<GameCard> hand, String mode, [Game game = Game.chaos]) {
  final l = List.of(hand);
  if (game != Game.chaos && mode != 'none') {
    // Valeur : la force au Président (le 2 en haut), sinon l'ordre naturel ; les cartes à effet à la fin.
    int rank(GameCard c) => c.black
        ? 40 + c.value
        : c.special != null
        ? 20 + c.special!.index * 3 + c.value ~/ 2
        : game == Game.president && c.value == 2
        ? 15
        : c.value;
    int color(GameCard c) => c.black ? 4 : (c.pip?.index ?? c.suit?.index ?? 0);
    return l..sort((a, b) => mode == 'color' ? (color(a) * 100 + rank(a)).compareTo(color(b) * 100 + rank(b)) : (rank(a) * 10 + color(a)).compareTo(rank(b) * 10 + color(b)));
  }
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
  final give = v.mustExchange ? (v.exchanges.where((e) => e[0] == v.me && e.length > 2).firstOrNull?[2] ?? 1) : 1;
  if (v.game == Game.menteur || give > 1) {
    // Choix libre : la carte la plus ancienne cède la place.
    final cap = give > 1 ? give : 4;
    return {...sel.skip(max(0, sel.length - cap + 1)), c.id};
  }
  if (v.game == Game.quinze) {
    // Même chiffre : les cartes s'ajoutent, la dernière touchée finit sur le dessus.
    final same = c.special == null && c.pip == null && v.hand.where((x) => sel.contains(x.id)).every((x) => x.special == null && x.pip == null && x.value == c.value);
    return same ? {...sel, c.id} : {c.id};
  }
  if (v.game == Game.huit || v.game == Game.belote || v.game == Game.dame) return {c.id};
  // Rami : choix libre, pour former une combinaison.
  if (v.game == Game.rami) return {...sel, c.id};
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

/// Jeux joués sur une grille, sans main : 4 en ligne, Dames, Reversi, Morpion, Bataille navale, Yams.
bool gridGame(Game g) => const {Game.puissance4, Game.dames, Game.reversi, Game.morpion, Game.navale, Game.yams}.contains(g);
