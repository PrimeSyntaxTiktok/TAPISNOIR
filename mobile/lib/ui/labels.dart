/// Textes liés au moteur : modes, événements, objets, succès, erreurs.
library;

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import 'art.dart';
import 'deck.dart';

String modeName(GameMode m) => switch (m) {
  GameMode.classic => tr('Classique', 'Classic'),
  GameMode.president => tr('Hiérarchie', 'Hierarchy'),
  GameMode.colors => tr('Couleurs', 'Colors'),
  GameMode.extreme => tr('Chaos extrême', 'Extreme Chaos'),
  GameMode.turbo => 'Turbo',
  GameMode.duel => tr('Duel', 'Duel'),
  GameMode.survival => tr('Survie', 'Survival'),
  GameMode.teams => tr('Équipes', 'Teams'),
  GameMode.tournament => tr('Tournoi', 'Tournament'),
  GameMode.custom => tr('Personnalisé', 'Custom'),
  _ => gameName(m.game),
};

String gameName(Game g) => switch (g) {
  Game.quinze => '+15',
  Game.president => tr('Président', 'President'),
  Game.huit => tr('8 américain', 'Crazy Eights'),
  Game.menteur => tr('Menteur', 'Liar'),
  Game.bataille => tr('Bataille', 'War'),
  Game.chevaux => tr('Petits chevaux', 'Ludo Horses'),
  Game.belote => 'Belote',
  Game.dame => tr('Dame de pique', 'Hearts'),
  Game.rami => tr('Rami', 'Rummy'),
  Game.puissance4 => tr('4 en ligne', 'Four in a Row'),
  Game.dames => tr('Dames', 'Draughts'),
  Game.reversi => 'Reversi',
  Game.morpion => tr('Morpion', 'Gomoku'),
  Game.navale => tr('Bataille navale', 'Battleships'),
  Game.yams => 'Yams',
  Game.chaos => 'Chaos',
};

String gameText(Game g) => switch (g) {
  Game.quinze => tr('Vide ta main. Gare aux +4, +6, +8 et +15.', 'Empty your hand. Beware of +4, +6, +8 and +15.'),
  Game.president => tr('Monte au pouvoir, ou finis dernier.', 'Rise to power, or end up last.'),
  Game.huit => tr('Même couleur, même valeur, et le 8 commande.', 'Same suit, same rank, and the 8 rules.'),
  Game.menteur => tr('Bluffe. Ou démasque.', 'Bluff. Or call it.'),
  Game.bataille => tr('La plus forte emporte tout.', 'The highest takes all.'),
  Game.chevaux => tr('Quatre chevaux, un dé, un seul centre.', 'Four horses, one die, one center.'),
  Game.belote => tr('Deux contre deux. Prends, annonce, emporte les plis.', 'Two against two. Take, call trumps, win the tricks.'),
  Game.dame => tr('Fuis les cœurs. Et surtout la dame.', 'Dodge the hearts. And above all the queen.'),
  Game.rami => tr('Suites, brelans, et la main vide.', 'Runs, sets, and an empty hand.'),
  Game.puissance4 => tr('Quatre jetons alignés. Avant lui.', 'Four discs in a row. Before them.'),
  Game.dames => tr('Prise obligatoire, rafles et dames volantes.', 'Forced captures, chains and flying kings.'),
  Game.reversi => tr('Encadre, retourne, domine le plateau.', 'Outflank, flip, own the board.'),
  Game.morpion => tr('Cinq d’affilée sur une grande grille.', 'Five in a row on a big board.'),
  Game.navale => tr('Trouve sa flotte. Coule-la.', 'Find their fleet. Sink it.'),
  Game.yams => tr('Cinq dés, trois lancers, treize cases.', 'Five dice, three rolls, thirteen boxes.'),
  Game.chaos => tr('Pouvoirs, événements et combinaisons.', 'Powers, events and combos.'),
};

Color gameColor(Game g) => const [
  Color(0xFFE5304E),
  Color(0xFFE0A93B),
  Color(0xFF2F6FE4),
  Color(0xFF9A4DE0),
  Color(0xFF8C98B4),
  Color(0xFF1FA866),
  Color(0xFF17A398),
  Color(0xFFD8326F),
  Color(0xFFFF8A1F),
  Color(0xFFF2C230),
  Color(0xFFB07A45),
  Color(0xFF12A15A),
  Color(0xFFFF3B5C),
  Color(0xFF2B8FD8),
  Color(0xFFE9B949),
  C.violet,
][g.index];

/// Modes d'un jeu ; seul le Chaos en a plusieurs.
List<GameMode> modesOf(Game g) => [
  for (final m in GameMode.values)
    if (m.game == g) m,
];

/// Cri de l'avant-dernière carte.
String callWord(RulesConfig c) => switch (c.game) {
  Game.quinze => tr('UNE !', 'ONE!'),
  Game.huit => tr('CARTE !', 'CARD!'),
  _ => 'CHAOS !',
};

String houseName(HouseRule h) => switch (h) {
  HouseRule.stack => tr('Même + sur même +', 'Same + on same +'),
  HouseRule.blackLoses => tr('Finir sur une noire : perdu', 'Ending on a black card loses'),
  HouseRule.keepDrawing => tr('Piocher jusqu’à pouvoir jouer', 'Draw until playable'),
  HouseRule.revolution => tr('Révolution au carré', 'Four of a kind: revolution'),
  HouseRule.twoCloses => tr('Le 2 ferme le pli', 'The 2 closes the trick'),
  HouseRule.twoLoses => tr('Finir sur un 2 : dernier', 'Ending on a 2: last'),
  HouseRule.equalSkips => tr('Même valeur : le suivant saute', 'Same rank: next player skipped'),
  HouseRule.deepWar => tr('Deux cartes cachées en bataille', 'Two hidden cards in a war'),
  HouseRule.exactHome => tr('Compte exact pour le centre', 'Exact roll to reach the center'),
};
String modeNameOf(String id) => modeName(GameMode.values.asNameMap()[id] ?? GameMode.quinze);

String modeText(GameMode m) => switch (m) {
  GameMode.classic => tr('Même couleur ou valeur plus haute.', 'Same color or higher value.'),
  GameMode.president => tr('Toujours plus haut. Le dernier paie le premier.', 'Always higher. Last pays first.'),
  GameMode.colors => tr('Même couleur ou même valeur.', 'Same color or same value.'),
  GameMode.extreme => tr('9 événements, attaques cumulées.', '9 events, stacked attacks.'),
  GameMode.turbo => tr('5 secondes par tour.', '5 seconds per turn.'),
  GameMode.duel => tr('Un contre un.', 'One on one.'),
  GameMode.survival => tr('Le dernier de chaque manche est éliminé.', 'Last of each round is out.'),
  GameMode.teams => tr('2 contre 2, 3 contre 3 ou 4 contre 4.', '2v2, 3v3 or 4v4.'),
  GameMode.tournament => tr('Huit joueurs, trois tours, un champion.', 'Eight players, three stages, one champion.'),
  GameMode.custom => tr('Tes règles.', 'Your rules.'),
  _ => gameText(m.game),
};

Color modeColor(GameMode m) => m.game != Game.chaos
    ? gameColor(m.game)
    : const [
        C.blue, C.gold, C.green, C.red, Color(0xFFFF7A2E), Color(0xFF14C8C8), Color(0xFF7F90B8), Color(0xFF4C9BFF), C.violet, Color(0xFFF03CC8), //
      ][m.index];

