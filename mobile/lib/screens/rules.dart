/// Règles illustrées, adaptées au mode affiché.
library;

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../ui/art.dart';
import '../ui/cards.dart';
import '../ui/labels.dart';
import '../ui/widgets.dart';

class RulesScreen extends StatefulWidget {
  const RulesScreen({super.key, this.config});
  final RulesConfig? config;
  @override
  State<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends State<RulesScreen> {
  Widget _tabs() {
    Widget chip(GameMode m, String t, bool on, Color k) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Panel(
        cut: 10,
        pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        color: on ? shade(k, -.25) : C.panel,
        onTap: () => setState(() => _mode = m),
        child: Text(t, style: body(15)),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 46,
          child: ListView(scrollDirection: Axis.horizontal, children: [for (final g in boxGames) chip(_mode.game == g ? _mode : modesOf(g).first, gameName(g), _mode.game == g, gameColor(g))]),
        ),
      ],
    );
  }

  /// Règles des vrais jeux, avec les règles maison choisies.
  Widget _real(RulesConfig c, Widget Function(String, List<GameCard>, [List<GameCard>]) line) {
    final h = c.house, k = gameColor(c.game);
    GameCard q(Suit s, int v) => GameCard.number(0, s, v);
    GameCard plus(int v, [Suit? s]) => GameCard.special(0, Special.plus, suit: s, value: v);
    GameCard f(Pip p, int v) => GameCard.french(0, p, v);
    Widget points(List<String> l) => Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final t in l)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 10),
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: k, shape: BoxShape.circle),
                    ),
                  ),
                  Expanded(child: Text(t, style: body(15))),
                ],
              ),
            ),
        ],
      ),
    );
    final facts = switch (c.game) {
      Game.chevaux => [('${c.seats}', tr('joueurs', 'players')), ('${c.handSize}', tr('chevaux', 'horses')), ('${c.turnSeconds} s', tr('par tour', 'per turn'))],
      Game.puissance4 ||
      Game.dames ||
      Game.reversi ||
      Game.morpion ||
      Game.navale => [('2', tr('joueurs', 'players')), ('${c.rounds}', c.rounds == 1 ? tr('manche', 'round') : tr('manches', 'rounds')), ('${c.turnSeconds} s', tr('par tour', 'per turn'))],
      Game.yams => [('${c.seats}', tr('joueurs', 'players')), ('13', tr('cases', 'boxes')), ('${c.turnSeconds} s', tr('par tour', 'per turn'))],
      Game.bataille ||
      Game.president ||
      Game.menteur ||
      Game.belote ||
      Game.dame ||
      Game.rami => [('${c.seats}', tr('joueurs', 'players')), ('${c.deckSize}', tr('cartes', 'cards')), ('${c.turnSeconds} s', tr('par tour', 'per turn'))],
      _ => [('${c.handSize}', tr('cartes', 'cards')), ('${c.deckSize}', tr('au paquet', 'in deck')), ('${c.turnSeconds} s', tr('par tour', 'per turn'))],
    };
    final List<Widget> body2 = switch (c.game) {
      Game.quinze => [
        Section(tr('POSER', 'PLAYING')),
        line(tr('Même couleur', 'Same color'), [q(Suit.red, 7)], [q(Suit.red, 2)]),
        line(tr('Même chiffre', 'Same number'), [q(Suit.red, 7)], [q(Suit.blue, 7)]),
        line(tr('Tous tes mêmes chiffres d’un coup, toutes couleurs', 'All your same numbers at once, any color'), [q(Suit.green, 7)], [q(Suit.red, 7), q(Suit.blue, 7), q(Suit.yellow, 7)]),
        line(tr('+2 : le suivant pioche 2, puis peut jouer', '+2: next player draws 2, then may play'), [plus(2, Suit.green)]),
        line(tr('+4, +6, +8, +15 : se posent sur tout, tu choisis la couleur', '+4, +6, +8, +15: play on anything, you pick the color'), [plus(4), plus(6), plus(8), plus(15)]),
        line(tr('Passe ton tour, sens inverse, joker', 'Skip, reverse, wild'), [
          GameCard.special(0, Special.skip, suit: Suit.blue),
          GameCard.special(0, Special.turn, suit: Suit.yellow),
          GameCard.special(0, Special.wild),
        ]),
        Section(tr('RÈGLES MAISON', 'HOUSE RULES')),
        points([
          if (h.contains(HouseRule.stack))
            tr('Un + se renvoie seulement avec le même + : +2 sur +2, +4 sur +4. Jamais de +2 sur +4 ni de +4 sur +2.', 'A + only answers the same +: +2 on +2, +4 on +4. Never +2 on +4 or +4 on +2.'),
          if (!h.contains(HouseRule.stack)) tr('Un + ne se renvoie pas : on pioche.', 'A + cannot be passed on: you draw.'),
          tr('Après avoir pioché un +2, tu peux jouer. Après un +4, +6, +8 ou +15, ton tour est perdu.', 'After drawing a +2 you may play. After a +4, +6, +8 or +15 you lose your turn.'),
          if (h.contains(HouseRule.blackLoses))
            tr(
              'Finir sur une carte noire (+4, +6, +8, +15, joker) : perdu d’office. La partie continue pour les autres.',
              'Ending on a black card (+4, +6, +8, +15, wild): automatic loss. The game goes on for the others.',
            ),
          h.contains(HouseRule.keepDrawing)
              ? tr('Rien à jouer : pioche jusqu’à pouvoir jouer.', 'Nothing to play: draw until you can.')
              : tr('Rien à jouer : pioche 1 carte, joue-la ou passe.', 'Nothing to play: draw 1 card, play it or pass.'),
          if (c.lastCardRule)
            tr(
              'Avant de poser ton avant-dernière carte, annonce UNE ! Sinon +${c.lastCardPenalty} si on te dénonce.',
              'Before playing your second-to-last card, call UNE! Or +${c.lastCardPenalty} if reported.',
            ),
        ]),
      ],
      Game.huit => [
        Section(tr('POSER', 'PLAYING')),
        line(tr('Même couleur', 'Same suit'), [f(Pip.heart, 9)], [f(Pip.heart, 4)]),
        line(tr('Même valeur', 'Same rank'), [f(Pip.heart, 9)], [f(Pip.spade, 9)]),
        line(tr('Le 8 se pose sur tout : tu choisis la couleur', 'The 8 goes on anything: you pick the suit'), [f(Pip.club, 8)]),
        line(tr('2 : le suivant pioche 2', '2: next player draws 2'), [f(Pip.diamond, 2)]),
        line(tr('7 : le suivant passe son tour', '7: next player is skipped'), [f(Pip.spade, 7)]),
        line(tr('10 : tu rejoues', '10: play again'), [f(Pip.heart, 10)]),
        line(tr('As : sens inverse', 'Ace: reverse'), [f(Pip.club, 14)]),
        points([
          if (h.contains(HouseRule.stack)) tr('Un 2 se renvoie avec un autre 2.', 'A 2 can be answered with another 2.'),
          h.contains(HouseRule.keepDrawing)
              ? tr('Rien à jouer : pioche jusqu’à pouvoir jouer.', 'Nothing to play: draw until you can.')
              : tr('Rien à jouer : pioche 1 carte, joue-la ou passe.', 'Nothing to play: draw 1 card, play it or pass.'),
          if (c.lastCardRule) tr('Avant ta dernière carte, annonce CARTE !', 'Before your last card, call CARTE!'),
        ]),
      ],
      Game.president => [
        Section(tr('POSER', 'PLAYING')),
        line(tr('Une carte plus forte', 'A higher card'), [f(Pip.heart, 6)], [f(Pip.spade, 9)]),
        line(tr('Paire sur paire, brelan sur brelan', 'Pair on pair, triple on triple'), [f(Pip.heart, 5), f(Pip.club, 5)], [f(Pip.spade, 12), f(Pip.diamond, 12)]),
        line(tr('Du 3 au 2 : le 2 est la plus forte', 'From 3 to 2: the 2 is the highest'), [f(Pip.club, 3)], [f(Pip.heart, 2)]),
        points([
          tr('Tout le monde passe : le dernier à avoir posé ouvre une nouvelle pile.', 'Everyone passes: the last to play opens a new pile.'),
          if (h.contains(HouseRule.twoCloses)) tr('Un 2 ferme la pile.', 'A 2 closes the pile.'),
          if (h.contains(HouseRule.equalSkips)) tr('Même valeur que la pile : le suivant saute son tour.', 'Same rank as the pile: the next player is skipped.'),
          if (h.contains(HouseRule.revolution)) tr('Un carré déclenche la révolution : l’ordre s’inverse.', 'Four of a kind starts a revolution: the order flips.'),
          if (h.contains(HouseRule.twoLoses)) tr('Finir sur un 2 : perdu d’office.', 'Ending on a 2: automatic loss.'),
          tr(
            'Manche suivante : le Clochard donne ses 2 meilleures cartes au Président, qui lui rend 2 cartes. Le Vice-clochard et le Vice-président échangent 1 carte.',
            'Next round: the Beggar gives their 2 best cards to the President, who gives back 2. The Vice-beggar and Vice-president swap 1 card.',
          ),
        ]),
      ],
      Game.menteur => [
        Section(tr('POSER', 'PLAYING')),
        line(tr('Pose de 1 à 4 cartes face cachée en annonçant leur valeur', 'Lay 1 to 4 cards face down, announcing their rank'), [f(Pip.heart, 11), f(Pip.spade, 4)]),
        points([
          tr('Tant que la pile n’est pas ramassée, tout le monde annonce la même valeur.', 'Until the pile is picked up, everyone announces the same rank.'),
          tr('Tu peux mentir. N’importe qui peut crier MENTEUR !', 'You can lie. Anyone can call LIAR!'),
          tr('Mensonge : le menteur ramasse la pile. Vérité : celui qui a douté la ramasse.', 'A lie: the liar picks up the pile. The truth: the doubter picks it up.'),
          tr('Quatre cartes de même valeur en main : elles sortent du jeu.', 'Four of a kind in hand: they leave the game.'),
          tr('Le premier sans carte gagne.', 'First with no cards wins.'),
        ]),
      ],
      Game.bataille => [
        Section(tr('JOUER', 'PLAYING')),
        line(tr('La plus forte carte remporte le pli', 'The highest card takes the trick'), [f(Pip.heart, 9)], [f(Pip.spade, 13)]),
        points([
          tr('Chacun retourne la carte du dessus de son paquet.', 'Everyone flips the top card of their pile.'),
          h.contains(HouseRule.deepWar)
              ? tr('Égalité : BATAILLE ! Deux cartes cachées, puis une visible.', 'Tie: WAR! Two hidden cards, then one face up.')
              : tr('Égalité : BATAILLE ! Une carte cachée, puis une visible.', 'Tie: WAR! One hidden card, then one face up.'),
          tr('Plus de cartes : éliminé. Le dernier avec des cartes gagne.', 'Out of cards: eliminated. The last one with cards wins.'),
        ]),
      ],
      Game.chevaux => [
        Section(tr('JOUER', 'PLAYING')),
        points([
          tr('Un 6 fait sortir un cheval de l’écurie, et fait rejouer.', 'A 6 brings a horse out of the stable, and you roll again.'),
          tr('Un cheval avance du nombre du dé, sur le tour du plateau.', 'A horse moves by the die, around the board.'),
          tr('Tomber sur un cheval adverse le renvoie à son écurie.', 'Landing on an opponent sends it back to its stable.'),
          tr('Après un tour complet, le cheval monte l’escalier de 1 à 6 vers le centre.', 'After a full lap, the horse climbs the stairs from 1 to 6 to the center.'),
          if (h.contains(HouseRule.exactHome)) tr('Il faut le chiffre exact pour entrer au centre.', 'You need the exact number to reach the center.'),
          tr('Le premier avec tous ses chevaux au centre gagne.', 'First with all horses in the center wins.'),
        ]),
      ],
      Game.belote => [
        Section(tr('ENCHÈRES', 'BIDDING')),
        line(tr('La carte retournée propose l’atout : prends ou passe', 'The upturned card offers trumps: take or pass'), [f(Pip.heart, 10)]),
        points([
          tr('Deux contre deux, partenaire en face. 32 cartes, 5 chacun.', 'Two against two, partner opposite. 32 cards, 5 each.'),
          tr('Personne ne prend : second tour, chacun peut choisir une autre couleur.', 'Nobody takes: second round, anyone may pick another suit.'),
          tr('Le preneur ramasse la carte, tout le monde complète à 8.', 'The taker picks up the card, everyone fills up to 8.'),
        ]),
        Section(tr('JOUER', 'PLAYING')),
        line(tr('À l’atout, le valet et le 9 sont les plus forts', 'In trumps, the jack and the 9 are the highest'), [f(Pip.spade, 11), f(Pip.spade, 9)]),
        line(tr('Roi et dame d’atout : belote, rebelote, 20 points', 'King and queen of trumps: belote, rebelote, 20 points'), [f(Pip.heart, 13), f(Pip.heart, 12)]),
        points([
          tr('Fournis la couleur demandée. Sinon coupe à l’atout, sauf si ton partenaire tient le pli.', 'Follow suit. Otherwise trump, unless your partner holds the trick.'),
          tr('À l’atout, monte toujours si tu peux.', 'In trumps, always go higher if you can.'),
          tr(
            '162 points par donne, 10 de der. Le preneur doit en faire plus que les autres, sinon dedans.',
            '162 points per hand, 10 for the last trick. The taker must score more than the others, or is set.',
          ),
          tr('Tous les plis : capot, 252 points. Première équipe à 501.', 'All the tricks: capot, 252 points. First team to 501.'),
        ]),
      ],
      Game.dame => [
        Section(tr('ÉCHANGE', 'PASSING')),
        points([
          tr('Avant chaque donne, passe 3 cartes : à gauche, à droite, en face, puis on garde.', 'Before each hand, pass 3 cards: left, right, across, then keep.'),
          tr('Le 2 de trèfle ouvre le premier pli.', 'The 2 of clubs leads the first trick.'),
        ]),
        Section(tr('JOUER', 'PLAYING')),
        line(tr('Chaque cœur : 1 point. La dame de pique : 13', 'Each heart: 1 point. The queen of spades: 13'), [f(Pip.heart, 7)], [f(Pip.spade, 12)]),
        points([
          tr('Fournis la couleur demandée. La plus forte de la couleur emporte le pli.', 'Follow suit. The highest card of the suit takes the trick.'),
          tr('Pas de cœur ni de dame au premier pli. On n’ouvre à cœur qu’une fois les cœurs sortis.', 'No hearts or queen on the first trick. Hearts can be led once broken.'),
          tr('Tout ramasser : grand chelem, 26 points pour chacun des autres.', 'Take them all: shoot the moon, 26 points to everyone else.'),
          tr('À 100 points, la partie s’arrête. Le moins de points gagne.', 'At 100 points, the game ends. Fewest points wins.'),
        ]),
      ],
      Game.rami => [
        Section(tr('JOUER', 'PLAYING')),
        line(tr('Suite : 3 cartes ou plus de la même couleur', 'Run: 3 or more cards of the same suit'), [f(Pip.club, 7), f(Pip.club, 8), f(Pip.club, 9)]),
        line(tr('Brelan ou carré : même valeur, couleurs différentes', 'Set: same rank, different suits'), [f(Pip.heart, 12), f(Pip.spade, 12), f(Pip.diamond, 12)]),
        points([
          tr('Pioche ou prends la défausse, pose si tu peux, puis jette une carte.', 'Draw or take the discard, meld if you can, then discard one card.'),
          tr('Première pose : 51 points au moins. Ensuite, complète aussi les combinaisons de la table.', 'First meld: 51 points at least. Then, also lay off on the table’s melds.'),
          tr('Le joker remplace n’importe quelle carte.', 'The joker stands for any card.'),
          tr('Le premier à vider sa main gagne. Les autres comptent leurs cartes.', 'First to empty their hand wins. The others count their cards.'),
        ]),
      ],
      Game.puissance4 => [
        Section(tr('JOUER', 'PLAYING')),
        points([
          tr('Choisis une colonne : le jeton tombe tout en bas.', 'Pick a column: the disc drops to the bottom.'),
          tr('Quatre jetons alignés, en ligne, en colonne ou en diagonale : manche gagnée.', 'Four discs in a row, column or diagonal: round won.'),
          tr('Le perdant commence la manche suivante.', 'The loser starts the next round.'),
        ]),
      ],
      Game.dames => [
        Section(tr('JOUER', 'PLAYING')),
        points([
          tr('Damier de 10 × 10, 20 pions chacun, sur les cases foncées.', '10 × 10 board, 20 pieces each, on dark squares.'),
          tr('Un pion avance d’une case en diagonale.', 'A man moves one square diagonally forward.'),
          tr(
            'Il prend en sautant par-dessus une pièce adverse, en avant comme en arrière, et enchaîne les sauts.',
            'It captures by jumping over an enemy piece, forward or backward, and chains jumps.',
          ),
        ]),
        Section(tr('PRISES', 'CAPTURES')),
        points([
          tr('La prise est obligatoire, et il faut choisir la rafle qui prend le plus de pièces.', 'Capturing is mandatory, and you must take the most pieces possible.'),
          tr('Un pion qui finit sur la dernière rangée devient dame.', 'A man ending on the last row becomes a king.'),
          tr('La dame vole sur toute la diagonale, pour avancer comme pour prendre.', 'A king flies along the whole diagonal, to move and to capture.'),
          tr(
            'Perd celui qui n’a plus de pièce ou plus de coup. Après 50 coups sans prise ni pion avancé, le matériel décide.',
            'You lose with no piece or no move left. After 50 moves without capture or man move, material decides.',
          ),
        ]),
      ],
      Game.reversi => [
        Section(tr('JOUER', 'PLAYING')),
        points([
          tr(
            'Pose un pion qui encadre une ou plusieurs lignes de pions adverses : ils se retournent à ta couleur.',
            'Place a disc that outflanks one or more lines of enemy discs: they flip to your color.',
          ),
          tr('En ligne, en colonne ou en diagonale, plusieurs directions à la fois.', 'In rows, columns or diagonals, several directions at once.'),
          tr('Sans coup possible, tu passes.', 'With no legal move, you pass.'),
          tr('Quand plus personne ne peut jouer, le plus de pions gagne.', 'When nobody can play, the most discs wins.'),
        ]),
      ],
      Game.morpion => [
        Section(tr('JOUER', 'PLAYING')),
        points([
          tr('Grille de 15 × 15. Chacun pose sa marque à son tour : croix ou rond.', '15 × 15 board. Each player places their mark in turn: cross or nought.'),
          tr('Cinq d’affilée, en ligne, en colonne ou en diagonale : manche gagnée.', 'Five in a row, column or diagonal: round won.'),
          tr('Grille pleine sans cinq : le second joueur l’emporte.', 'Full board with no five: the second player wins.'),
          tr('Le perdant commence la manche suivante.', 'The loser starts the next round.'),
        ]),
      ],
      Game.navale => [
        Section(tr('FLOTTE', 'FLEET')),
        points([
          tr(
            'Chacun a cinq navires sur une grille de 10 × 10 : 5, 4, 3, 3 et 2 cases. Ils ne se touchent pas.',
            'Each player has five ships on a 10 × 10 grid: 5, 4, 3, 3 and 2 squares. They never touch.',
          ),
        ]),
        Section(tr('TIRER', 'FIRING')),
        points([
          tr('Vise une case de la grille adverse.', 'Aim at a square on the enemy grid.'),
          tr('Touché : tu rejoues. À l’eau : la main passe.', 'Hit: play again. Miss: the turn passes.'),
          tr('Le premier qui coule toute la flotte adverse gagne.', 'First to sink the whole enemy fleet wins.'),
        ]),
      ],
      Game.yams => [
        Section(tr('LANCER', 'ROLLING')),
        points([
          tr('Trois lancers par tour. Entre deux lancers, garde les dés que tu veux.', 'Three rolls per turn. Between rolls, keep the dice you want.'),
          tr('Puis inscris ton score dans une case libre, même à zéro.', 'Then score in a free box, even for zero.'),
        ]),
        Section(tr('CASES', 'BOXES')),
        points([
          tr('As à Six : la somme des dés de ce chiffre. 63 ou plus au total : prime de 35.', 'Ones to Sixes: the sum of those dice. 63 or more in total: 35 bonus.'),
          tr('Brelan et carré : la somme des cinq dés.', 'Three and four of a kind: the sum of all five dice.'),
          tr('Full 25, petite suite 30, grande suite 40, Yams 50, chance : la somme.', 'Full house 25, small straight 30, large straight 40, Yams 50, chance: the sum.'),
          tr('Les treize cases remplies, le plus gros total gagne.', 'With all thirteen boxes filled, the highest total wins.'),
        ]),
      ],
      Game.chaos => const [],
    };
    return Screen(
      title: tr('Règles', 'Rules'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _tabs(),
          const SizedBox(height: 14),
          Text(gameText(c.game), style: display(20, color: shade(k, .3))),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (a, b) in facts)
                Expanded(
                  child: Column(
                    children: [
                      Text(a, style: display(22)),
                      Text(b, style: body(12.5, color: C.grey)),
                    ],
                  ),
                ),
            ],
          ),
          ...body2,
        ],
      ),
    );
  }

  late GameMode _mode = widget.config?.mode.game == Game.chaos ? GameMode.quinze : widget.config?.mode ?? GameMode.quinze;

  @override
  Widget build(BuildContext context) {
    final c = widget.config?.mode == _mode ? widget.config! : RulesConfig.preset(_mode);
    Widget line(String t, List<GameCard> a, [List<GameCard> b = const []]) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        cut: 12,
        pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          children: [
            for (final x in a)
              Padding(
                padding: const EdgeInsets.only(right: 3),
                child: CardView(card: x, width: 34),
              ),
            if (b.isNotEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 3),
                child: Icon(Icons.arrow_right_alt_rounded, color: C.gold, size: 24),
              ),
            for (final x in b)
              Padding(
                padding: const EdgeInsets.only(right: 3),
                child: CardView(card: x, width: 34),
              ),
            const SizedBox(width: 8),
            Expanded(child: Text(t, style: body(15))),
          ],
        ),
      ),
    );
    if (c.game != Game.chaos) return _real(c, line);
    final facts = [
      ('${c.handSize}', tr('cartes', 'cards')),
      ('${c.turnSeconds} s', tr('par tour', 'per turn')),
      (c.survival ? '∞' : '${c.rounds}', !c.survival && c.rounds == 1 ? tr('manche', 'round') : tr('manches', 'rounds')),
      ('${c.deckSize}', tr('au paquet', 'in deck')),
    ];
    return Screen(
      title: tr('Règles', 'Rules'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _tabs(),
          const SizedBox(height: 14),
          Text(modeText(_mode), style: display(20, color: shade(modeColor(_mode), .3))),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (a, b) in facts)
                Expanded(
                  child: Column(
                    children: [
                      Text(a, style: display(22)),
                      Text(b, style: body(12.5, color: C.grey)),
                    ],
                  ),
                ),
            ],
          ),
          Section(tr('POSER', 'PLAYING')),
          if (c.matchColor) line(tr('Même couleur', 'Same color'), const [GameCard.number(0, Suit.red, 7)], const [GameCard.number(1, Suit.red, 2)]),
          if (c.matchHigher) line(tr('Valeur plus haute', 'Higher value'), const [GameCard.number(0, Suit.red, 7)], const [GameCard.number(1, Suit.blue, 9)]),
          if (c.matchEqual) line(tr('Même valeur', 'Same value'), const [GameCard.number(0, Suit.red, 7)], const [GameCard.number(1, Suit.green, 7)]),
          if (c.maxCombo > 1) ...[
            line(tr('Paire, brelan, carré : valeurs identiques', 'Pair, triple, quad: matching values'), const [
              GameCard.number(0, Suit.red, 4),
              GameCard.number(1, Suit.blue, 4),
              GameCard.number(2, Suit.green, 4),
            ]),
            line(
              tr('Même nombre de cartes, valeur plus haute', 'Same number of cards, higher value'),
              const [GameCard.number(0, Suit.red, 5), GameCard.number(1, Suit.blue, 5)],
              const [GameCard.number(2, Suit.green, 8), GameCard.number(3, Suit.yellow, 8)],
            ),
          ],
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final t in [
                  switch (c.drawRule) {
                    DrawRule.none => tr('Rien à jouer : tu passes.', 'Nothing to play: you pass.'),
                    DrawRule.one => tr('Rien à jouer : pioche 1 carte, joue-la ou passe.', 'Nothing to play: draw 1 card, play it or pass.'),
                    DrawRule.untilPlayable => tr('Rien à jouer : pioche jusqu’à pouvoir jouer.', 'Nothing to play: draw until you can.'),
                  },
                  c.passLocksOut
                      ? tr('Passer te sort de la pile jusqu’à la suivante.', 'Passing locks you out until the next pile.')
                      : tr('Passer ne t’empêche pas de rejouer au tour suivant.', 'After passing you can still play next turn.'),
                  tr('Quand tous les autres passent, le dernier à avoir posé ouvre une nouvelle pile.', 'When everyone else passes, the last to play opens a new pile.'),
                  if (c.lastCardRule)
                    tr(
                      'Avant-dernière carte posée : crie CHAOS ! en 3 s, ou +${c.lastCardPenalty} cartes si on te dénonce.',
                      'Down to one card: call CHAOS! within 3 s, or +${c.lastCardPenalty} cards if reported.',
                    ),
                  if (c.hierarchy) tr('Entre les manches, les derniers donnent leurs meilleures cartes aux premiers.', 'Between rounds, the last give their best cards to the first.'),
                  if (c.survival) tr('Le dernier de la manche est éliminé.', 'The last of each round is eliminated.'),
                  if (c.teams) tr('Les points de l’équipe s’additionnent.', 'Team points add up.'),
                  tr('Plus de cartes : tu prends le meilleur titre encore libre.', 'Out of cards: you take the best title left.'),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 5, right: 10),
                          child: Transform.rotate(angle: .78, child: Container(width: 8, height: 8, color: C.gold)),
                        ),
                        Expanded(child: Text(t, style: body(15))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Section(tr('POUVOIRS', 'POWERS')),
          for (final p in Power.values)
            if ((c.powers[p] ?? 0) > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Panel(
                  cut: 12,
                  pad: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      CardView(card: GameCard.power(90 + p.index, p), width: 46, attack: c.attackCount),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(powerName(p), style: display(17, color: shade(powerColor(p), .35))),
                            const SizedBox(height: 2),
                            Text(powerText(p, c), style: body(14.5, color: C.grey)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (c.events.isNotEmpty) ...[
            Section(tr('ÉVÉNEMENTS', 'EVENTS')),
            for (final e in ChaosEvent.values)
              if (c.events.contains(e))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(
                    cut: 10,
                    border: eventColor(e),
                    pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(eventName(e), style: display(16, color: shade(eventColor(e), .35))),
                        Text(eventText(e), style: body(14.5, color: C.grey)),
                      ],
                    ),
                  ),
                ),
          ],
          Section(tr('TITRES', 'TITLES')),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 12,
            children: [
              for (var i = 0; i < 8; i++)
                SizedBox(
                  width: 72,
                  child: Column(
                    children: [
                      PaintBox(46, (c, r) => paintTitle(c, r, i), id: 't$i'),
                      const SizedBox(height: 4),
                      Text(titleNames(app.settings.lang)[i], style: body(13, color: titleColors[i])),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
