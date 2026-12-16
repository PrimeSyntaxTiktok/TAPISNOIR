/// Compte facultatif : Google, invité, e-mail, pseudo unique, export, suppression.
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app.dart';
import '../core/cloud.dart';
import '../core/native.dart';
import '../core/session.dart';
import '../ui/art.dart';
import '../ui/labels.dart';
import '../ui/widgets.dart';
import 'settings.dart';

String cloudText() => switch (app.cloud.state) {
  CloudState.signedOut => tr('Joue en ligne avec tes amis et garde ta progression.', 'Play online with friends and keep your progress.'),
  CloudState.connecting => tr('Connexion…', 'Connecting…'),
  CloudState.needName => tr('Choisis ton pseudo en ligne.', 'Choose your online name.'),
  CloudState.offline => errText('network'),
  CloudState.unavailable => app.cloud.lastError == 'denied' ? tr('Le jeu en ligne n’est pas encore ouvert.', 'Online play isn’t open yet.') : errText(app.cloud.lastError ?? 'network'),
  CloudState.banned => tr('Accès en ligne suspendu.', 'Online access suspended.'),
  CloudState.ready => tr('Connecté', 'Connected'),
};

/// Demande un pseudo unique. Vrai si le pseudo est réservé.
Future<bool> askName(BuildContext context) async {
  final ctrl = TextEditingController(text: app.cloud.cloudName.isEmpty ? app.profile.name : app.cloud.cloudName);
  String? err;
  var busy = false;
  final r = await popup<bool>(
    context,
    (x) => StatefulBuilder(
      builder: (x, set) {
        Future<void> save() async {
          set(() => busy = true);
          final e = await app.cloud.claimName(ctrl.text.trim());
          if (!x.mounted) return;
          if (e == null) return Navigator.pop(x, true);
          set(() {
            busy = false;
            err = errText(e);
          });
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('Pseudo en ligne', 'Online name'), style: display(23)),
            const SizedBox(height: 16),
            Field(ctrl, tr('Pseudo', 'Name'), max: 16, error: err, icon: Icons.person_rounded, onSubmit: (_) => save()),
            const SizedBox(height: 14),
            Btn(tr('VALIDER', 'CONFIRM'), save, busy: busy),
          ],
        );
      },
    ),
  );
  return r ?? false;
}