void paintMode(Canvas c, Rect r, GameMode m) {
  switch (m) {
    case GameMode.classic:
      paintMark(c, r);
    case GameMode.president:
      paintTitle(c, r, 0);
    case GameMode.colors:
      for (final s in Suit.values) {
        paintSuit(c, Rect.fromLTWH(r.left + (s.index % 2) * r.width * .52, r.top + (s.index ~/ 2) * r.height * .52, r.width * .46, r.height * .46), s, color: suitColor(s));
      }
    case GameMode.extreme:
      paintPower(c, r, Power.chaos);
    case GameMode.turbo:
      paintSuit(c, r, Suit.yellow, color: modeColor(m));
    case GameMode.duel:
      paintPower(c, r, Power.attack);
    case GameMode.survival:
      paintAvatar(c, r, 'skull');
    case GameMode.teams:
      paintPower(c, r, Power.shield);
    case GameMode.tournament:
      paintTrophy(c, r);
    case GameMode.custom:
      inBox(c, r, () {
        for (final (y, x, k) in [(22.0, 66.0, C.red), (50.0, 32.0, C.gold), (78.0, 58.0, C.blue)]) {
          c
            ..drawLine(Offset(6, y), Offset(94, y), line(C.grey, 8))
            ..drawCircle(Offset(x, y), 13, fill(k))
            ..drawCircle(Offset(x, y), 5, fill(Colors.white));
        }
      });
    case _:
      paintGame(c, r, m.game);
  }
}

/// Emblème d'un jeu, lisible à 36 comme à 120 pixels.
void paintGame(Canvas c, Rect r, Game g) => inBox(c, r, () {
  void card(String code, double x, double y, double w, double a) {
    c
      ..save()
      ..translate(x, y)
      ..rotate(a)
      ..drawRRect(RRect.fromRectXY(Rect.fromCenter(center: const Offset(1.5, 3), width: w, height: w / .7), w * .1, w * .1), fill(const Color(0x66000000)))
      ..scale(w / 252)
      ..translate(-126, -180);
    final k = GameCard.parse('$code.0');
    k.pip != null ? paintFrench(c, k) : paintQuinze(c, k);
    c.restore();
  }

  switch (g) {
    case Game.quinze:
      card('r+2', 28, 54, 42, -.28);
      card('b7', 72, 54, 42, .28);
      card('n+15', 50, 50, 54, 0);
    case Game.president:
      card('s2', 34, 60, 46, -.2);
      card('h13', 64, 60, 46, .16);
      c
        ..drawPath(svg('M26 34 L22 8 L38 20 L50 3 L62 20 L78 8 L74 34 Z'), grad(const Rect.fromLTWH(20, 0, 60, 36), const [Color(0xFFFFF1C9), C.gold, Color(0xFFB9781A)]))
        ..drawPath(svg('M26 34 L22 8 L38 20 L50 3 L62 20 L78 8 L74 34 Z'), line(const Color(0xFF4A2C05), 2));
    case Game.huit:
      card('h8', 34, 52, 50, -.2);
      card('s8', 66, 52, 50, .18);
    case Game.menteur:
      for (final (x, a) in const [(30.0, -.3), (50.0, 0.0), (70.0, .3)]) {
        c
          ..save()
          ..translate(x, 44)
          ..rotate(a);
        final q = RRect.fromRectXY(const Rect.fromLTWH(-21, -30, 42, 60), 5, 5);
        c
          ..drawRRect(q.shift(const Offset(1.5, 3)), fill(const Color(0x66000000)))
          ..drawRRect(q, fill(const Color(0xFFF5EFDF)))
          ..drawRRect(q.deflate(3), grad(q.outerRect, const [Color(0xFF7B35C4), Color(0xFF34105E)]))
          ..drawRRect(q.deflate(7), line(const Color(0x66FFFFFF), 1.2))
          ..restore();
      }
      c
        ..drawPath(svg('M8 62 C20 54 38 56 50 64 C62 56 80 54 92 62 C92 82 78 94 66 92 C58 91 54 84 50 80 C46 84 42 91 34 92 C22 94 8 82 8 62 Z'), fill(const Color(0xFF14151B)))
        ..drawPath(svg('M8 62 C20 54 38 56 50 64 C62 56 80 54 92 62 C92 82 78 94 66 92 C58 91 54 84 50 80 C46 84 42 91 34 92 C22 94 8 82 8 62 Z'), line(const Color(0xFFE9BE62), 3))
        ..drawPath(svg('M22 72 Q32 64 42 74 Q31 82 22 72 Z M78 72 Q68 64 58 74 Q69 82 78 72 Z'), fill(Colors.white));
    case Game.bataille:
      card('s14', 30, 50, 50, -.14);
      card('h14', 70, 50, 50, .14);
      c
        ..drawPath(svg('M56 22 L38 54 L49 54 L43 80 L64 44 L52 44 Z'), line(const Color(0xFF14151B), 7))
        ..drawPath(svg('M56 22 L38 54 L49 54 L43 80 L64 44 L52 44 Z'), fill(C.gold));
    case Game.chevaux:
      paintHorse(c, const Rect.fromLTWH(2, 4, 62, 88), const Color(0xFF1FA866));
      paintDie(c, const Rect.fromLTWH(54, 52, 42, 42), 6);
    case Game.belote:
      card('h11', 34, 54, 46, -.2);
      card('h9', 66, 54, 46, .18);
      c
        ..drawCircle(const Offset(50, 16), 11, grad(const Rect.fromLTWH(39, 5, 22, 22), const [Color(0xFFFFF1C9), C.gold, Color(0xFFB9781A)]))
        ..drawCircle(const Offset(50, 16), 11, line(const Color(0xFF4A2C05), 2));
    case Game.dame:
      card('h14', 32, 56, 44, -.22);
      card('s12', 64, 50, 52, .14);
    case Game.rami:
      card('c7', 30, 56, 40, -.3);
      card('c8', 50, 50, 40, 0);
      card('c9', 70, 56, 40, .3);
    case Game.puissance4:
      final b = RRect.fromRectXY(const Rect.fromLTWH(8, 18, 84, 72), 10, 10);
      c
        ..drawRRect(b.shift(const Offset(0, 4)), fill(const Color(0x66000000)))
        ..drawRRect(b, grad(b.outerRect, const [Color(0xFF3B78FF), Color(0xFF1F4FD8), Color(0xFF0E2A7A)]));
      for (var r = 0; r < 3; r++) {
        for (var k = 0; k < 4; k++) {
          final o = Offset(21 + k * 19.3, 32 + r * 22), v = const [0, 0, 1, 0, 0, 2, 1, 0, 2, 1, 2, 1][r * 4 + k];
          c.drawCircle(
            o,
            8,
            fill(
              v == 0
                  ? const Color(0xFF07112E)
                  : v == 1
                  ? const Color(0xFFE5304E)
                  : const Color(0xFFF2C230),
            ),
          );
        }
      }
    case Game.dames:
      final b = RRect.fromRectXY(const Rect.fromLTWH(6, 6, 88, 88), 10, 10);
      c
        ..drawRRect(b.shift(const Offset(0, 4)), fill(const Color(0x66000000)))
        ..drawRRect(b, grad(b.outerRect, const [Color(0xFF8A5A33), Color(0xFF4A2C17)]))
        ..save()
        ..clipRRect(b.deflate(6));
      for (var k = 0; k < 16; k++) {
        c.drawRect(Rect.fromLTWH(12 + (k % 4) * 19, 12 + (k ~/ 4) * 19, 19, 19), fill((k % 4 + k ~/ 4).isOdd ? const Color(0xFF6B3E20) : const Color(0xFFE9D3AE)));
      }
      c.restore();
      for (final (o, k) in const [(Offset(40, 40), Color(0xFF2B1F1A)), (Offset(62, 62), Color(0xFFF3E6C8))]) {
        c
          ..drawCircle(o + const Offset(0, 3), 15, fill(const Color(0x88000000)))
          ..drawCircle(o, 15, grad(Rect.fromCircle(center: o, radius: 15), [shade(k, .35), k, shade(k, -.4)]))
          ..drawCircle(o, 10, line(shade(k, k.computeLuminance() > .5 ? -.25 : .2), 2));
      }
      c
        ..drawPath(svg('M53 66 L52 56 L57 60 L62 53 L67 60 L72 56 L71 66 Z'), grad(const Rect.fromLTWH(52, 53, 20, 13), const [Color(0xFFFFF1C9), C.gold, Color(0xFFB9781A)]))
        ..drawPath(svg('M53 66 L52 56 L57 60 L62 53 L67 60 L72 56 L71 66 Z'), line(const Color(0xFF4A2C05), 1.2));
    case Game.reversi:
      final b = RRect.fromRectXY(const Rect.fromLTWH(8, 8, 84, 84), 10, 10);
      c
        ..drawRRect(b.shift(const Offset(0, 4)), fill(const Color(0x66000000)))
        ..drawRRect(b, grad(b.outerRect, const [Color(0xFF15834F), Color(0xFF094A2B)]));
      for (var i = 1; i < 4; i++) {
        c
          ..drawLine(Offset(8 + i * 21.0, 12), Offset(8 + i * 21.0, 88), line(const Color(0xFF07391F), 1.5))
          ..drawLine(Offset(12, 8 + i * 21.0), Offset(88, 8 + i * 21.0), line(const Color(0xFF07391F), 1.5));
      }
      for (final (o, d) in const [(Offset(39.5, 39.5), true), (Offset(60.5, 60.5), true), (Offset(60.5, 39.5), false), (Offset(39.5, 60.5), false)]) {
        final r = Rect.fromCircle(center: o, radius: 9);
        c
          ..drawCircle(o + const Offset(0, 2), 9, fill(const Color(0x88000000)))
          ..drawCircle(o, 9, grad(r, d ? const [Color(0xFF4A505E), Color(0xFF050608)] : const [Colors.white, Color(0xFFBDB9AE)]));
      }
    case Game.morpion:
      final b = RRect.fromRectXY(const Rect.fromLTWH(6, 6, 88, 88), 14, 14);
      c
        ..drawRRect(b.shift(const Offset(0, 4)), fill(const Color(0x66000000)))
        ..drawRRect(b, grad(b.outerRect, const [Color(0xFF1A2033), Color(0xFF0A0C14)]));
      for (var i = 1; i < 5; i++) {
        c
          ..drawLine(Offset(6 + i * 17.6, 12), Offset(6 + i * 17.6, 88), line(const Color(0x33FFFFFF), 1))
          ..drawLine(Offset(12, 6 + i * 17.6), Offset(88, 6 + i * 17.6), line(const Color(0x33FFFFFF), 1));
      }
      Paint pen(Color k, double w, [bool glow = false]) => Paint()
        ..color = glow ? k.withValues(alpha: .6) : k
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round
        ..maskFilter = glow ? const MaskFilter.blur(BlurStyle.normal, 4) : null;
      final x = svg('M20 20 L40 40 M40 20 L20 40 M56 56 L76 76 M76 56 L56 76');
      final o = Path()
        ..addOval(Rect.fromCircle(center: const Offset(66, 31), radius: 11))
        ..addOval(Rect.fromCircle(center: const Offset(31, 67), radius: 11));
      c
        ..drawPath(x, pen(const Color(0xFFFF3B5C), 9, true))
        ..drawPath(x, pen(const Color(0xFFFF6B83), 6))
        ..drawPath(o, pen(const Color(0xFF3BA8FF), 9, true))
        ..drawPath(o, pen(const Color(0xFF6BC0FF), 6));
    case Game.navale:
      final b = RRect.fromRectXY(const Rect.fromLTWH(6, 6, 88, 88), 14, 14);
      c
        ..drawRRect(b.shift(const Offset(0, 4)), fill(const Color(0x66000000)))
        ..drawRRect(b, grad(b.outerRect, const [Color(0xFF0F4C78), Color(0xFF061F36)]))
        ..drawPath(svg('M10 36 Q20 30 30 36 Q40 42 50 36 Q60 30 70 36 Q80 42 90 36 M10 78 Q20 72 30 78 Q40 84 50 78 Q60 72 70 78 Q80 84 90 78'), line(const Color(0x3399D6FF), 2.5));
      final hull = svg('M14 56 L86 56 L76 72 L24 72 Z');
      c
        ..drawPath(svg('M40 56 L40 44 L62 44 L62 56 Z M48 44 L48 34 L56 34 L56 44 Z'), grad(const Rect.fromLTWH(40, 34, 22, 22), const [Color(0xFFB7C2D3), Color(0xFF5E6B80)]))
        ..drawPath(hull, grad(const Rect.fromLTWH(14, 56, 72, 16), const [Color(0xFF9AA7BC), Color(0xFF3E4A5E)]))
        ..drawPath(hull, line(const Color(0xFF1C2330), 2))
        ..drawCircle(
          const Offset(70, 30),
          14,
          Paint()
            ..color = const Color(0xCCFF6A1F)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        )
        ..drawCircle(const Offset(70, 30), 8, grad(const Rect.fromLTWH(62, 22, 16, 16), const [Color(0xFFFFF1A8), Color(0xFFFF8A1F), Color(0xFFD62E1F)]));
    case Game.yams:
      paintDie(c, const Rect.fromLTWH(4, 30, 50, 50), 5);
      c
        ..save()
        ..translate(70, 44)
        ..rotate(.35)
        ..translate(-24, -24);
      paintDie(c, const Rect.fromLTWH(0, 0, 48, 48), 6);
      c.restore();
    case Game.chaos:
      paintVortex(c, const Rect.fromLTWH(4, 4, 92, 92));
      c.drawCircle(const Offset(50, 50), 7, fill(Colors.white));
  }
});

