/// Réglages, confidentialité, version et mise à jour.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app.dart';
import '../core/audio.dart';
import '../core/native.dart';
import '../core/updater.dart';
import '../ui/art.dart';
import '../ui/labels.dart';
import '../ui/shell.dart';
import '../ui/widgets.dart';
import 'account.dart';
import 'rules.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app.settings,
    builder: (context, _) {
      final s = app.settings;
      void Function(bool) b(String k) =>
          (v) => s.set(k, v);
      final tabs = [
        [
          Section(tr('QUALITÉ', 'QUALITY')),
          Choice({Quality.auto.index: 'Auto', 0: tr('Bas', 'Low'), 1: tr('Moyen', 'Mid'), 2: tr('Haut', 'High'), 3: 'Ultra'}, s.quality.index, (v) => s.set('quality', v)),
          const SizedBox(height: 10),
          Toggle(tr('Particules', 'Particles'), s.particles, b('particles')),
          Toggle(tr('Ombres', 'Shadows'), s.shadows, b('shadows')),
          Toggle(tr('Réduire les animations', 'Reduce motion'), s.reduceMotion, b('reduceMotion')),
          if (!kIsWeb) ...[
            Section(tr('IMAGES PAR SECONDE', 'FRAMES PER SECOND')),
            Choice(const {0: 'Max', 120: '120', 90: '90', 60: '60'}, s.fps, (v) {
              s.set('fps', v);
              unawaited(Native.setRefreshRate(v));
            }),
            Section(tr('ORIENTATION', 'ORIENTATION')),
            Choice({0: 'Auto', 1: 'Portrait', 2: tr('Paysage', 'Landscape')}, s.orientation, (v) {
              s.set('orientation', v);
              app.applyOrientation();
            }),
          ],
          if (Native.pc) ...[const SizedBox(height: 12), Btn(tr('Plein écran', 'Full screen'), Native.fullscreen, icon: Icons.fullscreen_rounded, color: C.panel2)],
        ],
        [
          const SizedBox(height: 12),
          SliderRow(tr('Général', 'Master'), s.master, (v) => s.set('master', v)),
          SliderRow(tr('Musique', 'Music'), s.music, (v) => s.set('music', v)),
          SliderRow(tr('Effets', 'Effects'), s.sfx, (v) {
            s.set('sfx', v);
            audio.play('select');
          }),
          if (!Native.pc)
            Toggle(tr('Vibrations', 'Vibration'), s.vibration, (v) {
              s.set('vibration', v);
              if (v) audio.buzz(2);
            }),
        ],
        [
          Section(tr('LANGUE', 'LANGUAGE')),
          Choice(const {'fr': 'Français', 'en': 'English'}, s.lang, (v) {
            s.set('lang', v);
            app.touchProfile();
          }),
          Section(tr('TEXTE', 'TEXT SIZE')),
          Choice({.9: 'A−', 1.0: 'A', 1.15: 'A+', 1.3: 'A++'}, s.textScale, (v) => s.set('textScale', v)),
          Section(tr('TRI DE LA MAIN', 'HAND SORTING')),
          Choice({'value': tr('Valeur', 'Value'), 'color': tr('Couleur', 'Color'), 'none': tr('Aucun', 'None')}, s.sort, (v) => s.set('sort', v)),
          const SizedBox(height: 10),
          Toggle(tr('Motifs pour daltoniens', 'Color-blind patterns'), s.colorBlind, b('colorBlind')),
          Toggle(tr('Montrer les cartes jouables', 'Highlight playable cards'), s.assist, b('assist')),
          Toggle(tr('Confirmer l’échange de mains', 'Confirm hand swaps'), s.confirmSwap, b('confirmSwap')),
          if (Native.pc) ...[Section(tr('CLAVIER', 'KEYBOARD')), const KeysPanel()],
        ],
        [
          const SizedBox(height: 8),
          Toggle(tr('Statistiques publiques', 'Public stats'), s.profilePublic, _pv('profilePublic')),
          Toggle(tr('Statut en ligne visible', 'Show online status'), s.showOnline, _pv('showOnline')),
          Toggle(tr('Recevoir des demandes d’ami', 'Allow friend requests'), s.allowRequests, _pv('allowRequests')),
          Toggle(tr('Recevoir des invitations', 'Allow invitations'), s.allowInvites, _pv('allowInvites')),
          Toggle(tr('Recevoir des messages', 'Allow messages'), s.allowMessages, _pv('allowMessages')),
          Toggle('Notifications', s.notifications, (v) async {
            if (v && !await Native.askNotifications()) {
              toast(kIsWeb ? tr('Autorise les notifications pour ce site.', 'Allow notifications for this site.') : tr('Autorise les notifications dans Android.', 'Allow notifications in Android.'));
            }
            s.set('notifications', v);
            unawaited(app.cloud.push.register());
          }),
          if (s.notifications)
            Toggle(tr('Parties publiques de mes amis', 'Friends’ public games'), s.notifyPublic, (v) {
              s.set('notifyPublic', v);
              unawaited(app.cloud.push.register());
            }),
          if (Native.desktop)
            Toggle(tr('Rester dans la zone de notification', 'Keep running in the tray'), s.background, (v) {
              s.set('background', v);
              Native.background(v);
            }),
          const SizedBox(height: 12),
          Btn(tr('Compte et données', 'Account and data'), () => go(context, const AccountScreen()), icon: Icons.person_rounded, color: C.panel2),
          const SizedBox(height: 8),
          Btn(tr('Confidentialité', 'Privacy policy'), () => go(context, const PrivacyScreen()), icon: Icons.shield_rounded, color: C.panel2),
        ],
        [const SizedBox(height: 8), const VersionPanel()],
      ];
      return Screen(
        title: tr('Réglages', 'Settings'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (final (i, (icon, t)) in [
                  (Icons.auto_awesome_rounded, tr('Image', 'Video')),
                  (Icons.volume_up_rounded, 'Audio'),
                  (Icons.touch_app_rounded, tr('Jeu', 'Game')),
                  (Icons.lock_rounded, tr('Privé', 'Privacy')),
                  (Icons.info_rounded, tr('Version', 'Version')),
                ].indexed)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                      child: Panel(
                        cut: 11,
                        pad: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                        color: i == _tab ? C.blue : C.panel,
                        onTap: () => setState(() => _tab = i),
                        child: Column(
                          children: [
                            Icon(icon, size: 23, color: i == _tab ? C.white : C.grey),
                            const SizedBox(height: 3),
                            FittedBox(
                              child: Text(t, style: body(12, color: i == _tab ? C.white : C.grey)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            ...tabs[_tab],
          ],
        ),
      );
    },
  );

  void Function(bool) _pv(String k) => (v) {
    app.settings.set(k, v);
    app.touchProfile();
    unawaited(app.cloud.push.register());
  };
}

/// iPhone et iPad : ajout à l'écran d'accueil, en trois gestes.
Future<void> iosInstall(BuildContext context) => popup<void>(context, (x) {
  Widget step(int n, IconData i, String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Panel(
      cut: 12,
      pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Text('$n', style: display(24, color: C.gold)),
          const SizedBox(width: 14),
          Icon(i, color: C.blue, size: 28),
          const SizedBox(width: 12),
          Expanded(child: Text(t, style: body(16))),
        ],
      ),
    ),
  );
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(child: LogoView(width: 150)),
      const SizedBox(height: 14),
      Text(tr('Sur l’écran d’accueil', 'On your home screen'), textAlign: TextAlign.center, style: display(22)),
      const SizedBox(height: 16),
      step(1, Icons.ios_share_rounded, tr('Partager', 'Share')),
      step(2, Icons.add_box_outlined, tr('Sur l’écran d’accueil', 'Add to Home Screen')),
      step(3, Icons.check_circle_rounded, tr('Ajouter', 'Add')),
      const SizedBox(height: 6),
      Btn('OK', () => Navigator.pop(x), color: C.blue, size: 16),
    ],
  );
});

