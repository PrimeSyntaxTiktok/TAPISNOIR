/// Coupe : huit joueurs, trois tours, un champion.
library;

import 'dart:async';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/audio.dart';
import '../core/session.dart';
import '../game/game_screen.dart';
import '../ui/art.dart';
import '../ui/labels.dart';
import '../ui/widgets.dart';

/// État d'une coupe, sauvegardé entre les tours.
class Cup {
  Cup(this.level, this.bots) : alive = ['me', for (final b in bots) b.id];
  Cup.fromJson(Map<dynamic, dynamic> j)
    : level = BotLevel.values.byName(j['lv'] as String),
      bots = [for (final b in j['b'] as List) RoomMember.fromJson(b as Map)],
      alive = (j['al'] as List).cast<String>(),
      stage = j['st'] as int,
      rounds = j['r'] as int,
      seconds = j['sec'] as int,
      stats = (j['s'] as Map).cast<String, int>();

  final BotLevel level;
  final List<RoomMember> bots;

  /// Encore en course, dans l'ordre du tableau : les quatre premiers forment la table du joueur.
  List<String> alive;
  int stage = 0, rounds = 0, seconds = 0;
  Map<String, int> stats = {};

  Map<String, dynamic> toJson() => {
    'lv': level.name, 'b': [for (final b in bots) b.toJson()], 'al': alive, 'st': stage, 'r': rounds, 'sec': seconds, 's': stats, //
  };

  static Cup create(BotLevel level) {
    final names = List.of(botNames)..shuffle(rng);
    final avatars = ['robot', 'cat', 'ghost', 'owl', 'alien', 'panda', 'ninja', 'pirate', 'wizard', 'skull', 'fox']
      ..remove(app.profile.equipped['avatar'])
      ..shuffle(rng);
    return Cup(level, [
      for (var i = 0; i < 7; i++)
        RoomMember('bot-${i + 1}', names[i], isBot: true)
          ..avatar = avatars[i]
          ..level = 1 + rng.nextInt(40)
          ..ready = true,
    ]);
  }

  RoomMember? bot(String id) => bots.where((b) => b.id == id).firstOrNull;
  List<String> get table => stage == 0 ? alive.sublist(0, 4) : alive;

  RulesConfig get config => RulesConfig.preset(GameMode.quinze, seats: stage == 2 ? 2 : 4, rounds: stage == 2 ? 3 : 2, botLevel: level);

  /// Applique le classement de la table du joueur. Renvoie sa place finale, ou 0 s'il continue.
  int finish(List<String> order) {
    final place = order.indexOf('me') + 1;
    if (stage == 2) return place;
    if (place > 2) return stage == 0 ? place + 2 : place;
    final through = order.take(2).toList();
    if (stage == 0) {
      // L'autre table, entre bots de même niveau, est tirée au sort.
      final other = alive.sublist(4)..shuffle(rng);
      through.addAll(other.take(2));
    }
    alive = ['me', ...through.where((id) => id != 'me')];
    stage++;
    return 0;
  }
}

class CupScreen extends StatefulWidget {
  const CupScreen({super.key});
  @override
  State<CupScreen> createState() => _CupScreenState();
}

