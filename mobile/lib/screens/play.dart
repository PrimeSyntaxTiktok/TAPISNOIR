/// Choix du mode, configuration, parties en ligne, privées, hors ligne et Wi-Fi.
library;

import 'dart:async';

import 'package:chaos_engine/chaos_engine.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/app.dart';
import '../core/cloud.dart';
import '../core/links.dart';
import '../core/native.dart';
import '../core/session.dart';
import '../game/game_screen.dart';
import '../ui/art.dart';
import '../ui/cards.dart';
import '../ui/labels.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';
import 'account.dart';
import 'cup.dart';
import 'lobby.dart';

Future<void> openCup(BuildContext context) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    settings: const RouteSettings(name: 'cup'),
    builder: (_) => const CupScreen(),
  ),
);

/// Ouvre un salon en affichant l'attente, puis l'erreur éventuelle.
Future<void> openRoom(BuildContext context, Future<GameSession> Function() open) async {
  if (session != null) return;
  final nav = Navigator.of(context);
  unawaited(
    popup<void>(
      context,
      dismiss: false,
      width: 220,
      (_) => PopScope(
        canPop: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(tr('Connexion…', 'Connecting…'), style: body(16)),
          ],
        ),
      ),
    ),
  );
  try {
    final s = await open();
    nav.pop();
    await nav.push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'lobby'),
        builder: (_) => LobbyScreen(s),
      ),
    );
  } on FirebaseFailure catch (e) {
    nav.pop();
    toast(errText(e.code), color: C.red);
  } on Object {
    nav.pop();
    toast(errText('network'), color: C.red);
  }
}

/// Vérifie la connexion, sinon ouvre l'écran de compte. Vrai si prêt à jouer en ligne.
Future<bool> needOnline(BuildContext context) async {
  final c = app.cloud;
  if (c.maintenance) {
    toast(tr('Maintenance en cours.', 'Under maintenance.'));
    return false;
  }
  if (c.online) return true;
  if (c.state == CloudState.banned) {
    toast(tr('Accès en ligne suspendu.', 'Online access suspended.'), color: C.red);
    return false;
  }
  if (c.signedIn && c.state != CloudState.needName) {
    await c.retry();
    if (c.online) return true;
    if (c.state == CloudState.offline) {
      toast(errText('network'), color: C.red);
      return false;
    }
  }
  if (!context.mounted) return false;
  await go(context, const AccountScreen());
  return c.online;
}

/// Invite un ami : dans le salon en cours, sinon dans un nouveau salon privé du jeu choisi.
Future<void> inviteFriend(BuildContext context, Friend f) async {
  final uid = f.profile.uid, s = session;
  if (s != null) {
    if (!s.online || s.closed) return toast(tr('Termine d’abord ta partie', 'Finish your game first'));
    final e = await app.cloud.invite(uid, s.client.code, s.client.config.game);
    if (e == null) s.invited.add(uid);
    return toast(e == null ? tr('Invitation envoyée', 'Invitation sent') : errText(e), color: e == null ? C.panel2 : C.red);
  }
  final last = lastConfig('room');
  final m = await popup<GameMode>(
    context,
    width: 560,
    (x) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AvatarView(f.profile.avatar, frame: f.profile.frame, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Text(f.profile.name, overflow: TextOverflow.ellipsis, style: display(23)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ModePicker(last.mode, (m) => Navigator.pop(x, m)),
      ],
    ),
  );
  if (m == null || !context.mounted || !await needOnline(context) || !context.mounted) return;
  final cfg = RulesConfig.preset(m, botLevel: last.botLevel);
  await openRoom(context, () async {
    final s = await GameSession.createOnline(cfg);
    final e = await app.cloud.invite(uid, s.client.code, cfg.game);
    if (e == null) s.invited.add(uid);
    toast(e == null ? tr('Invitation envoyée', 'Invitation sent') : errText(e), color: e == null ? C.panel2 : C.red);
    return s;
  });
}

Future<void> joinRoom(BuildContext context, String code) async {
  if (!await needOnline(context) || !context.mounted) return;
  await openRoom(context, () => GameSession.joinOnline(code));
}

// ------------------------------------------------------------------ Cartes de mode

