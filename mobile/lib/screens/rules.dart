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
  late GameMode _mode = widget.config?.mode ?? GameMode.classic;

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
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final m in GameMode.values)
                  if (m != GameMode.custom || widget.config?.mode == m)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Panel(
                        cut: 10,
                        pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        color: m == _mode ? shade(modeColor(m), -.25) : C.panel,
                        onTap: () => setState(() => _mode = m),
                        child: Text(modeName(m), style: body(15)),
                      ),
                    ),
              ],
            ),
          ),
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