final Path _horse = svg('M30 82 C30 66 44 58 44 46 C38 50 30 54 24 52 C18 50 16 44 20 40 C28 30 32 18 46 12 L48 4 L56 11 C74 14 82 32 80 54 C79 66 74 72 74 82 Z');

/// Pion du jeu des petits chevaux : tête tournée, socle vernis.
void paintHorse(Canvas c, Rect r, Color k) => inBox(c, r, () {
  const box = Rect.fromLTWH(16, 4, 66, 92);
  c
    ..drawOval(const Rect.fromLTWH(14, 84, 76, 15), fill(const Color(0x55000000)))
    ..drawRRect(
      RRect.fromRectXY(const Rect.fromLTWH(20, 80, 62, 15), 7, 7),
      grad(const Rect.fromLTWH(20, 80, 62, 15), [shade(k, .35), shade(k, -.45)], a: Alignment.centerLeft, b: Alignment.centerRight),
    )
    ..drawPath(_horse, grad(box, [shade(k, .5), k, shade(k, -.5)], a: Alignment.centerLeft, b: Alignment.centerRight))
    ..drawPath(_horse, line(shade(k, -.65), 2.6))
    ..drawPath(svg('M56 11 C66 22 70 34 68 48 C66 60 62 66 62 80 L74 82 C74 72 79 66 80 54 C82 32 74 14 56 11 Z'), fill(shade(k, -.35)))
    ..drawPath(svg('M40 20 C34 28 31 34 26 42'), line(Colors.white.withValues(alpha: .5), 3))
    ..drawCircle(const Offset(45, 27), 3.4, fill(const Color(0xFF14151B)))
    ..drawCircle(const Offset(46, 26), 1.1, fill(Colors.white));
});

const List<List<int>> _pips = [
  [4],
  [0, 8],
  [0, 4, 8],
  [0, 2, 6, 8],
  [0, 2, 4, 6, 8],
  [0, 2, 3, 5, 6, 8],
];