/// Version installée, recherche et installation d'une mise à jour.
class VersionPanel extends StatelessWidget {
  const VersionPanel({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: updater,
    builder: (context, _) {
      final u = updater, busy = u.step == UpdateStep.checking;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact) ...[
            Center(child: LogoView(width: 210)),
            const SizedBox(height: 6),
            Text(
              '${Brand.name} ${app.version} (${app.build})',
              textAlign: TextAlign.center,
              style: body(15, color: C.grey),
            ),
            const SizedBox(height: 18),
          ],
          switch (u.step) {
            UpdateStep.downloading => Panel(
              child: Column(
                children: [
                  Text('${tr('Téléchargement', 'Downloading')} ${(u.progress * 100).round()} %', style: display(18)),
                  const SizedBox(height: 10),
                  Bar(u.progress, height: 12),
                ],
              ),
            ),
            UpdateStep.available || UpdateStep.ready => Panel(
              border: C.gold,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Version ${u.latest}', style: display(22, color: C.gold)),
                  if (u.notes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 180),
                        child: SingleChildScrollView(
                          child: Text(
                            u.notes.replaceAll(RegExp('[#*`]'), '').trim(),
                            style: body(14.5, color: C.grey, w: FontWeight.w400),
                          ),
                        ),
                      ),
                    ),
                  Btn(
                    u.step == UpdateStep.ready ? tr('INSTALLER', 'INSTALL') : tr('METTRE À JOUR', 'UPDATE'),
                    u.step == UpdateStep.ready ? u.install : u.download,
                    icon: Icons.download_rounded,
                    color: C.gold,
                  ),
                ],
              ),
            ),
            _ => Btn(
              u.step == UpdateStep.upToDate ? tr('À jour', 'Up to date') : tr('Rechercher une mise à jour', 'Check for updates'),
              busy ? null : u.check,
              busy: busy,
              icon: u.step == UpdateStep.upToDate ? Icons.check_circle_rounded : Icons.refresh_rounded,
              color: C.panel2,
            ),
          },
          if (u.step == UpdateStep.failed) ...[
            const SizedBox(height: 10),
            Text(
              switch (u.error) {
                'integrity' => tr('Fichier refusé : empreinte ou signature incorrecte.', 'File rejected: wrong checksum or signature.'),
                'network' => errText('network'),
                _ => tr('Échec de la mise à jour automatique.', 'Automatic update failed.'),
              },
              textAlign: TextAlign.center,
              style: body(14.5, color: C.red),
            ),
            const SizedBox(height: 8),
            Btn(tr('Télécharger à la main', 'Download manually'), () => Native.openUrl(u.page), icon: Icons.open_in_new_rounded, color: C.panel2),
          ],
          if (!compact) ...[
            if (Native.iosBrowser) ...[const SizedBox(height: 8), Btn(tr('Application iPhone', 'iPhone app'), () => iosInstall(context), icon: Icons.add_to_home_screen_rounded, color: C.panel2)],
            if (kIsWeb && !Native.desktop && (Native.pc || defaultTargetPlatform == TargetPlatform.android)) ...[
              const SizedBox(height: 8),
              Btn(
                Native.pc ? tr('Application Windows', 'Windows app') : tr('Application Android', 'Android app'),
                () => Native.openUrl('${u.page}/download/CARD_CHAOS-${Native.pc ? 'Setup.exe' : 'release.apk'}'),
                icon: Icons.download_rounded,
                color: C.panel2,
              ),
            ],
            const SizedBox(height: 8),
            Btn(tr('Règles', 'Rules'), () => go(context, const RulesScreen()), icon: Icons.menu_book_rounded, color: C.panel2),
            const SizedBox(height: 8),
            Btn(
              tr('Licences', 'Licenses'),
              () => showLicensePage(context: context, applicationName: Brand.name, applicationVersion: app.version),
              icon: Icons.description_rounded,
              color: C.panel2,
            ),
          ],
        ],
      );
    },
  );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => Screen(
    title: tr('Confidentialité', 'Privacy'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (t, d) in [
          (
            tr('Sans compte', 'Without an account'),
            tr('Profil, réglages et parties hors ligne restent sur cet appareil. Rien n’est envoyé.', 'Profile, settings and offline games stay on this device. Nothing is sent.'),
          ),
          (
            tr('Avec un compte', 'With an account'),
            tr(
              'Sont enregistrés sur Firebase (Google, Europe) : pseudo, identifiant de joueur, avatar, niveau, classement, progression, amis, blocages, messages privés, signalements. L’adresse e-mail sert seulement à la connexion et n’est jamais montrée. Le mot de passe est géré par Firebase, le jeu ne le conserve pas.',
              'Stored on Firebase (Google, Europe): name, player ID, avatar, level, rating, progress, friends, blocks, private messages, reports. Your email is used only to sign in and is never shown. Passwords are handled by Firebase; the game does not keep them.',
            ),
          ),
          (
            tr('Visible par les autres', 'Visible to others'),
            tr(
              'Pseudo, identifiant, avatar, niveau et classement. Les statistiques et le statut en ligne se masquent dans les réglages.',
              'Name, ID, avatar, level and rating. Stats and online status can be hidden in settings.',
            ),
          ),
          if (!kIsWeb) (tr('Wi-Fi local', 'Local Wi-Fi'), tr('La partie passe directement d’un téléphone à l’autre, sans Internet.', 'The game goes straight from phone to phone, without Internet.')),
          if (!kIsWeb) (tr('Caméra', 'Camera'), tr('Utilisée uniquement pour scanner le QR code d’un salon. Aucune image n’est gardée.', 'Used only to scan a room QR code. No image is kept.')),
          (
            tr('Erreurs', 'Errors'),
            tr('Si tu es connecté, un plantage envoie le message technique et la version du jeu.', 'When signed in, a crash sends the technical message and the game version.'),
          ),
          (
            tr('Tes droits', 'Your rights'),
            tr(
              'Export et suppression immédiate du compte et de ses données depuis « Compte et données ». Aucune publicité, aucun pistage.',
              'Export and immediately delete your account and its data from “Account and data”. No ads, no tracking.',
            ),
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t, style: display(17)),
                  const SizedBox(height: 5),
                  Text(
                    d,
                    style: body(14.5, color: C.grey, w: FontWeight.w400),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

/// Copie avec retour visuel.
void copy(String text) {
  unawaited(Clipboard.setData(ClipboardData(text: text)));
  toast(tr('Copié', 'Copied'));
}
