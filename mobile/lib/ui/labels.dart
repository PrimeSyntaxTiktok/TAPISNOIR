/// Textes liés au moteur : modes, événements, objets, succès, erreurs.
library;

import 'package:chaos_engine/chaos_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import 'art.dart';

String modeName(GameMode m) => switch (m) {
  GameMode.classic => tr('Classique', 'Classic'),
  GameMode.president => tr('Président', 'President'),
  GameMode.colors => tr('Couleurs', 'Colors'),
  GameMode.extreme => tr('Chaos extrême', 'Extreme Chaos'),
  GameMode.turbo => 'Turbo',
  GameMode.duel => tr('Duel', 'Duel'),
  GameMode.survival => tr('Survie', 'Survival'),
  GameMode.teams => tr('Équipes', 'Teams'),
  GameMode.tournament => tr('Tournoi', 'Tournament'),
  GameMode.custom => tr('Personnalisé', 'Custom'),
};
String modeNameOf(String id) => modeName(GameMode.values.asNameMap()[id] ?? GameMode.classic);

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
};

Color modeColor(GameMode m) => const [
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
  }
}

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
};

String playerTitle(String id) => _names['title.$id']?[app.settings.lang == 'en' ? 1 : 0] ?? '';

const Map<String, List<Color>> bannerColors = {
  'night': [Color(0xFF26325C), Color(0xFF10162B)], 'sunset': [Color(0xFFFF7A4B), Color(0xFF7A1F6B)], //
  'ocean': [Color(0xFF1AA3C9), Color(0xFF123A8C)], 'forest': [Color(0xFF2FA866), Color(0xFF0C3A2E)],
  'plasma': [Color(0xFFF03CC8), Color(0xFF3A1BB5)], 'gold': [Color(0xFFE9AE3C), Color(0xFF7A4A08)],
};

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
  _ => stat,
};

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
