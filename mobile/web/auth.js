/* Connexion Google de CARD CHAOS : la page s'ouvre dans le navigateur, puis rend le jeton Google au jeu
   par un lien cardchaos://auth (Android) ou au petit serveur local de l'application Windows. */
(function () {
  'use strict';
  var q = new URLSearchParams(location.search), state = q.get('state') || '', en = q.get('lang') === 'en';
  var port = /^\d{4,5}$/.test(q.get('port') || '') ? q.get('port') : '';
  var $ = function (id) { return document.getElementById(id); };
  var t = function (fr, e) { return en ? e : fr; };
  function say(text, kind) { $('msg').textContent = text; $('msg').className = kind || ''; }
  document.documentElement.lang = en ? 'en' : 'fr';
  $('label').textContent = t('CONTINUER AVEC GOOGLE', 'CONTINUE WITH GOOGLE');
  $('back').textContent = t('RETOURNER AU JEU', 'BACK TO THE GAME');
  if (!/^[a-f0-9]{32}$/.test(state)) { say(t('Ouvre cette page depuis le jeu.', 'Open this page from the game.'), 'err'); $('go').hidden = true; return; }

  // Instance nommée et session courte : les autres sites ouverts dans ce navigateur restent connectés.
  var auth = firebase.initializeApp({
    apiKey: 'AIzaSyD39GIbGoaZepVfNB1Qj33VLus_x-hR5Jg',
    authDomain: 'budget-master-pro-27c23.firebaseapp.com',
    projectId: 'budget-master-pro-27c23',
    appId: '1:625395489880:web:14d8a071d7573d93dafe2d'
  }, 'CARDCHAOS').auth();
  var ready = auth.setPersistence(firebase.auth.Auth.Persistence.SESSION).catch(function () {});

  function deliver(r) {
    var cred = r && r.credential;
    if (!cred || !cred.idToken) return fail();
    var id = encodeURIComponent(cred.idToken);
    var url = port ? 'http://127.0.0.1:' + port + '/cb?state=' + state + '&id=' + id
      : 'intent://auth?state=' + state + '&id=' + id + '#Intent;scheme=cardchaos;package=com.primesyntax.cardchaos;end';
    $('go').hidden = true;
    $('back').href = url;
    $('back').hidden = false;
    say(t('Connecté', 'Connected'), 'ok');
    auth.signOut().catch(function () {});
    location.replace(url);
  }
  function fail(e) {
    if (e && (e.code === 'auth/popup-closed-by-user' || e.code === 'auth/cancelled-popup-request')) return;
    say(t('La connexion a échoué. Réessaie.', 'Sign-in failed. Try again.'), 'err');
  }
  ready.then(function () { return auth.getRedirectResult(); }).then(function (r) { if (r && r.credential) deliver(r); }).catch(fail);
  $('go').addEventListener('click', function () {
    var provider = new firebase.auth.GoogleAuthProvider();
    provider.setCustomParameters({ prompt: 'select_account' });
    say('');
    auth.signInWithPopup(provider).then(deliver).catch(function (e) {
      if (e && (e.code === 'auth/popup-blocked' || e.code === 'auth/operation-not-supported-in-this-environment')) return auth.signInWithRedirect(provider);
      fail(e);
    });
  });
})();