/// Dé ivoire ; 0 : face sans points.
void paintDie(Canvas c, Rect r, int n) => inBox(c, r, () {
  final q = RRect.fromRectXY(const Rect.fromLTWH(5, 5, 90, 90), 20, 20);
  c
    ..drawRRect(q.shift(const Offset(3, 7)), fill(const Color(0x55000000)))
    ..drawRRect(q, grad(unit, const [Colors.white, Color(0xFFF6F0E2), Color(0xFFCFC5AE)]))
    ..drawRRect(q.deflate(6), grad(unit, const [Color(0x00FFFFFF), Color(0x40FFFFFF)]))
    ..drawRRect(q, line(const Color(0xFFB3A88F), 1.5));
  if (n < 1) return;
  for (final i in _pips[n - 1]) {
    final o = Offset(26 + (i % 3) * 24, 26 + (i ~/ 3) * 24);
    c
      ..drawCircle(o + const Offset(.8, 1.4), 9, fill(Colors.white))
      ..drawCircle(o, 9, grad(Rect.fromCircle(center: o, radius: 9), const [Color(0xFF05060A), Color(0xFF3A3F50)]));
  }
});

void paintTrophy(Canvas c, Rect r) => inBox(c, r, () {
  final g = grad(unit, const [Color(0xFFFFF1C9), C.gold, Color(0xFFE08E1A)]);
  c
    ..drawPath(svg('M24 18 C2 14 4 52 34 54 M76 18 C98 14 96 52 66 54'), line(C.gold, 8))
    ..drawPath(svg('M20 6 L80 6 C82 44 70 62 56 66 L56 78 L70 84 L74 96 L26 96 L30 84 L44 78 L44 66 C30 62 18 44 20 6 Z'), g);
  paintVortex(c, const Rect.fromLTWH(34, 14, 32, 32), colors: const [C.red, C.violet, C.blue]);
});

String botLevelName(BotLevel l) => switch (l) {
  BotLevel.easy => tr('Facile', 'Easy'),
  BotLevel.normal => 'Normal',
  BotLevel.hard => tr('Difficile', 'Hard'),
  BotLevel.expert => 'Expert',
};

String eventName(ChaosEvent e) => switch (e) {
  ChaosEvent.storm => tr('Tempête de cartes', 'Card storm'),
  ChaosEvent.reversal => tr('Renversement', 'Reversal'),
  ChaosEvent.reshuffle => tr('Grand mélange', 'Great shuffle'),
  ChaosEvent.royalTax => tr('Taxe royale', 'Royal tax'),
  ChaosEvent.revolution => tr('Révolution', 'Revolution'),
  ChaosEvent.doublePower => tr('Double pouvoir', 'Double power'),
  ChaosEvent.silence => 'Silence',
  ChaosEvent.rush => tr('Précipitation', 'Rush'),
  ChaosEvent.gift => tr('Cadeau empoisonné', 'Poisoned gift'),
};
String eventText(ChaosEvent e) => switch (e) {
  ChaosEvent.storm => tr('Tout le monde pioche une carte.', 'Everyone draws a card.'),
  ChaosEvent.reversal => tr('Le sens du jeu s’inverse.', 'The direction reverses.'),
  ChaosEvent.reshuffle => tr('Toutes les mains sont redistribuées.', 'All hands are dealt again.'),
  ChaosEvent.royalTax => tr('Le joueur en tête pioche 2 cartes.', 'The leader draws 2 cards.'),
  ChaosEvent.revolution => tr('Les petites valeurs battent les grandes.', 'Low values beat high ones.'),
  ChaosEvent.doublePower => tr('La prochaine attaque, blocage ou vol compte double.', 'Next attack, block or steal is doubled.'),
  ChaosEvent.silence => tr('Aucun pouvoir pendant un tour.', 'No powers for one round.'),
  ChaosEvent.rush => tr('Deux fois moins de temps pour jouer.', 'Half the time to play.'),
  ChaosEvent.gift => tr('Chacun donne une carte à son voisin.', 'Everyone gives a card to their neighbor.'),
};
Color eventColor(ChaosEvent e) => const [
  C.blue, Color(0xFFB05CFF), Color(0xFFF03CC8), C.gold, C.red, Color(0xFFFF7A2E), Color(0xFF7F90B8), Color(0xFFFFB020), C.green, //
][e.index];

String cosmeticName(Cosmetic c) => _names[c.key]?[app.settings.lang == 'en' ? 1 : 0] ?? c.id;

