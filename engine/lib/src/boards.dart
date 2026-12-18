/// Jeux de plateau et de dés : Dames, Reversi, Morpion, Bataille navale, Yams.
/// Fonctions pures, partagées par l'arbitre, les bots et l'écran.
library;

import 'dart:math';

const List<(int, int)> _diag = [(-1, -1), (-1, 1), (1, -1), (1, 1)];
const List<(int, int)> _lines = [(0, 1), (1, 0), (1, 1), (1, -1)];

// ---------------------------------------------------------------- Dames (internationales, 10 × 10)

const int damesN = 10;

/// Contenu d'une case : 0 vide, 1 et 2 pions des sièges 0 et 1, 3 et 4 leurs dames.
int damesOwner(int x) => x <= 0 ? -1 : (x - 1) % 2;
bool damesKing(int x) => x >= 3;

/// Coup : cases traversées (départ compris) et pièces prises.
typedef DamesMove = ({List<int> path, List<int> taken});

/// Plateau de départ : le siège 0 en bas, le siège 1 en haut, quatre rangées chacun.
List<List<int>> damesStart() => [
  for (var r = 0; r < damesN; r++)
    [
      for (var c = 0; c < damesN; c++)
        (r + c).isEven
            ? 0
            : r < 4
            ? 2
            : r > 5
            ? 1
            : 0,
    ],
];

bool _inD(int y, int x) => y >= 0 && y < damesN && x >= 0 && x < damesN;

/// Coups permis au siège [who] : la prise est obligatoire, et la plus longue l'emporte.
List<DamesMove> damesMoves(List<List<int>> b, int who) {
  final caps = <DamesMove>[], quiet = <DamesMove>[];
  for (var r = 0; r < damesN; r++) {
    for (var c = 0; c < damesN; c++) {
      final x = b[r][c];
      if (damesOwner(x) != who) continue;
      _damesTakes(b, r, c, who, damesKing(x), [r * damesN + c], const [], caps);
      if (caps.isEmpty) quiet.addAll(_damesSteps(b, r, c, who, damesKing(x)));
    }
  }
  if (caps.isEmpty) return quiet;
  final best = caps.fold(0, (a, m) => max(a, m.taken.length));
  return [
    for (final m in caps)
      if (m.taken.length == best) m,
  ];
}

List<DamesMove> _damesSteps(List<List<int>> b, int r, int c, int who, bool king) {
  final out = <DamesMove>[], ahead = who == 0 ? -1 : 1;
  for (final (dr, dc) in _diag) {
    if (!king && dr != ahead) continue;
    var y = r + dr, x = c + dc;
    while (_inD(y, x) && b[y][x] == 0) {
      out.add((path: [r * damesN + c, y * damesN + x], taken: const []));
      if (!king) break;
      y += dr;
      x += dc;
    }
  }
  return out;
}

/// Rafle : les pièces prises restent sur le plateau jusqu'à la fin du coup (on ne saute pas deux fois la même).
void _damesTakes(List<List<int>> b, int r, int c, int who, bool king, List<int> path, List<int> taken, List<DamesMove> out) {
  final origin = path.first;
  bool free(int y, int x) => b[y][x] == 0 || y * damesN + x == origin;
  var more = false;
  for (final (dr, dc) in _diag) {
    var y = r + dr, x = c + dc;
    if (king) {
      while (_inD(y, x) && free(y, x)) {
        y += dr;
        x += dc;
      }
    }
    if (!_inD(y, x) || taken.contains(y * damesN + x) || damesOwner(b[y][x]) != 1 - who || y * damesN + x == origin) continue;
    final hit = y * damesN + x;
    var ly = y + dr, lx = x + dc;
    while (_inD(ly, lx) && free(ly, lx)) {
      more = true;
      _damesTakes(b, ly, lx, who, king, [...path, ly * damesN + lx], [...taken, hit], out);
      if (!king) break;
      ly += dr;
      lx += dc;
    }
  }
  if (!more && taken.isNotEmpty) out.add((path: path, taken: taken));
}