class _CupScreenState extends State<CupScreen> {
  Cup? _cup;
  BotLevel _level = BotLevel.normal;
  int _place = 0;
  RewardSummary? _reward;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final j = app.read('cup');
    if (j == null) return;
    try {
      _cup = Cup.fromJson(j);
    } on Object {
      app.store('cup', null);
    }
  }

  static List<String> get _stages => [tr('Quart de finale', 'Quarter-final'), tr('Demi-finale', 'Semi-final'), tr('Finale', 'Final')];

  Future<void> _play() async {
    final cup = _cup!;
    setState(() => _busy = true);
    final s = await GameSession.offline(cup.config, cup: true, restore: cupLobby(cup.config, [for (final id in cup.table.where((i) => i != 'me')) cup.bot(id)!]));
    if (!mounted) return;
    await go<void>(context, GameScreen(s));
    if (!mounted) return;
    setState(() => _busy = false);
    final o = s.client.over, v = s.client.view;
    final order = o == null || v == null
        ? [...cup.table.where((i) => i != 'me'), 'me'] // abandon : dernière place
        : [for (final i in (o['order'] as List).cast<int>()) v.players[i].id];
    if (v != null && v.me >= 0) {
      v.players[v.me].stats.forEach((k, n) => cup.stats[k] = (cup.stats[k] ?? 0) + n);
      cup
        ..rounds += v.round
        ..seconds += o?['sec'] as int? ?? 0;
    }
    final place = cup.finish(order);
    if (place == 0) {
      app.store('cup', cup.toJson());
      audio.play('reward');
    } else {
      app.store('cup', null);
      _place = place;
      _reward = app.profile.apply(
        GameReport(mode: 'tournament', rank: place, players: 8, won: place == 1, rounds: cup.rounds, seconds: cup.seconds, stats: cup.stats),
        DateTime.now(),
        boost: app.cloud.event?.boost ?? 1,
      );
      app.touchProfile();
      audio.play(place == 1 ? 'victory' : 'defeat');
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cup = _cup, over = _place > 0;
    return Screen(
      title: tr('La Coupe', 'The Cup'),
      maxWidth: 560,
      bottom: over
          ? Btn(
              tr('NOUVELLE COUPE', 'NEW CUP'),
              () => setState(() {
                _cup = null;
                _place = 0;
                _reward = null;
              }),
              color: C.gold,
              size: 22,
              height: 60,
            )
          : cup == null
          ? Btn(
              tr('COMMENCER', 'START'),
              () {
                final c = Cup.create(_level);
                app.store('cup', c.toJson());
                setState(() => _cup = c);
              },
              color: C.gold,
              size: 24,
              height: 62,
            )
          : Btn('${tr('JOUER', 'PLAY')} · ${_stages[cup.stage]}', _play, busy: _busy, color: C.red, size: 21, height: 62),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          if (over) ...[
            Center(child: PaintBox(130, _place == 1 ? paintTrophy : (c, r) => paintTitle(c, r, titleIndex(_place, 8)), id: 'p$_place')),
            const SizedBox(height: 10),
            Text(
              _place == 1 ? tr('CHAMPION !', 'CHAMPION!') : '$_place / 8',
              textAlign: TextAlign.center,
              style: display(40, color: _place == 1 ? C.gold : C.white),
            ),
            const SizedBox(height: 12),
            if (_reward case final r?)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Coins(r.coins, plus: true, size: 22),
                  const SizedBox(width: 20),
                  Text('+${r.xp} XP', style: display(22, color: shade(C.violet, .35))),
                ],
              ),
          ] else if (cup == null) ...[
            const Center(child: PaintBox(130, paintTrophy, id: 'cup')),
            const SizedBox(height: 14),
            Text(
              tr('Huit joueurs, trois tours, un champion. Au +15.', 'Eight players, three stages, one champion. At +15.'),
              textAlign: TextAlign.center,
              style: body(17, color: C.grey),
            ),
            Section(tr('ADVERSAIRES', 'OPPONENTS')),
            Choice({for (final l in BotLevel.values) l: botLevelName(l)}, _level, (v) => setState(() => _level = v), color: C.violet, height: 48),
          ] else ...[
            Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Column(
                      children: [
                        Bar(i < cup.stage ? 1 : 0, color: C.gold, height: 7),
                        const SizedBox(height: 5),
                        FittedBox(
                          child: Text(_stages[i], style: body(13, color: i == cup.stage ? C.gold : C.grey)),
                        ),
                      ].map((w) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: w)).toList(),
                    ),
                  ),
              ],
            ),
            for (final (t, ids) in [(tr('TA TABLE', 'YOUR TABLE'), cup.table), if (cup.stage == 0) (tr('AUTRE TABLE', 'OTHER TABLE'), cup.alive.sublist(4))]) ...[
              Section(t),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final id in ids)
                    Flexible(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 130),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Panel(
                          cut: 12,
                          pad: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                          border: id == 'me' ? C.blue : null,
                          child: Column(
                            children: [
                              AvatarView(cup.bot(id)?.avatar ?? app.profile.equipped['avatar']!, frame: id == 'me' ? app.profile.equipped['frame']! : 'plain', size: 56),
                              const SizedBox(height: 5),
                              Center(
                                child: Text(cup.bot(id)?.name ?? app.profile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(13.5)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Text(
              cup.stage == 2 ? tr('Un seul gagne.', 'Only one wins.') : tr('Les deux premiers passent.', 'Top two go through.'),
              textAlign: TextAlign.center,
              style: body(15, color: C.grey),
            ),
          ],
        ],
      ),
    );
  }
}