class ModeTile extends StatelessWidget {
  const ModeTile(this.mode, {super.key, this.selected = false, this.onTap, this.game = false});
  final GameMode mode;
  final bool selected, game;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final whole = game || mode.game != Game.chaos;
    final k = whole ? gameColor(mode.game) : modeColor(mode);
    return Panel(
      cut: 16,
      pad: const EdgeInsets.all(11),
      color: selected ? shade(k, -.42) : C.panel,
      border: selected ? k : null,
      onTap: onTap,
      child: Row(
        children: [
          PaintBox(42, (c, r) => whole ? paintGame(c, r, mode.game) : paintMode(c, r, mode), id: whole ? 'g${mode.game.name}' : mode.name),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(whole ? gameName(mode.game) : modeName(mode), style: display(17)),
                ),
                const SizedBox(height: 2),
                Text(
                  whole ? gameText(mode.game) : modeText(mode),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: body(12, color: selected ? C.white : C.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ModePicker extends StatelessWidget {
  const ModePicker(this.value, this.onPick, {super.key, this.modes = GameMode.values});
  final GameMode value;
  final void Function(GameMode) onPick;
  final List<GameMode> modes;
  @override
  Widget build(BuildContext context) {
    final l = [
      for (final m in modes)
        if (!app.cloud.modeDisabled(m.name)) m,
    ];
    // Un jeu = sa première variante ; le Chaos garde la variante choisie.
    final games = <GameMode>[
      for (final g in Game.values)
        if (l.where((m) => m.game == g).firstOrNull case final m?) value.game == g ? value : m,
    ];
    final variants = value.game == Game.chaos
        ? [
            for (final m in l)
              if (m.game == Game.chaos) m,
          ]
        : const <GameMode>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _grid(games, (m) => ModeTile(m, game: true, selected: m.game == value.game, onTap: () => onPick(m.game == value.game ? value : m))),
        if (variants.length > 1) ...[Section(tr('VARIANTES DU CHAOS', 'CHAOS VARIANTS')), _grid(variants, (m) => ModeTile(m, selected: m == value, onTap: () => onPick(m)))],
      ],
    );
  }

  Widget _grid(List<GameMode> l, Widget Function(GameMode) tile) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 290) {
        return Column(
          children: [for (final m in l) Padding(padding: const EdgeInsets.only(bottom: 8), child: tile(m))],
        );
      }
      return Column(
        children: [
          for (var i = 0; i < l.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tile(l[i])),
                    const SizedBox(width: 9),
                    Expanded(child: i + 1 < l.length ? tile(l[i + 1]) : const SizedBox()),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Places, manches, niveau des bots ; tout le reste en mode personnalisé.
class ConfigPanel extends StatelessWidget {
  const ConfigPanel(this.c, this.onChange, {super.key, this.bots = true});
  final RulesConfig c;
  final void Function(RulesConfig)? onChange;
  final bool bots;
  @override
  Widget build(BuildContext context) {
    final f = onChange;
    void Function(int)? i(RulesConfig Function(int) g) => f == null ? null : (v) => f(g(v));
    void Function(bool)? b(RulesConfig Function(bool) g) => f == null ? null : (v) => f(g(v));
    final lo = c.teams
        ? 4
        : c.survival
        ? 3
        : 2;
    final errs = c.validate();
    if (c.game != Game.chaos) {
      final house = houseRules[c.game]!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Panel(
            child: Column(
              children: [
                Stepper2(tr('Joueurs', 'Players'), c.seats, c.minSeats, c.maxSeats, i((v) => c.withSeats(v))),
                if (c.game == Game.chevaux) Stepper2(tr('Chevaux', 'Horses'), c.handSize, 1, 4, i((v) => c.copyWith(handSize: v))),
                if (c.game == Game.quinze || c.game == Game.huit) Stepper2(tr('Cartes en main', 'Hand size'), c.handSize, 5, 10, i((v) => c.copyWith(handSize: v))),
                if (const {Game.quinze, Game.president, Game.huit, Game.menteur, Game.puissance4}.contains(c.game)) Stepper2(tr('Manches', 'Rounds'), c.rounds, 1, 10, i((v) => c.copyWith(rounds: v))),
                Stepper2(tr('Temps par tour', 'Turn time'), c.turnSeconds, 5, 60, i((v) => c.copyWith(turnSeconds: v)), step: 5, show: (v) => '$v s'),
                if (bots) ...[
                  const SizedBox(height: 6),
                  Choice<BotLevel>({for (final l in BotLevel.values) l: botLevelName(l)}, c.botLevel, f == null ? null : (v) => f(c.copyWith(botLevel: v)), color: C.violet),
                ],
              ],
            ),
          ),
          if (house.isNotEmpty) ...[
            Section(tr('RÈGLES MAISON', 'HOUSE RULES')),
            Panel(
              child: Column(
                children: [
                  for (final h in house) Toggle(houseName(h), c.house.contains(h), b((v) => c.copyWith(house: v ? {...c.house, h} : ({...c.house}..remove(h))))),
                  if (c.game == Game.quinze || c.game == Game.huit) Toggle(tr('Annoncer ${callWord(c)}', 'Call ${callWord(c)}'), c.lastCardRule, b((v) => c.copyWith(lastCardRule: v))),
                ],
              ),
            ),
          ],
          for (final e in errs)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                configText(e),
                textAlign: TextAlign.center,
                style: body(15, color: C.red),
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Column(
            children: [
              if (c.mode != GameMode.duel) Stepper2(tr('Joueurs', 'Players'), c.seats, lo, 8, i((v) => c.withSeats(v)), step: c.teams ? 2 : 1),
              if (!c.survival) Stepper2(tr('Manches', 'Rounds'), c.rounds, 1, 10, i((v) => c.copyWith(rounds: v))),
              if (c.mode != GameMode.turbo) Stepper2(tr('Temps par tour', 'Turn time'), c.turnSeconds, 5, 60, i((v) => c.copyWith(turnSeconds: v)), step: 5, show: (v) => '$v s'),
              if (bots) ...[
                const SizedBox(height: 6),
                Choice<BotLevel>({for (final l in BotLevel.values) l: botLevelName(l)}, c.botLevel, f == null ? null : (v) => f(c.copyWith(botLevel: v)), color: C.violet),
              ],
            ],
          ),
        ),
        if (c.mode == GameMode.custom) ...[
          Section(tr('POSE', 'MATCHING')),
          Panel(
            child: Column(
              children: [
                Toggle(tr('Même couleur', 'Same color'), c.matchColor, b((v) => c.copyWith(matchColor: v))),
                Toggle(tr('Valeur plus haute', 'Higher value'), c.matchHigher, b((v) => c.copyWith(matchHigher: v))),
                Toggle(tr('Même valeur', 'Same value'), c.matchEqual, b((v) => c.copyWith(matchEqual: v))),
                Stepper2(tr('Combinaison max', 'Max combo'), c.maxCombo, 1, 4, i((v) => c.copyWith(maxCombo: v))),
                Toggle(tr('Pouvoirs sur combinaisons', 'Powers on combos'), c.powersInCombos, b((v) => c.copyWith(powersInCombos: v))),
                Toggle(tr('Passer exclut de la pile', 'Passing locks out'), c.passLocksOut, b((v) => c.copyWith(passLocksOut: v))),
              ],
            ),
          ),
          Section(tr('CARTES', 'CARDS')),
          Panel(
            child: Column(
              children: [
                Stepper2(tr('Cartes en main', 'Hand size'), c.handSize, 3, 15, i((v) => c.copyWith(handSize: v))),
                Stepper2(tr('Exemplaires des numéros', 'Number copies'), c.copies, 1, 3, i((v) => c.copyWith(copies: v))),
                Stepper2(tr('Valeur maximale', 'Highest value'), c.values.last, 6, 12, i((v) => c.copyWith(values: [for (var n = 1; n <= v; n++) n]))),
                const SizedBox(height: 6),
                Choice<DrawRule>(
                  {DrawRule.one: tr('Pioche 1', 'Draw 1'), DrawRule.untilPlayable: tr('Jusqu’à jouer', 'Until playable'), DrawRule.none: tr('Sans pioche', 'No draw')},
                  c.drawRule,
                  f == null ? null : (v) => f(c.copyWith(drawRule: v)),
                ),
                Toggle(tr('Piocher à tout moment', 'Draw anytime'), c.drawAnytime, b((v) => c.copyWith(drawAnytime: v))),
              ],
            ),
          ),
          Section(tr('POUVOIRS', 'POWERS')),
          Panel(
            child: Column(
              children: [
                for (final p in Power.values) Stepper2(powerName(p), c.powers[p] ?? 0, 0, 8, i((v) => c.copyWith(powers: {...c.powers, p: v}))),
                Stepper2(tr('Cartes par attaque', 'Cards per attack'), c.attackCount, 1, 6, i((v) => c.copyWith(attackCount: v))),
                Stepper2(tr('Cartes volées', 'Cards stolen'), c.stealCount, 1, 3, i((v) => c.copyWith(stealCount: v))),
                Toggle(tr('Attaques cumulables', 'Stackable attacks'), c.stackAttacks, b((v) => c.copyWith(stackAttacks: v))),
              ],
            ),
          ),
          Section(tr('DÉROULEMENT', 'GAME FLOW')),
          Panel(
            child: Column(
              children: [
                Toggle(tr('Crier CHAOS !', 'Call CHAOS!'), c.lastCardRule, b((v) => c.copyWith(lastCardRule: v))),
                Toggle(tr('Hiérarchie entre les manches', 'Hierarchy between rounds'), c.hierarchy, b((v) => c.copyWith(hierarchy: v))),
                Toggle(tr('Élimination', 'Elimination'), c.survival, b((v) => c.copyWith(survival: v, teams: v ? false : null).withSeats(v && c.seats < 3 ? 3 : c.seats))),
                Toggle(tr('Équipes', 'Teams'), c.teams, b((v) => c.copyWith(teams: v, survival: v ? false : null).withSeats(v ? (c.seats < 4 ? 4 : c.seats ~/ 2 * 2) : c.seats))),
              ],
            ),
          ),
          Section(tr('ÉVÉNEMENTS', 'EVENTS')),
          Panel(
            child: Column(
              children: [
                Stepper2(tr('Fréquence', 'Frequency'), c.eventPercent, 0, 30, i((v) => c.copyWith(eventPercent: v)), step: 3, show: (v) => '$v %'),
                for (final e in ChaosEvent.values) Toggle(eventName(e), c.events.contains(e), b((v) => c.copyWith(events: v ? {...c.events, e} : ({...c.events}..remove(e))))),
              ],
            ),
          ),
        ],
        for (final e in errs)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              configText(e),
              textAlign: TextAlign.center,
              style: body(15, color: C.red),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Hors ligne

RulesConfig lastConfig(String key) {
  final j = app.read('cfg.$key');
  if (j != null) {
    try {
      return RulesConfig.fromJson(j);
    } on Object {
      // Ancien format.
    }
  }
  return RulesConfig.preset(GameMode.quinze);
}

class OfflineScreen extends StatefulWidget {
  const OfflineScreen({super.key, this.mode});
  final GameMode? mode;
  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends State<OfflineScreen> {
  late RulesConfig _c = widget.mode == null ? lastConfig('off') : RulesConfig.preset(widget.mode!, botLevel: lastConfig('off').botLevel);
  bool _busy = false;

  Future<void> _start() async {
    if (app.savedGame != null && !await confirm(context, tr('Remplacer la partie en pause ?', 'Replace the paused game?'), tr('Nouvelle partie', 'New game'))) return;
    setState(() => _busy = true);
    app
      ..store('cfg.off', _c.toJson())
      ..savedGame = null;
    final s = await GameSession.offline(_c);
    if (!mounted) return;
    setState(() => _busy = false);
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => GameScreen(s)));
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: tr('Hors ligne', 'Offline'),
    bottom: Btn(tr('JOUER', 'PLAY'), _c.validate().isEmpty ? _start : null, busy: _busy, size: 24, height: 62, color: C.red),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ModePicker(
          _c.mode,
          modes: [
            for (final m in GameMode.values)
              if (m != GameMode.tournament) m,
          ],
          (m) => setState(() => _c = RulesConfig.preset(m, botLevel: _c.botLevel)),
        ),
        const SizedBox(height: 4),
        ConfigPanel(_c, (c) => setState(() => _c = c)),
      ],
    ),
  );
}

// ------------------------------------------------------------------ Partie privée

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key, this.mode});
  final GameMode? mode;
  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  late RulesConfig _c = widget.mode == null ? lastConfig('room') : RulesConfig.preset(widget.mode!, botLevel: lastConfig('room').botLevel);
  bool _lan = false, _public = false;

  Future<void> _create() async {
    app.store('cfg.room', _c.toJson());
    if (_lan) return openRoom(context, () => GameSession.hostLan(_c));
    if (!await needOnline(context) || !mounted) return;
    await openRoom(context, () => GameSession.createOnline(_c, isPublic: _public));
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: tr('Créer un salon', 'Create a room'),
    bottom: Btn(tr('CRÉER', 'CREATE'), _c.validate().isEmpty ? _create : null, size: 24, height: 62, color: C.violet),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lanSupported) ...[
          Choice({false: tr('Internet', 'Internet'), true: tr('Wi-Fi local', 'Local Wi-Fi')}, _lan, (v) => setState(() => _lan = v), height: 48),
          const SizedBox(height: 10),
        ],
        ModePicker(_c.mode, (m) => setState(() => _c = RulesConfig.preset(m, botLevel: _c.botLevel))),
        const SizedBox(height: 4),
        ConfigPanel(_c, (c) => setState(() => _c = c)),
        const SizedBox(height: 10),
        Panel(
          child: Column(
            children: [
              if (!_lan) Toggle(tr('Visible dans les salons publics', 'Listed in public rooms'), _public, (v) => setState(() => _public = v)),
              Toggle(tr('Bots autorisés', 'Allow bots'), _c.allowBots, (v) => setState(() => _c = _c.copyWith(allowBots: v))),
              Toggle(tr('Spectateurs autorisés', 'Allow spectators'), _c.spectators, (v) => setState(() => _c = _c.copyWith(spectators: v))),
            ],
          ),
        ),
      ],
    ),
  );
}