const Map<String, List<String>> _names = {
  'back.classic': ['Classique', 'Classic'], 'back.neon': ['Néon', 'Neon'], 'back.carbon': ['Carbone', 'Carbon'], //
  'back.royal': ['Royal', 'Royal'], 'back.ice': ['Glace', 'Ice'], 'back.fire': ['Feu', 'Fire'], 'back.cyber': ['Cyber', 'Cyber'],
  'back.galaxy': ['Galaxie', 'Galaxy'], 'back.holo': ['Holographique', 'Holographic'], 'back.gold': ['Or', 'Gold'],
  'table.casino': ['Casino', 'Casino'], 'table.dark': ['Sombre', 'Dark'], 'table.wood': ['Bois', 'Wood'], 'table.neon': ['Néon', 'Neon'],
  'table.marble': ['Marbre', 'Marble'], 'table.royal': ['Royal', 'Royal'], 'table.future': ['Futuriste', 'Futuristic'],
  'table.volcano': ['Volcan', 'Volcano'], 'table.galaxy': ['Galaxie', 'Galaxy'], 'table.custom': ['Signature', 'Signature'],
  'avatar.fox': ['Renard', 'Fox'], 'avatar.robot': ['Robot', 'Robot'], 'avatar.cat': ['Chat', 'Cat'], 'avatar.ghost': ['Fantôme', 'Ghost'],
  'avatar.owl': ['Hibou', 'Owl'], 'avatar.alien': ['Alien', 'Alien'], 'avatar.panda': ['Panda', 'Panda'], 'avatar.ninja': ['Ninja', 'Ninja'],
  'avatar.pirate': ['Pirate', 'Pirate'], 'avatar.wizard': ['Sorcier', 'Wizard'], 'avatar.skull': ['Crâne', 'Skull'],
  'avatar.dragon': ['Dragon', 'Dragon'], 'avatar.king': ['Roi', 'King'], 'avatar.phoenix': ['Phénix', 'Phoenix'],
  'frame.plain': ['Simple', 'Plain'], 'frame.blue': ['Azur', 'Azure'], 'frame.violet': ['Prisme', 'Prism'], 'frame.spikes': ['Pointes', 'Spikes'],
  'frame.laurel': ['Lauriers', 'Laurel'], 'frame.flame': ['Flammes', 'Flames'], 'frame.crown': ['Couronne', 'Crown'],
  'title.rookie': ['Recrue', 'Rookie'], 'title.bluffer': ['Bluffeur', 'Bluffer'], 'title.saboteur': ['Saboteur', 'Saboteur'],
  'title.strategist': ['Stratège', 'Strategist'], 'title.untouchable': ['Intouchable', 'Untouchable'], 'title.tyrant': ['Tyran', 'Tyrant'],
  'title.chaosLord': ['Maître du Chaos', 'Chaos Lord'],
  'emote.laugh': ['Rire', 'Laugh'], 'emote.cool': ['Cool', 'Cool'], 'emote.angry': ['Colère', 'Angry'], 'emote.cry': ['Larmes', 'Tears'],
  'emote.wow': ['Choc', 'Wow'], 'emote.evil': ['Diabolique', 'Evil'], 'emote.sleep': ['Dodo', 'Sleepy'], 'emote.boom': ['Boum', 'Boom'],
  'emote.heart': ['Cœur', 'Heart'], 'emote.clown': ['Clown', 'Clown'],
  'effect.confetti': ['Confettis', 'Confetti'], 'effect.stars': ['Étoiles', 'Stars'], 'effect.lightning': ['Foudre', 'Lightning'],
  'effect.embers': ['Braises', 'Embers'], 'effect.vortex': ['Tourbillon', 'Vortex'],
  'banner.night': ['Nuit', 'Night'], 'banner.sunset': ['Crépuscule', 'Sunset'], 'banner.ocean': ['Océan', 'Ocean'],
  'banner.forest': ['Forêt', 'Forest'], 'banner.plasma': ['Plasma', 'Plasma'], 'banner.gold': ['Or', 'Gold'],
  'back.chess': ['Échiquier', 'Chessboard'],
  'back.tartan': ['Tartan', 'Tartan'],
  'back.velvet': ['Velours', 'Velvet'],
  'back.sunburst': ['Soleil', 'Sunburst'],
  'back.honeycomb': ['Alvéoles', 'Honeycomb'],
  'back.deco': ['Art déco', 'Art deco'],
  'back.waves': ['Vagues', 'Waves'],
  'back.sakura': ['Sakura', 'Sakura'],
  'back.guilloche': ['Guilloché', 'Guilloche'],
  'back.scales': ['Écailles', 'Scales'],
  'back.pearl': ['Nacre', 'Pearl'],
  'back.emerald': ['Émeraude', 'Emerald'],
  'back.ruby': ['Rubis', 'Ruby'],
  'back.sapphire': ['Saphir', 'Sapphire'],
  'back.aurora': ['Aurore', 'Aurora'],
  'back.obsidian': ['Obsidienne', 'Obsidian'],
  'back.diamond': ['Diamant', 'Diamond'],
  'table.chess': ['Échiquier', 'Chessboard'],
  'table.velvet': ['Velours', 'Velvet'],
  'table.desert': ['Désert', 'Desert'],
  'table.carbon': ['Carbone', 'Carbon'],
  'table.emerald': ['Émeraude', 'Emerald'],
  'table.jungle': ['Jungle', 'Jungle'],
  'table.ocean': ['Océan', 'Ocean'],
  'table.ice': ['Banquise', 'Ice field'],
  'table.sakura': ['Sakura', 'Sakura'],
  'table.midnight': ['Minuit', 'Midnight'],
  'table.aurora': ['Aurore', 'Aurora'],
  'table.gold': ['Or massif', 'Solid gold'],
  'avatar.rabbit': ['Lapin', 'Rabbit'],
  'avatar.frog': ['Grenouille', 'Frog'],
  'avatar.bear': ['Ours', 'Bear'],
  'avatar.lion': ['Lion', 'Lion'],
  'avatar.wolf': ['Loup', 'Wolf'],
  'avatar.tiger': ['Tigre', 'Tiger'],
  'avatar.vampire': ['Vampire', 'Vampire'],
  'avatar.unicorn': ['Licorne', 'Unicorn'],
  'avatar.astronaut': ['Astronaute', 'Astronaut'],
  'avatar.samurai': ['Samouraï', 'Samurai'],
  'avatar.joker': ['Joker', 'Joker'],
  'avatar.queen': ['Reine', 'Queen'],
  'frame.gold': ['Or', 'Gold'],
  'frame.neon': ['Néon', 'Neon'],
  'frame.ice': ['Givre', 'Frost'],
  'frame.emerald': ['Émeraude', 'Emerald'],
  'frame.ruby': ['Rubis', 'Ruby'],
  'frame.thorns': ['Épines', 'Thorns'],
  'frame.stars': ['Constellation', 'Constellation'],
  'frame.aurora': ['Aurore', 'Aurora'],
  'frame.wings': ['Ailes', 'Wings'],
  'frame.diamond': ['Diamant', 'Diamond'],
  'title.lucky': ['Chanceux', 'Lucky'],
  'title.croupier': ['Croupier', 'Dealer'],
  'title.joker': ['Joker', 'Joker'],
  'title.jockey': ['Jockey', 'Jockey'],
  'title.gambler': ['Flambeur', 'Gambler'],
  'title.detective': ['Détective', 'Detective'],
  'title.shark': ['Requin', 'Shark'],
  'title.nightOwl': ['Oiseau de nuit', 'Night owl'],
  'title.ace': ['As du tapis', 'Table ace'],
  'title.liar': ['Menteur pro', 'Pro liar'],
  'title.president': ['Président', 'President'],
  'title.plusKing': ['Roi du +15', '+15 King'],
  'title.warlord': ['Seigneur de guerre', 'Warlord'],
  'title.maestro': ['Maestro', 'Maestro'],
  'title.iceCold': ['Sang-froid', 'Ice cold'],
  'title.virtuoso': ['Virtuose', 'Virtuoso'],
  'title.mastermind': ['Cerveau', 'Mastermind'],
  'title.oracle': ['Oracle', 'Oracle'],
  'title.magnate': ['Magnat', 'Magnate'],
  'title.phantom': ['Fantôme du tapis', 'Table phantom'],
  'title.emperor': ['Empereur', 'Emperor'],
  'title.immortal': ['Immortel', 'Immortal'],
  'title.undefeated': ['Invaincu', 'Undefeated'],
  'title.blackLegend': ['Légende du Tapis Noir', 'Tapis Noir Legend'],
  'emote.wink': ['Clin d’œil', 'Wink'],
  'emote.tongue': ['Langue', 'Tongue'],
  'emote.love': ['Coup de foudre', 'In love'],
  'emote.sweat': ['Sueur', 'Sweat'],
  'emote.nerd': ['Génie', 'Genius'],
  'emote.money': ['Jackpot', 'Jackpot'],
  'emote.ice': ['Gelé', 'Frozen'],
  'emote.fire': ['En feu', 'On fire'],
  'emote.star': ['Étoile', 'Star'],
  'emote.crown': ['Couronne', 'Crown'],
  'effect.hearts': ['Cœurs', 'Hearts'],
  'effect.snow': ['Neige', 'Snow'],
  'effect.bubbles': ['Bulles', 'Bubbles'],
  'effect.petals': ['Pétales', 'Petals'],
  'effect.cards': ['Pluie de cartes', 'Card rain'],
  'effect.coins': ['Pièces', 'Coins'],
  'effect.fireworks': ['Feu d’artifice', 'Fireworks'],
  'effect.goldrain': ['Pluie d’or', 'Gold rain'],
  'banner.crimson': ['Pourpre', 'Crimson'],
  'banner.rose': ['Rose', 'Rose'],
  'banner.jungle': ['Jungle', 'Jungle'],
  'banner.desert': ['Désert', 'Desert'],
  'banner.carbon': ['Carbone', 'Carbon'],
  'banner.ice': ['Glacier', 'Glacier'],
  'banner.sakura': ['Sakura', 'Sakura'],
  'banner.storm': ['Orage', 'Storm'],
  'banner.lava': ['Lave', 'Lava'],
  'banner.emerald': ['Émeraude', 'Emerald'],
  'banner.neon': ['Néon', 'Neon'],
  'banner.midnight': ['Minuit', 'Midnight'],
  'banner.royal': ['Royal', 'Royal'],
  'banner.aurora': ['Aurore', 'Aurora'],
  'banner.cosmos': ['Cosmos', 'Cosmos'],
  'banner.diamond': ['Diamant', 'Diamond'],
};

String playerTitle(String id) => _names['title.$id']?[app.settings.lang == 'en' ? 1 : 0] ?? '';

const Map<String, List<Color>> bannerColors = {
  'night': [Color(0xFF26325C), Color(0xFF10162B)], 'sunset': [Color(0xFFFF7A4B), Color(0xFF7A1F6B)], //
  'ocean': [Color(0xFF1AA3C9), Color(0xFF123A8C)], 'forest': [Color(0xFF2FA866), Color(0xFF0C3A2E)],
  'plasma': [Color(0xFFF03CC8), Color(0xFF3A1BB5)], 'gold': [Color(0xFFE9AE3C), Color(0xFF7A4A08)],
  'crimson': [Color(0xFFD7263D), Color(0xFF3D0712)], 'rose': [Color(0xFFFF8FB8), Color(0xFF8A1F5A)],
  'jungle': [Color(0xFF3FBF5A), Color(0xFF07301C)], 'desert': [Color(0xFFF2B866), Color(0xFF8A4A1C)],
  'carbon': [Color(0xFF3A404E), Color(0xFF0E1016)], 'ice': [Color(0xFFBDEBFF), Color(0xFF2B6CB5)],
  'sakura': [Color(0xFFFFC2D6), Color(0xFF6B2A5A)], 'storm': [Color(0xFF52607E), Color(0xFF12172A)],
  'lava': [Color(0xFFFF6A1F), Color(0xFF2A0606)], 'emerald': [Color(0xFF1FD08A), Color(0xFF053A2A)],
  'neon': [Color(0xFF1C0F3F), Color(0xFF05020F)], 'midnight': [Color(0xFF1A2050), Color(0xFF04050F)],
  'royal': [Color(0xFF6A1FB5), Color(0xFF1E0838)], 'aurora': [Color(0xFF0B3A4A), Color(0xFF060A1E)],
  'cosmos': [Color(0xFF3A1B78), Color(0xFF04020E)], 'diamond': [Color(0xFFE8F6FF), Color(0xFF6C8CC2)],
};