/// Joue le coup ; un pion qui finit sur la dernière rangée devient dame.
void damesApply(List<List<int>> b, DamesMove m) {
  final from = m.path.first, to = m.path.last;
  var x = b[from ~/ damesN][from % damesN];
  b[from ~/ damesN][from % damesN] = 0;
  for (final t in m.taken) {
    b[t ~/ damesN][t % damesN] = 0;
  }
  final who = damesOwner(x), row = to ~/ damesN;
  if (!damesKing(x) && row == (who == 0 ? 0 : damesN - 1)) x += 2;
  b[row][to % damesN] = x;
}

/// Matériel d'un siège : pion 1, dame 3.
int damesMaterial(List<List<int>> b, int who) {
  var n = 0;
  for (final row in b) {
    for (final x in row) {
      if (damesOwner(x) == who) n += damesKing(x) ? 3 : 1;
    }
  }
  return n;
}

// ---------------------------------------------------------------- Reversi (8 × 8)

const int reversiN = 8;

/// Plateau de départ : deux pions chacun en diagonale au centre (1 = siège 0, 2 = siège 1).
List<List<int>> reversiStart() {
  final b = [for (var r = 0; r < reversiN; r++) List.filled(reversiN, 0)];
  b[3][3] = b[4][4] = 2;
  b[3][4] = b[4][3] = 1;
  return b;
}

/// Pions retournés si [who] (1 ou 2) joue en ([r], [c]). Vide = coup interdit.
List<int> reversiFlips(List<List<int>> b, int r, int c, int who) {
  if (r < 0 || r >= reversiN || c < 0 || c >= reversiN || b[r][c] != 0) return const [];
  final out = <int>[];
  for (var dr = -1; dr <= 1; dr++) {
    for (var dc = -1; dc <= 1; dc++) {
      if (dr == 0 && dc == 0) continue;
      final line = <int>[];
      var y = r + dr, x = c + dc;
      while (y >= 0 && y < reversiN && x >= 0 && x < reversiN && b[y][x] == 3 - who) {
        line.add(y * reversiN + x);
        y += dr;
        x += dc;
      }
      if (line.isNotEmpty && y >= 0 && y < reversiN && x >= 0 && x < reversiN && b[y][x] == who) out.addAll(line);
    }
  }
  return out;
}

/// Cases jouables par [who] (1 ou 2).
List<int> reversiMoves(List<List<int>> b, int who) => [
  for (var k = 0; k < reversiN * reversiN; k++)
    if (reversiFlips(b, k ~/ reversiN, k % reversiN, who).isNotEmpty) k,
];

int reversiCount(List<List<int>> b, int who) => b.fold(0, (a, row) => a + row.where((x) => x == who).length);

// ---------------------------------------------------------------- Morpion (15 × 15, cinq alignés)

const int morpionN = 15;

/// Cases alignées (cinq ou plus) passant par ([r], [c]), sinon une liste vide.
List<int> morpionLine(List<List<int>> b, int r, int c) {
  final who = b[r][c];
  if (who == 0) return const [];
  for (final (dr, dc) in _lines) {
    final l = [r * morpionN + c];
    for (final s in const [1, -1]) {
      var y = r + dr * s, x = c + dc * s;
      while (y >= 0 && y < morpionN && x >= 0 && x < morpionN && b[y][x] == who) {
        l.add(y * morpionN + x);
        y += dr * s;
        x += dc * s;
      }
    }
    if (l.length >= 5) return l..sort();
  }
  return const [];
}

// ---------------------------------------------------------------- Bataille navale (10 × 10)

const int navaleN = 10;

/// Longueur de chaque navire (numéros 1 à 5).
const List<int> navaleShips = [5, 4, 3, 3, 2];

/// Flotte placée au hasard, sans que deux navires se touchent, même en diagonale.
/// Case : 0 eau, 1 à 5 navire ; +10 une fois visée.
List<int> navalePlace(Random rng) {
  while (true) {
    final b = List.filled(navaleN * navaleN, 0);
    var ok = true;
    for (var i = 0; i < navaleShips.length && ok; i++) {
      ok = false;
      for (var t = 0; t < 200 && !ok; t++) {
        final len = navaleShips[i], down = rng.nextBool();
        final r = rng.nextInt(down ? navaleN - len + 1 : navaleN), c = rng.nextInt(down ? navaleN : navaleN - len + 1);
        final cells = [for (var k = 0; k < len; k++) (r + (down ? k : 0)) * navaleN + c + (down ? 0 : k)];
        if (cells.every((x) => _navaleClear(b, x))) {
          for (final x in cells) {
            b[x] = i + 1;
          }
          ok = true;
        }
      }
    }
    if (ok) return b;
  }
}