// ------------------------------------------------------------------ Jouer

/// Salons publics rechargés toutes les 12 secondes.
mixin _Rooms<T extends StatefulWidget> on State<T> {
  List<LobbyInfo>? rooms;
  String err = '';
  Timer? _timer;

  void startRooms() {
    unawaited(load());
    _timer = Timer.periodic(const Duration(seconds: 12), (_) => unawaited(load()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    if (!app.cloud.online || session != null) return;
    try {
      final l = await OnlineLink.browse(app.cloud.fb);
      if (mounted) {
        setState(() {
          rooms = l.where((r) => !app.cloud.modeDisabled(r.mode)).toList();
          err = '';
        });
      }
    } on FirebaseFailure catch (e) {
      if (mounted) setState(() => err = e.code);
    }
  }

  List<Widget> roomList(List<LobbyInfo> l, {String empty = ''}) {
    if (!app.cloud.online) {
      return [
        Panel(
          child: Column(
            children: [
              Text(
                cloudText(),
                textAlign: TextAlign.center,
                style: body(15, color: C.grey),
              ),
              const SizedBox(height: 12),
              Btn(tr('SE CONNECTER', 'CONNECT'), () async {
                if (await needOnline(context)) unawaited(load());
              }, busy: app.cloud.state == CloudState.connecting),
            ],
          ),
        ),
      ];
    }
    if (rooms == null && err.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.all(30),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (err.isNotEmpty) return [Empty(Icons.wifi_off_rounded, errText(err))];
    if (l.isEmpty) return [Empty(Icons.meeting_room_rounded, empty.isEmpty ? tr('Aucun salon ouvert', 'No open rooms') : empty)];
    return [for (final r in l) RoomTile(r.host, r.mode, r.players, r.seats, () => unawaited(joinRoom(context, r.code)), ranked: r.ranked)];
  }
}

enum _Go { quick, ranked, create, join, offline }

Future<void> _launch(BuildContext context, Game g, VoidCallback reload) async {
  final r = await popup<(_Go, GameMode)>(context, width: 460, (_) => _GameSheet(g));
  if (r == null || !context.mounted) return;
  final (a, m) = r;
  switch (a) {
    case _Go.create:
      await go(context, CreateRoomScreen(mode: m));
    case _Go.join:
      await go(context, RoomsScreen(game: g));
    case _Go.offline:
      await go(context, OfflineScreen(mode: m));
    case _Go.quick || _Go.ranked:
      if (!await needOnline(context) || !context.mounted) return;
      await openRoom(context, () => quickMatch(ranked: a == _Go.ranked, mode: m));
  }
  reload();
}

class _GameSheet extends StatefulWidget {
  const _GameSheet(this.g);
  final Game g;
  @override
  State<_GameSheet> createState() => _GameSheetState();
}

class _GameSheetState extends State<_GameSheet> {
  late final List<GameMode> _variants = [
    for (final m in modesOf(widget.g))
      if (m != GameMode.custom && m != GameMode.tournament && !app.cloud.modeDisabled(m.name)) m,
  ];
  late GameMode _m = _variants.firstOrNull ?? modesOf(widget.g).first;

  @override
  Widget build(BuildContext context) {
    final g = widget.g, k = gameColor(g), d = Division.of(app.profile.rating);
    void pick(_Go a) => Navigator.pop(context, (a, _m));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            PaintBox(68, (c, r) => paintGame(c, r, g), id: 'g${g.name}'),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(gameName(g), style: display(30)),
                  ),
                  Text(
                    gameText(g),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: body(13.5, color: C.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_variants.length > 1) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final m in _variants)
                Panel(
                  cut: 9,
                  pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  color: m == _m ? shade(k, -.35) : C.panel2,
                  border: m == _m ? k : null,
                  onTap: () => setState(() => _m = m),
                  child: Text(modeName(m), style: body(14)),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Btn(tr('RAPIDE', 'QUICK'), () => pick(_Go.quick), icon: Icons.bolt_rounded, color: C.red, height: 64, size: 19),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Btn(tr('CLASSÉE', 'RANKED'), () => pick(_Go.ranked), paint: (c, r) => paintDivision(c, r, d.index), color: const Color(0xFF3A49A8), height: 64, size: 19),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Btn(tr('CRÉER', 'CREATE'), () => pick(_Go.create), icon: Icons.add_rounded, color: C.violet, height: 56, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(child: Btn(tr('REJOINDRE', 'JOIN'), () => pick(_Go.join), icon: Icons.login_rounded, height: 56, size: 17)),
          ],
        ),
        const SizedBox(height: 10),
        Btn(tr('CONTRE DES BOTS', 'VS BOTS'), () => pick(_Go.offline), icon: Icons.smart_toy_rounded, color: const Color(0xFF12976A), height: 50, size: 16),
      ],
    );
  }
}