String tierName(int t) => switch (t) {
  1 => tr('Rare', 'Rare'),
  2 => tr('Épique', 'Epic'),
  3 => tr('Légendaire', 'Legendary'),
  _ => tr('Commun', 'Common'),
};

const List<Color> tierColors = [Color(0xFF7F8AA8), Color(0xFF3A8DFF), Color(0xFFB05CFF), Color(0xFFFFB020)];

String kindName(CosmeticKind k) => switch (k) {
  CosmeticKind.back => tr('Dos', 'Backs'),
  CosmeticKind.table => tr('Tables', 'Tables'),
  CosmeticKind.avatar => 'Avatars',
  CosmeticKind.frame => tr('Cadres', 'Frames'),
  CosmeticKind.title => tr('Titres', 'Titles'),
  CosmeticKind.emote => tr('Réactions', 'Emotes'),
  CosmeticKind.effect => tr('Victoires', 'Victories'),
  CosmeticKind.banner => tr('Bannières', 'Banners'),
};

String statGoal(String stat, int n) => switch (stat) {
  'games' => tr('Jouer $n partie${n > 1 ? 's' : ''}', 'Play $n game${n > 1 ? 's' : ''}'),
  'wins' => tr('Gagner $n partie${n > 1 ? 's' : ''}', 'Win $n game${n > 1 ? 's' : ''}'),
  'bestStreak' => tr('$n victoires d’affilée', '$n wins in a row'),
  'combos' => tr('Poser $n combinaisons', 'Play $n combos'),
  'quads' => tr('Poser $n carré${n > 1 ? 's' : ''}', 'Play $n four${n > 1 ? 's' : ''} of a kind'),
  'attacks' => tr('Lancer $n attaques', 'Launch $n attacks'),
  'shields' => tr('Parer $n fois au bouclier', 'Shield $n times'),
  'swaps' => tr('Échanger $n mains', 'Swap $n hands'),
  'chaos' => tr('Jouer $n cartes Chaos', 'Play $n Chaos cards'),
  'reports' => tr('Dénoncer $n oublis', 'Report $n missed calls'),
  'played' => tr('Poser $n cartes', 'Play $n cards'),
  'powers' => tr('Jouer $n pouvoirs', 'Play $n powers'),
  'onlineGames' => tr('Jouer $n parties en ligne', 'Play $n online games'),
  'tournamentsWon' => tr('Gagner $n tournoi${n > 1 ? 's' : ''}', 'Win $n tournament${n > 1 ? 's' : ''}'),
  'duelsWon' => tr('Gagner $n duels', 'Win $n duels'),
  'ranked' => tr('Jouer $n partie${n > 1 ? 's' : ''} classée${n > 1 ? 's' : ''}', 'Play $n ranked game${n > 1 ? 's' : ''}'),
  'rankedWins' => tr('Gagner $n partie${n > 1 ? 's' : ''} classée${n > 1 ? 's' : ''}', 'Win $n ranked game${n > 1 ? 's' : ''}'),
  'podiums' => tr('Finir $n fois sur le podium', 'Finish on the podium $n time${n > 1 ? 's' : ''}'),
  'stacks' => tr('Renvoyer $n +N', 'Stack $n +N'),
  'bigPlus' => tr('Poser $n +6 ou plus', 'Play $n +6 or more'),
  'plus15' => tr('Poser $n +15', 'Play $n +15'),
  'caught' => tr('Démasquer $n menteur${n > 1 ? 's' : ''}', 'Catch $n liar${n > 1 ? 's' : ''}'),
  'wars' => tr('Gagner $n bataille${n > 1 ? 's' : ''}', 'Win $n war${n > 1 ? 's' : ''}'),
  'sixes' => tr('Faire $n six', 'Roll $n sixes'),
  'captures' => tr('Renvoyer $n cheva${n > 1 ? 'ux' : 'l'} à l’écurie', 'Capture $n horse${n > 1 ? 's' : ''}'),
  'revolutions' => tr('Lancer $n révolution${n > 1 ? 's' : ''}', 'Start $n revolution${n > 1 ? 's' : ''}'),
  'blocks' => tr('Bloquer $n fois', 'Block $n times'),
  'tricks' => tr('Remporter $n plis', 'Win $n tricks'),
  'takes' => tr('Prendre $n fois à la belote', 'Take $n times at Belote'),
  'contracts' => tr('Réussir $n contrat${n > 1 ? 's' : ''}', 'Make $n contract${n > 1 ? 's' : ''}'),
  'belotes' => tr('Annoncer $n belote${n > 1 ? 's' : ''}', 'Call $n belote${n > 1 ? 's' : ''}'),
  'capots' => tr('Faire $n capot${n > 1 ? 's' : ''}', 'Win all tricks $n time${n > 1 ? 's' : ''}'),
  'queens' => tr('Ramasser $n dame${n > 1 ? 's' : ''} de pique', 'Take the queen of spades $n time${n > 1 ? 's' : ''}'),
  'moons' => tr('Réussir $n grand chelem', 'Shoot the moon $n time${n > 1 ? 's' : ''}'),
  'clean' => tr('Finir $n donne${n > 1 ? 's' : ''} sans point', 'End $n hand${n > 1 ? 's' : ''} with no points'),
  'melds' => tr('Poser $n combinaison${n > 1 ? 's' : ''} au rami', 'Lay $n meld${n > 1 ? 's' : ''} at Rummy'),
  'layoffs' => tr('Compléter $n combinaison${n > 1 ? 's' : ''}', 'Lay off on $n meld${n > 1 ? 's' : ''}'),
  'outs' => tr('Finir $n fois la main vide', 'Go out $n time${n > 1 ? 's' : ''}'),
  'ramis' => tr('Faire $n rami${n > 1 ? 's' : ''} d’un coup', 'Go out in one go $n time${n > 1 ? 's' : ''}'),
  'fours' => tr('Aligner $n fois quatre jetons', 'Connect four $n time${n > 1 ? 's' : ''}'),
  'jumps' => tr('Prendre $n pion${n > 1 ? 's' : ''} aux dames', 'Capture $n piece${n > 1 ? 's' : ''} at Draughts'),
  'kings' => tr('Mener $n pion${n > 1 ? 's' : ''} à dame', 'Crown $n king${n > 1 ? 's' : ''}'),
  'flips' => tr('Retourner $n pions au Reversi', 'Flip $n discs at Reversi'),
  'wipeouts' => tr('Ne laisser aucun pion $n fois', 'Wipe out the board $n time${n > 1 ? 's' : ''}'),
  'fives' => tr('Aligner $n fois cinq', 'Make five in a row $n time${n > 1 ? 's' : ''}'),
  'hits' => tr('Toucher $n fois un navire', 'Hit a ship $n time${n > 1 ? 's' : ''}'),
  'sunk' => tr('Couler $n navire${n > 1 ? 's' : ''}', 'Sink $n ship${n > 1 ? 's' : ''}'),
  'yams' => tr('Faire $n Yams', 'Roll $n Yams'),
  'bonus' => tr('Décrocher $n fois la prime', 'Earn the bonus $n time${n > 1 ? 's' : ''}'),
  final s when s.startsWith('g.') => tr('Jouer $n partie${n > 1 ? 's' : ''} : ${_game(s)}', 'Play $n game${n > 1 ? 's' : ''}: ${_game(s)}'),
  final s when s.startsWith('v.') => tr('Gagner $n partie${n > 1 ? 's' : ''} : ${_game(s)}', 'Win $n game${n > 1 ? 's' : ''}: ${_game(s)}'),
  _ => stat,
};