bool _navaleClear(List<int> b, int k) {
  final r = k ~/ navaleN, c = k % navaleN;
  for (var y = r - 1; y <= r + 1; y++) {
    for (var x = c - 1; x <= c + 1; x++) {
      if (y >= 0 && y < navaleN && x >= 0 && x < navaleN && b[y * navaleN + x] != 0) return false;
    }
  }
  return true;
}

/// Le navire [id] est coulé : plus aucune de ses cases intacte.
bool navaleSunk(List<int> b, int id) => !b.contains(id);

/// Il reste au moins une case de navire intacte.
bool navaleAfloat(List<int> b) => b.any((x) => x > 0 && x < 10);

/// Grille adverse telle qu'on la voit : 0 inconnu, 10 à l'eau, 20 touché, 11 à 15 navire coulé.
List<int> navaleMask(List<int> b) => [
  for (final x in b)
    x < 10
        ? 0
        : x == 10
        ? 10
        : navaleSunk(b, x - 10)
        ? x
        : 20,
];

// ---------------------------------------------------------------- Yams (cinq dés, treize cases)

/// 0 à 5 : les as aux six ; puis brelan, carré, full, petite suite, grande suite, Yams, chance.
const int yamsCats = 13, yamsBonusAt = 63, yamsBonus = 35;

int yamsScore(List<int> d, int cat) {
  if (d.length != 5 || d.any((x) => x < 1 || x > 6)) return 0;
  final n = List.filled(7, 0);
  for (final x in d) {
    n[x]++;
  }
  final sum = d.fold(0, (a, b) => a + b), most = n.reduce(max);
  int same(int k) {
    for (var v = 6; v >= 1; v--) {
      if (n[v] >= k) return v * k;
    }
    return 0;
  }

  bool run(List<int> l) => l.every((v) => n[v] > 0);
  return switch (cat) {
    < 6 => n[cat + 1] * (cat + 1),
    6 => same(3),
    7 => same(4),
    8 => n.contains(3) && n.contains(2) ? 25 : 0,
    9 => run(const [1, 2, 3, 4]) || run(const [2, 3, 4, 5]) || run(const [3, 4, 5, 6]) ? 30 : 0,
    10 => run(const [1, 2, 3, 4, 5]) || run(const [2, 3, 4, 5, 6]) ? 40 : 0,
    11 => most == 5 ? 50 : 0,
    _ => sum,
  };
}

/// Somme du haut de la feuille (les as aux six).
int yamsUpper(List<int> sheet) => [for (var i = 0; i < 6; i++) max(0, sheet[i])].fold(0, (a, b) => a + b);

/// Total de la feuille, prime comprise (−1 = case vide).
int yamsTotal(List<int> sheet) {
  final up = yamsUpper(sheet);
  return up + (up >= yamsBonusAt ? yamsBonus : 0) + [for (var i = 6; i < sheet.length; i++) max(0, sheet[i])].fold(0, (a, b) => a + b);
}

/// Points qu'on s'attend à marquer dans chaque case : sert à ne pas gâcher une bonne case.
const List<int> yamsPar = [2, 5, 8, 11, 14, 17, 15, 10, 16, 20, 14, 10, 22];

/// Case la plus avantageuse pour ces dés.
int yamsBest(List<int> sheet, List<int> d) {
  var best = -1, bestV = -1 << 20;
  for (var k = 0; k < yamsCats; k++) {
    if (sheet[k] >= 0) continue;
    final s = yamsScore(d, k), v = s * 4 - yamsPar[k] * 3 + (k < 6 && s >= (k + 1) * 3 ? 12 : 0);
    if (v > bestV) {
      best = k;
      bestV = v;
    }
  }
  return best;
}