class _GameTile extends StatelessWidget {
  const _GameTile(this.g, this.open, this.onTap);
  final Game g;
  final int open;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final k = gameColor(g);
    return Panel(
      cut: 16,
      pad: const EdgeInsets.fromLTRB(10, 14, 10, 12),
      color: Color.lerp(C.panel, k, .16),
      border: k.withValues(alpha: .55),
      onTap: onTap,
      child: SizedBox(
        height: 138,
        child: Column(
          children: [
            PaintBox(58, (c, r) => paintGame(c, r, g), id: 'g${g.name}'),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(gameName(g), style: display(20)),
            ),
            const SizedBox(height: 3),
            Expanded(
              child: Text(
                gameText(g),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: body(12, color: C.grey),
              ),
            ),
            if (open > 0)
              Text(
                '$open ${tr(open > 1 ? 'salons' : 'salon', open > 1 ? 'rooms' : 'room')}',
                style: body(12, color: C.green, w: FontWeight.w800),
              ),
          ],
        ),
      ),
    );
  }
}

class OnlineScreen extends StatefulWidget {
  const OnlineScreen({super.key});
  @override
  State<OnlineScreen> createState() => _OnlineScreenState();
}

class _OnlineScreenState extends State<OnlineScreen> with _Rooms<OnlineScreen> {
  String _q = '';
  bool _free = true;
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    startRooms();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<LobbyInfo> _match(String q) => [
    for (final r in rooms ?? const <LobbyInfo>[])
      if (r.host.toLowerCase().contains(q.toLowerCase()) || r.code.toLowerCase() == q.toLowerCase()) r,
  ];