String _game(String key) => gameName(Game.values.asNameMap()[key.substring(key.indexOf('.') + 1)] ?? Game.quinze);

String achievementName(String id) => switch (id) {
  'firstGame' => tr('Premiers pas', 'First steps'),
  'games10' => tr('Habitué', 'Regular'),
  'games50' => tr('Pilier de table', 'Table pillar'),
  'games200' => tr('Vétéran', 'Veteran'),
  'firstWin' => tr('Première couronne', 'First crown'),
  'wins10' => tr('Conquérant', 'Conqueror'),
  'wins50' => tr('Dynastie', 'Dynasty'),
  'streak3' => tr('En feu', 'On fire'),
  'streak7' => tr('Inarrêtable', 'Unstoppable'),
  'combo25' => tr('Assembleur', 'Combiner'),
  'combo150' => tr('Architecte', 'Architect'),
  'quad1' => tr('Carré parfait', 'Perfect four'),
  'quad10' => tr('Collectionneur', 'Collector'),
  'attack25' => tr('Agresseur', 'Aggressor'),
  'attack200' => tr('Fléau', 'Scourge'),
  'shield10' => tr('Garde', 'Guard'),
  'shield75' => tr('Forteresse', 'Fortress'),
  'swap15' => tr('Troqueur', 'Trader'),
  'chaos15' => tr('Agent du chaos', 'Chaos agent'),
  'report10' => tr('Œil de lynx', 'Eagle eye'),
  'cards1000' => tr('Mille cartes', 'Thousand cards'),
  'online10' => tr('Connecté', 'Connected'),
  'tournament1' => 'Champion',
  'duel10' => tr('Duelliste', 'Duelist'),
  'games500' => tr('Institution', 'Institution'),
  'wins100' => tr('Centurion', 'Centurion'),
  'wins250' => tr('Empire', 'Empire'),
  'streak12' => tr('Intouchable', 'Untouchable'),
  'cards5000' => tr('Cinq mille cartes', 'Five thousand cards'),
  'online50' => tr('Habitué du réseau', 'Net regular'),
  'online200' => tr('Figure du réseau', 'Net legend'),
  'ranked10' => tr('Compétiteur', 'Competitor'),
  'ranked100' => tr('Gladiateur', 'Gladiator'),
  'rankWin25' => tr('Grimpeur', 'Climber'),
  'podium25' => tr('Habitué du podium', 'Podium regular'),
  'podium100' => tr('Toujours devant', 'Always ahead'),
  'stack25' => tr('Renvoi d’ascenseur', 'Return to sender'),
  'plus15' => tr('Le grand +15', 'The big +15'),
  'plus15x10' => tr('Bourreau', 'Executioner'),
  'caught10' => tr('Flair', 'Good nose'),
  'caught50' => tr('Détecteur de mensonges', 'Lie detector'),
  'war25' => tr('Général', 'General'),
  'capture25' => tr('Chasseur', 'Hunter'),
  'six50' => tr('Main chaude', 'Hot hand'),
  'revol5' => tr('Révolutionnaire', 'Revolutionary'),
  'contract50' => tr('Preneur de génie', 'Born taker'),
  'belote10' => tr('Belote et rebelote', 'King and queen'),
  'capot5' => tr('Capot !', 'Clean sweep'),
  'tricks500' => tr('Ramasseur de plis', 'Trick collector'),
  'moon1' => tr('Grand chelem', 'Shot the moon'),
  'clean25' => tr('Mains propres', 'Clean hands'),
  'rami1' => 'Rami !',
  'outs25' => tr('Main vide', 'Empty hand'),
  'melds100' => tr('Bâtisseur', 'Builder'),
  'fours25' => tr('Aligneur', 'Lineup'),
  'jumps50' => tr('Sauteur', 'Jumper'),
  'kings10' => tr('Faiseur de dames', 'Kingmaker'),
  'flips500' => tr('Retourneur', 'Flipper'),
  'wipeout1' => tr('Table rase', 'Clean slate'),
  'fives25' => tr('Cinq de cœur', 'High five'),
  'sunk50' => tr('Amiral', 'Admiral'),
  'hits200' => tr('Canonnier', 'Gunner'),
  'yams1' => 'Yams !',
  'yams10' => tr('Roi des dés', 'Dice king'),
  'bonus10' => tr('Comptable', 'Bookkeeper'),
  final s when s.startsWith('play.') => '${tr('Habitué', 'Regular')} · ${_game(s)}',
  final s when s.startsWith('win.') => '${tr('Expert', 'Expert')} · ${_game(s)}',
  final s when s.startsWith('master.') => '${tr('Maître', 'Master')} · ${_game(s)}',
  _ => id,
};

const List<String> quickKeys = ['hi', 'gg', 'nice', 'ouch', 'hurry', 'thanks', 'oops', 'again'];
String quickText(String k) => switch (k) {
  'hi' => tr('Salut !', 'Hi!'),
  'gg' => tr('Bien joué !', 'Well played!'),
  'nice' => tr('Joli coup !', 'Nice move!'),
  'ouch' => tr('Aïe…', 'Ouch…'),
  'hurry' => tr('On se dépêche !', 'Hurry up!'),
  'thanks' => tr('Merci !', 'Thanks!'),
  'oops' => tr('Oups !', 'Oops!'),
  'again' => tr('On remet ça ?', 'Again?'),
  _ => '',
};