/// Connexion Google, ou sauvegarde du compte invité. Vrai si le joueur est connecté.
Future<bool> googleFlow(BuildContext context) async {
  var ok = await app.cloud.googleSignIn();
  if (!context.mounted) return false;
  if (!ok && app.cloud.lastError == 'GOOGLE_TAKEN') {
    final yes = await confirm(
      context,
      tr('Passer sur ce compte Google ?', 'Switch to this Google account?'),
      tr('Continuer', 'Continue'),
      color: C.blue,
      text: tr('Il existe déjà. La meilleure progression est gardée, les amis du compte invité sont perdus.', 'It already exists. The best progress is kept, the guest account’s friends are lost.'),
    );
    if (!yes) return false;
    ok = await app.cloud.switchToGoogle();
  }
  final e = app.cloud.lastError;
  if (!ok && e != 'cancelled') toast(errText(e ?? 'network'), color: C.red);
  return ok;
}

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  Future<void> _guest() async {
    final ok = await app.cloud.guestSignIn();
    if (!mounted) return;
    if (!ok) return toast(errText(app.cloud.lastError ?? 'network'), color: C.red);
    await _name();
  }

  Future<void> _google() async {
    final link = app.cloud.signedIn;
    if (!await googleFlow(context) || !mounted) return;
    if (link && app.cloud.online) return toast(tr('Compte sauvegardé', 'Account secured'), color: C.green);
    await _name();
  }

  Future<void> _name() async {
    if (app.cloud.state != CloudState.needName) return _done();
    // Le pseudo du profil est pris s'il est libre, sinon on le demande.
    final e = await app.cloud.claimName(app.profile.name);
    if (!mounted) return;
    if (e == null || await askName(context)) _done();
  }

  void _done() {
    if (mounted && app.cloud.online) {
      toast(tr('Connecté', 'Connected'), color: C.green);
      Navigator.pop(context, true);
    }
  }

  Future<void> _login() async {
    final ok = await go<bool>(context, const LoginScreen());
    if (ok == true && mounted) await _name();
  }

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      tr('Supprimer ton compte ?', 'Delete your account?'),
      tr('Supprimer', 'Delete'),
      text: tr('Pseudo, amis, messages et classements seront effacés définitivement.', 'Name, friends, messages and rankings will be erased for good.'),
    );
    if (!ok) return;
    final e = await app.cloud.deleteAccount();
    toast(e == null ? tr('Compte supprimé', 'Account deleted') : errText(e), color: e == null ? C.panel2 : C.red);
  }

  Future<void> _erase() async {
    final ok = await confirm(
      context,
      tr('Effacer les données de cet appareil ?', 'Erase this device’s data?'),
      tr('Effacer', 'Erase'),
      text: tr('Progression, objets et réglages locaux.', 'Local progress, items and settings.'),
    );
    if (!ok || !mounted) return;
    if (app.cloud.signedIn) app.cloud.signOut();
    final nav = Navigator.of(context);
    await app.eraseAll();
    nav.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: tr('Compte', 'Account'),
    maxWidth: 520,
    child: ListenableBuilder(
      listenable: Listenable.merge([app, app.cloud]),
      builder: (context, _) {
        final c = app.cloud, p = app.profile;
        Widget gap([double h = 9]) => SizedBox(height: h);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            gap(6),
            Center(child: AvatarView(p.equipped['avatar']!, frame: p.equipped['frame']!, size: 92)),
            gap(),
            Text(c.cloudName.isEmpty ? p.name : c.cloudName, textAlign: TextAlign.center, style: display(26)),
            if (c.pid.isNotEmpty)
              Tap(
                onTap: () => copy(c.pid),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    c.pid,
                    textAlign: TextAlign.center,
                    style: body(15, color: C.grey),
                  ),
                ),
              ),
            gap(4),
            Text(
              c.online ? (c.guest ? tr('Compte invité', 'Guest account') : c.email ?? '') : cloudText(),
              textAlign: TextAlign.center,
              style: body(15, color: c.online ? C.green : C.grey),
            ),
            gap(18),
            if (!c.signedIn) ...[
              Btn(tr('CONTINUER AVEC GOOGLE', 'CONTINUE WITH GOOGLE'), _google, busy: c.state == CloudState.connecting, paint: googleMark, color: C.white, size: 20, height: 60),
              gap(),
              Btn(tr('JOUER EN INVITÉ', 'PLAY AS GUEST'), c.state == CloudState.connecting ? null : _guest, size: 20, height: 60),
              gap(),
              Btn(tr('E-MAIL', 'EMAIL'), c.state == CloudState.connecting ? null : _login, icon: Icons.mail_rounded, color: C.panel2, size: 20, height: 60),
            ] else ...[
              if (c.state == CloudState.needName) ...[Btn(tr('CHOISIR MON PSEUDO', 'CHOOSE MY NAME'), _name), gap()],
              if (c.state == CloudState.offline || c.state == CloudState.unavailable) ...[Btn(tr('RÉESSAYER', 'RETRY'), () => unawaited(c.retry())), gap()],
              if (c.online) ...[
                if (c.guest) ...[Btn(tr('SAUVEGARDER AVEC GOOGLE', 'SECURE WITH GOOGLE'), session != null ? null : _google, paint: googleMark, color: C.white), gap()],
                if (c.guest) ...[
                  Btn(tr('SAUVEGARDER AVEC UN E-MAIL', 'SECURE WITH AN EMAIL'), session != null ? null : () => go(context, const LoginScreen(signUp: true)), icon: Icons.mail_rounded, color: C.violet),
                  gap(),
                ],
                Btn(tr('Changer de pseudo', 'Change name'), () => askName(context), color: C.panel2, icon: Icons.edit_rounded),
                gap(),
              ],
              Btn(
                tr('Se déconnecter', 'Sign out'),
                session != null
                    ? null
                    : () async {
                        if (c.guest &&
                            !await confirm(
                              context,
                              tr('Quitter le compte invité ?', 'Leave the guest account?'),
                              tr('Se déconnecter', 'Sign out'),
                              text: tr('Sans Google ni e-mail, tu ne pourras plus y revenir.', 'Without Google or an email you can’t get back in.'),
                            )) {
                          return;
                        }
                        c.signOut();
                      },
                color: C.panel2,
                icon: Icons.logout_rounded,
              ),
              gap(),
              Btn(tr('Supprimer mon compte', 'Delete my account'), session != null ? null : _delete, color: C.red, icon: Icons.delete_forever_rounded),
              gap(),
            ],
            Section(tr('DONNÉES', 'DATA')),
            Btn(
              tr('Exporter mes données', 'Export my data'),
              () => Native.pc ? copy(c.exportData()) : SharePlus.instance.share(ShareParams(text: c.exportData(), subject: Brand.name)),
              color: C.panel2,
              icon: Icons.ios_share_rounded,
            ),
            gap(),
            Btn(tr('Effacer les données de l’appareil', 'Erase device data'), session != null ? null : _erase, color: C.panel2, icon: Icons.phonelink_erase_rounded),
          ],
        );
      },
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.signUp = false});
  final bool signUp;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late bool _up = widget.signUp;
  final _mail = TextEditingController(), _pass = TextEditingController();
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _mail.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _google() async {
    if (await googleFlow(context) && mounted) Navigator.pop(context, true);
  }

  Future<void> _go() async {
    final m = _mail.text.trim(), p = _pass.text;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(m)) return setState(() => _err = errText('INVALID_EMAIL'));
    if (p.length < 8 && _up) return setState(() => _err = errText('WEAK_PASSWORD'));
    setState(() {
      _busy = true;
      _err = null;
    });
    final ok = _up ? await app.cloud.signUp(m, p) : await app.cloud.signIn(m, p);
    if (!mounted) return;
    if (ok) return Navigator.pop(context, true);
    setState(() {
      _busy = false;
      _err = errText(app.cloud.lastError ?? 'network');
    });
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: _up ? tr('Inscription', 'Sign up') : tr('Connexion', 'Sign in'),
    maxWidth: 460,
    child: AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Btn(tr('CONTINUER AVEC GOOGLE', 'CONTINUE WITH GOOGLE'), _busy ? null : _google, paint: googleMark, color: C.white, size: 20, height: 60),
          const SizedBox(height: 24),
          if (!widget.signUp) ...[
            Choice({false: tr('Connexion', 'Sign in'), true: tr('Inscription', 'Sign up')}, _up, (v) => setState(() => _up = v), height: 46),
            const SizedBox(height: 16),
          ],
          Field(_mail, 'E-mail', icon: Icons.mail_rounded, type: TextInputType.emailAddress, max: 120),
          const SizedBox(height: 10),
          Field(_pass, tr('Mot de passe', 'Password'), icon: Icons.lock_rounded, secret: true, max: 100, error: _err, onSubmit: (_) => _go()),
          const SizedBox(height: 16),
          Btn(_up ? tr('CRÉER LE COMPTE', 'CREATE ACCOUNT') : tr('SE CONNECTER', 'SIGN IN'), _go, busy: _busy, size: 20, height: 60),
          if (!_up) ...[const SizedBox(height: 10), Btn(tr('Mot de passe oublié', 'Forgot password'), () => go(context, ResetScreen(_mail.text.trim())), color: C.panel2, size: 16, height: 48)],
        ],
      ),
    ),
  );
}

class ResetScreen extends StatefulWidget {
  const ResetScreen(this.mail, {super.key});
  final String mail;
  @override
  State<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends State<ResetScreen> {
  late final _mail = TextEditingController(text: widget.mail);
  bool _busy = false, _sent = false;
  String? _err;

  @override
  void dispose() {
    _mail.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    setState(() => _busy = true);
    final e = await app.cloud.resetPassword(_mail.text.trim());
    if (!mounted) return;
    setState(() {
      _busy = false;
      _sent = e == null;
      _err = e == null ? null : errText(e);
    });
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: tr('Mot de passe oublié', 'Forgot password'),
    maxWidth: 460,
    child: _sent
        ? Empty(Icons.mark_email_read_rounded, tr('Si un compte existe, un lien vient d’être envoyé.', 'If an account exists, a link has been sent.'))
        : Column(
            children: [
              const SizedBox(height: 8),
              Field(_mail, 'E-mail', icon: Icons.mail_rounded, type: TextInputType.emailAddress, max: 120, error: _err, onSubmit: (_) => _go()),
              const SizedBox(height: 16),
              Btn(tr('ENVOYER LE LIEN', 'SEND LINK'), _go, busy: _busy),
            ],
          ),
  );
}