  void _submit(String v) {
    final s = v.trim();
    if (s.isEmpty) return;
    final code = roomCodeOf(s), l = _match(s);
    if (l.isNotEmpty && (code == null || l.first.code == code)) {
      unawaited(joinRoom(context, l.first.code));
    } else if (code != null) {
      unawaited(joinRoom(context, code));
    } else {
      toast(tr('Aucun salon trouvé.', 'No room found.'), color: C.red);
    }
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: tr('Jouer', 'Play'),
    actions: [
      IconBtn(Icons.qr_code_scanner_rounded, () => go(context, const JoinScreen()), label: tr('Code ou Wi-Fi', 'Code or Wi-Fi')),
      IconBtn(Icons.refresh_rounded, load, label: tr('Actualiser', 'Refresh')),
    ],
    maxWidth: pcNav.shown ? 1010 : 640,
    child: ListenableBuilder(
      listenable: app.cloud,
      builder: (context, _) {
        final q = _q, code = q.isEmpty ? null : roomCodeOf(q), found = q.isEmpty ? const <LobbyInfo>[] : _match(q);
        final games = [
          for (final g in Game.values)
            if (modesOf(g).any((m) => !app.cloud.modeDisabled(m.name))) g,
        ];
        final open = <Game, int>{};
        for (final r in rooms ?? const <LobbyInfo>[]) {
          final g = GameMode.values.asNameMap()[r.mode]?.game;
          if (g != null && r.players < r.seats) open[g] = (open[g] ?? 0) + 1;
        }
        final list = [
          for (final r in rooms ?? const <LobbyInfo>[])
            if (!_free || r.players < r.seats) r,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Field(_ctrl, tr('Hôte ou code', 'Host or code'), icon: Icons.search_rounded, max: 16, onChanged: (v) => setState(() => _q = v.trim()), onSubmit: _submit),
                ),
                const SizedBox(width: 10),
                IconBtn(Icons.arrow_forward_rounded, () => _submit(_ctrl.text), label: tr('Rejoindre', 'Join'), size: 52),
              ],
            ),
            if (q.isNotEmpty) ...[
              const SizedBox(height: 10),
              if (code != null && !found.any((r) => r.code == code))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(
                    cut: 12,
                    pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: C.blue,
                    onTap: () => unawaited(joinRoom(context, code)),
                    child: Row(
                      children: [
                        const Icon(Icons.vpn_key_rounded, color: C.blue),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(tr('Salon', 'Room'), style: body(16, w: FontWeight.w800)),
                        ),
                        Text(code, style: display(20, spacing: 3)),
                        const SizedBox(width: 6),
                        const Icon(Icons.chevron_right_rounded, color: C.grey),
                      ],
                    ),
                  ),
                ),
              ...roomList(found, empty: tr('Aucun hôte trouvé', 'No host found')),
            ],
            Section(tr('LES JEUX', 'GAMES')),
            LayoutBuilder(
              builder: (_, b) {
                final n = b.maxWidth >= 760 ? 4 : (b.maxWidth >= 430 ? 3 : 2), w = (b.maxWidth - 10 * (n - 1) - .5) / n;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [for (final g in games) SizedBox(width: w, child: _GameTile(g, open[g] ?? 0, () => unawaited(_launch(context, g, () => unawaited(load())))))],
                );
              },
            ),
            Section(
              tr('SALONS PUBLICS', 'PUBLIC ROOMS'),
              trailing: app.cloud.online
                  ? Panel(
                      cut: 9,
                      pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      color: _free ? C.blue : C.panel,
                      onTap: () => setState(() => _free = !_free),
                      child: Text(tr('Places libres', 'Free seats'), style: body(13.5)),
                    )
                  : null,
            ),
            ...roomList(list),
          ],
        );
      },
    ),
  );
}