/// Message lisible pour chaque code d'erreur du moteur, du réseau ou de Firebase.
String errText(String code) {
  if (code.startsWith('config.')) return configText(code.substring(7));
  return switch (code) {
    'notPlayable' => tr('Cette carte ne passe pas.', 'That card doesn’t fit.'),
    'sameNumber' => tr('Seulement le même chiffre.', 'Same number only.'),
    'oneCard' => tr('Une seule carte à la fois.', 'One card at a time.'),
    'debt' => tr('Pose le même + ou pioche.', 'Play the same + or draw.'),
    'noMix' => tr('Un + ne se pose que sur le même +.', 'A + only goes on the same +.'),
    'needSuit' => tr('Choisis une couleur.', 'Pick a color.'),
    'mustDraw' => tr('Pioche d’abord.', 'Draw first.'),
    'alreadyDrew' => tr('Tu as déjà pioché.', 'You already drew.'),
    'giveCount' => tr('Ce n’est pas le bon nombre de cartes.', 'Wrong number of cards.'),
    'needRank' => tr('Choisis la valeur à annoncer.', 'Pick the rank to announce.'),
    'deadRank' => tr('Cette valeur est sortie du jeu.', 'That rank is out of the game.'),
    'nothingToDoubt' => tr('Rien à contester.', 'Nothing to challenge.'),
    'mustRoll' => tr('Lance d’abord.', 'Roll first.'),
    'badMove' => tr('Coup impossible.', 'Illegal move.'),
    'mustCapture' => tr('Prise obligatoire.', 'You must capture.'),
    'taken' => tr('Case déjà jouée.', 'Already played.'),
    'noRollLeft' => tr('Plus de lancer.', 'No roll left.'),
    'alreadyRolled' => tr('Choisis un cheval.', 'Pick a horse.'),
    'cannotMove' => tr('Ce cheval ne peut pas avancer.', 'That horse cannot move.'),
    'comboSize' => tr('Il faut le même nombre de cartes.', 'Same number of cards needed.'),
    'comboHigher' => tr('Il faut une valeur plus haute.', 'A higher value is needed.'),
    'comboMixed' => tr('Les valeurs doivent être identiques.', 'Values must match.'),
    'comboTooBig' => tr('Trop de cartes.', 'Too many cards.'),
    'powerAlone' => tr('Un pouvoir se joue seul.', 'Powers are played alone.'),
    'powerInCombo' => tr('Pas de pouvoir sur une combinaison.', 'No powers on a combo.'),
    'silence' => tr('Silence : aucun pouvoir.', 'Silence: no powers.'),
    'mustUseDrawn' => tr('Joue la carte piochée ou passe.', 'Play the drawn card or pass.'),
    'badTarget' => tr('Cible impossible.', 'Invalid target.'),
    'canPlay' => tr('Tu as une carte jouable.', 'You have a playable card.'),
    'mustLead' => tr('Tu dois ouvrir la pile.', 'You must lead.'),
    'badSuit' => tr('Choisis une autre couleur.', 'Pick another suit.'),
    'openTooLow' => tr('Il faut 51 points pour ouvrir.', '51 points needed to open.'),
    'notOpened' => tr('Ouvre d’abord avec 51 points.', 'Open with 51 points first.'),
    'badMeld' => tr('Ce n’est ni une suite ni un brelan.', 'That is neither a run nor a set.'),
    'sameCard' => tr('Pas la carte que tu viens de prendre.', 'Not the card you just took.'),
    'emptyDraw' => tr('Plus rien à prendre.', 'Nothing left to take.'),
    'columnFull' => tr('Colonne pleine.', 'Column full.'),
    'notInHand' => tr('Cette carte n’est plus dans ta main.', 'That card is no longer in your hand.'),
    'noWindow' => tr('Trop tard, ou il l’a déjà dit.', 'Too late, or already called.'),
    'reportsBlocked' => tr('Trop de fausses dénonciations.', 'Too many false reports.'),
    'cannotCall' => tr('Pas maintenant.', 'Not now.'),
    'notYourTurn' || 'stale' || 'wrongPhase' => tr('Ce n’est pas ton tour.', 'Not your turn.'),
    'slowDown' => tr('Doucement !', 'Slow down!'),
    'full' => tr('Salon complet.', 'Room is full.'),
    'inGame' => tr('Partie déjà lancée.', 'Game already started.'),
    'version' => tr('Versions différentes : mets le jeu à jour.', 'Different versions: update the game.'),
    'banned' || 'kicked' => tr('Tu as été exclu de ce salon.', 'You were removed from this room.'),
    'closed' => tr('Le salon est fermé.', 'The room was closed.'),
    'roomNotFound' => tr('Salon introuvable.', 'Room not found.'),
    'needPlayers' => tr('Il manque des joueurs.', 'More players needed.'),
    'hostOnly' => tr('Réservé à l’hôte.', 'Host only.'),
    'botsDisabled' => tr('Les bots sont désactivés.', 'Bots are disabled.'),
    'network' => tr('Pas de connexion.', 'No connection.'),
    'denied' => tr('Refusé par le serveur.', 'Refused by the server.'),
    'nameTaken' => tr('Pseudo déjà pris.', 'Name already taken.'),
    'nameFormat' => tr('3 à 16 lettres, chiffres ou _.', '3–16 letters, digits or _.'),
    'nameRefused' => tr('Pseudo refusé.', 'Name refused.'),
    'EMAIL_EXISTS' => tr('Cette adresse a déjà un compte. Essaie avec Google.', 'This address already has an account. Try Google.'),
    'INVALID_EMAIL' || 'MISSING_EMAIL' => tr('Adresse e-mail invalide.', 'Invalid email address.'),
    'INVALID_LOGIN_CREDENTIALS' || 'EMAIL_NOT_FOUND' || 'INVALID_PASSWORD' => tr('E-mail ou mot de passe incorrect.', 'Wrong email or password.'),
    'WEAK_PASSWORD' || 'MISSING_PASSWORD' => tr('Mot de passe trop court (8 caractères).', 'Password too short (8 characters).'),
    'TOO_MANY_ATTEMPTS_TRY_LATER' => tr('Trop d’essais, réessaie plus tard.', 'Too many attempts, try later.'),
    'CREDENTIAL_TOO_OLD_LOGIN_AGAIN' => tr('Reconnecte-toi puis réessaie.', 'Sign in again, then retry.'),
    'ADMIN_ONLY_OPERATION' || 'OPERATION_NOT_ALLOWED' || 'PASSWORD_LOGIN_DISABLED' => tr('Indisponible. Connecte-toi avec Google.', 'Unavailable. Sign in with Google.'),
    'INVALID_IDP_RESPONSE' => tr('La connexion Google a échoué.', 'Google sign-in failed.'),
    'popup' => tr('Autorise les fenêtres pop-up pour ce site.', 'Allow pop-ups for this site.'),
    'GOOGLE_TAKEN' => tr('Ce compte Google est déjà utilisé.', 'This Google account is already in use.'),
    'coins' => tr('Pas assez de pièces.', 'Not enough coins.'),
    'level' => tr('Niveau insuffisant.', 'Level too low.'),
    _ => tr('Action impossible ($code).', 'Not possible ($code).'),
  };
}

String configText(String k) => switch (k) {
  'deckTooSmall' => tr('Pas assez de cartes pour autant de joueurs.', 'Not enough cards for that many players.'),
  'teamSeats' => tr('Les équipes demandent 4, 6 ou 8 joueurs.', 'Teams need 4, 6 or 8 players.'),
  'duelSeats' => tr('Le duel se joue à deux.', 'Duels are for two.'),
  'survivalSeats' => tr('La survie demande 3 joueurs ou plus.', 'Survival needs 3 players or more.'),
  'matching' => tr('Active au moins une règle de pose.', 'Enable at least one matching rule.'),
  'values' => tr('Garde au moins 4 valeurs.', 'Keep at least 4 values.'),
  'suits' => tr('Garde au moins une couleur.', 'Keep at least one color.'),
  'seats' => tr('Ce jeu ne se joue pas à autant.', 'Wrong number of players for this game.'),
  'tooManyPlayers' => tr('Trop de joueurs dans le salon.', 'Too many players in the room.'),
  _ => tr('Réglage invalide : $k.', 'Invalid setting: $k.'),
};

/// « Week-end du Chaos · ×2 · jusqu’au 20/12 », ou `null` sans événement.
String? boostText() {
  final e = app.cloud.event;
  if (e == null) return null;
  final b = e.boost, d = e.until;
  return '${e.name} · ${tr('gains', 'rewards')} ×${b == b.roundToDouble() ? b.round() : b} · ${tr('jusqu’au', 'until')} ${d.day}/${d.month}';
}

/// Médaille d'un rang : au Président, le vrai titre ; ailleurs, celui du Chaos.
int titleOf(RulesConfig c, int rank, int n) {
  if (c.game != Game.president) return titleIndex(rank, n);
  if (rank == 1) return 0;
  if (rank == n) return 7;
  if (n >= 4 && rank == 2) return 1;
  if (n >= 4 && rank == n - 1) return 6;
  return 4;
}

/// Nom d'un rang : titres du Chaos, du Président, ou simple place.
String placeName(RulesConfig c, int rank, int n) {
  if (c.game == Game.chaos) return titleNames(app.settings.lang)[titleIndex(rank, n)];
  if (c.game == Game.president) {
    return switch (titleOf(c, rank, n)) {
      0 => tr('Président', 'President'),
      1 => tr('Vice-président', 'Vice-president'),
      6 => tr('Vice-clochard', 'Vice-beggar'),
      7 => tr('Clochard', 'Beggar'),
      _ => tr('Neutre', 'Neutral'),
    };
  }
  return rank == 1
      ? tr('1er', '1st')
      : tr(
          '${rank}e',
          '$rank${rank == 2
              ? 'nd'
              : rank == 3
              ? 'rd'
              : 'th'}',
        );
}