/// Salons publics d'un jeu.
class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key, required this.game});
  final Game game;
  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> with _Rooms<RoomsScreen> {
  @override
  void initState() {
    super.initState();
    startRooms();
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: gameName(widget.game),
    actions: [IconBtn(Icons.refresh_rounded, load, label: tr('Actualiser', 'Refresh'))],
    child: ListenableBuilder(
      listenable: app.cloud,
      builder: (context, _) {
        final l = [
          for (final r in rooms ?? const <LobbyInfo>[])
            if (GameMode.values.asNameMap()[r.mode]?.game == widget.game) r,
        ]..sort((a, b) => (b.players < b.seats ? 1 : 0).compareTo(a.players < a.seats ? 1 : 0));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Btn(tr('CODE', 'CODE'), () => go(context, const JoinScreen()), icon: Icons.vpn_key_rounded, color: C.panel2, height: 52, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Btn(
                    tr('CRÉER', 'CREATE'),
                    () => go(context, CreateRoomScreen(mode: modesOf(widget.game).first)),
                    icon: Icons.add_rounded,
                    color: C.violet,
                    height: 52,
                    size: 16,
                  ),
                ),
              ],
            ),
            Section(tr('SALONS PUBLICS', 'PUBLIC ROOMS')),
            ...roomList(l),
          ],
        );
      },
    ),
  );
}

class RoomTile extends StatelessWidget {
  const RoomTile(this.host, this.mode, this.players, this.seats, this.onTap, {super.key, this.ranked = false});
  final String host, mode;
  final int players, seats;
  final bool ranked;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final m = GameMode.values.asNameMap()[mode] ?? GameMode.classic;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        cut: 12,
        pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        onTap: onTap,
        child: Row(
          children: [
            PaintBox(36, (c, r) => paintMode(c, r, m), id: mode),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    host,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(16, w: FontWeight.w800),
                  ),
                  Text(ranked ? tr('Classée', 'Ranked') : modeName(m), style: body(13.5, color: ranked ? C.gold : C.grey)),
                ],
              ),
            ),
            Text('$players/$seats', style: display(19, color: players < seats ? C.green : C.grey)),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: C.grey),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Rejoindre

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});
  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _code = TextEditingController(), _ip = TextEditingController(), _lan = LanDiscovery();
  List<LanRoomInfo> _found = [];

  @override
  void initState() {
    super.initState();
    if (!lanSupported) return;
    unawaited(Native.multicast(true));
    _lan.onChange = (l) {
      if (mounted) setState(() => _found = l);
    };
    unawaited(_lan.start());
  }

  @override
  void dispose() {
    _lan.stop();
    if (session?.server == null) unawaited(Native.multicast(false));
    _code.dispose();
    _ip.dispose();
    super.dispose();
  }

  void _join(String s) {
    final lan = RegExp(r'^(?:cardchaos://lan/)?(\d{1,3}(?:\.\d{1,3}){3})(?::(\d{2,5}))?$').firstMatch(s.trim());
    if (lan != null) {
      final ok = lan[1]!.split('.').every((p) => int.parse(p) < 256);
      if (!ok) return toast(tr('Adresse invalide.', 'Invalid address.'), color: C.red);
      unawaited(openRoom(context, () => GameSession.joinLan('${lan[1]}:${lan[2] ?? lanPort}')));
      return;
    }
    final code = roomCodeOf(s);
    if (code == null) return toast(tr('Code invalide.', 'Invalid code.'), color: C.red);
    unawaited(joinRoom(context, code));
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: tr('Rejoindre', 'Join'),
    maxWidth: 520,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        TextField(
          controller: _code,
          autofocus: Native.pc,
          onSubmitted: (v) => v.length == 6 ? _join(v) : null,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          maxLength: 6,
          style: display(38, spacing: 10),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
            TextInputFormatter.withFunction((_, v) => v.copyWith(text: v.text.toUpperCase())),
          ],
          onChanged: (v) {
            setState(() {});
            if (v.length == 6 && !Native.pc) FocusScope.of(context).unfocus();
          },
          decoration: InputDecoration(
            counterText: '',
            hintText: '······',
            hintStyle: display(38, color: C.panel2, spacing: 10),
            filled: true,
            fillColor: const Color(0xFF0C1120),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 12),
        Btn(tr('REJOINDRE', 'JOIN'), _code.text.length == 6 ? () => _join(_code.text) : null, size: 22, height: 60),
        if (lanSupported) ...[
          const SizedBox(height: 10),
          Btn(
            tr('SCANNER UN QR CODE', 'SCAN A QR CODE'),
            () async {
              final s = await go<String>(context, const ScanScreen());
              if (s != null && mounted) _join(s);
            },
            icon: Icons.qr_code_scanner_rounded,
            color: C.panel2,
          ),
          Section(tr('SUR CE WI-FI', 'ON THIS WI-FI'), trailing: const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))),
          for (final r in _found) RoomTile(r.host, r.mode, r.players, r.seats, () => unawaited(openRoom(context, () => GameSession.joinLan(r.endpoint)))),
          Row(
            children: [
              Expanded(
                child: Field(_ip, tr('Adresse de l’hôte', 'Host address'), icon: Icons.router_rounded, type: TextInputType.url, max: 21, onSubmit: _join),
              ),
              const SizedBox(width: 10),
              IconBtn(Icons.arrow_forward_rounded, () => _join(_ip.text), label: tr('Rejoindre', 'Join'), size: 52),
            ],
          ),
        ],
      ],
    ),
  );
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _done = false;
  @override
  Widget build(BuildContext context) => Screen(
    title: tr('Scanner', 'Scan'),
    scroll: false,
    child: Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: MobileScanner(
            onDetect: (b) {
              final v = b.barcodes.firstOrNull?.rawValue;
              if (v == null || _done) return;
              if (roomCodeOf(v) == null && !v.startsWith('cardchaos://lan/')) return;
              _done = true;
              Navigator.pop(context, v);
            },
            errorBuilder: (_, e) => ColoredBox(
              color: C.panel,
              child: Center(
                child: Empty(
                  Icons.no_photography_rounded,
                  e.errorCode == MobileScannerErrorCode.permissionDenied
                      ? tr('Autorise la caméra dans Android pour scanner.', 'Allow the camera in Android to scan.')
                      : tr('Caméra indisponible.', 'Camera unavailable.'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
