/* Pont entre Tapis Noir et le navigateur, ou l'application Windows (window.chaosDesktop). */
(function () {
  'use strict';
  var desk = window.chaosDesktop, auth = null;

  window.addEventListener('flutter-first-frame', function () {
    var l = document.getElementById('load');
    l.className = 'off';
    setTimeout(function () { l.remove(); }, 400);
  });
  // Le clic droit montre le détail d'une carte, pas le menu du navigateur.
  window.addEventListener('contextmenu', function (e) { if (!/^(INPUT|TEXTAREA)$/.test(e.target.tagName)) e.preventDefault(); });

  /* PC : souris ou pavé tactile. Les téléphones et tablettes gardent l'affichage de l'application,
     même quand leur navigateur demande la « version pour ordinateur ». */
  var ua = navigator.userAgent;
  var touch = /Android|iPhone|iPad|iPod|Mobile/i.test(ua) || (/Macintosh/.test(ua) && navigator.maxTouchPoints > 1) || matchMedia('(pointer: coarse)').matches;
  /* iPhone et iPad dans le navigateur, pas encore ajoutés à l'écran d'accueil. */
  var apple = /iPhone|iPad|iPod/.test(ua) || (/Macintosh/.test(ua) && navigator.maxTouchPoints > 1);
  var standalone = navigator.standalone === true || matchMedia('(display-mode: standalone)').matches || matchMedia('(display-mode: fullscreen)').matches;

  function google(lang) {
    if (desk) return desk.google(lang);
    if (!window.firebase || !firebase.auth) return Promise.reject(new Error('network'));
    // Instance nommée et session courte : les autres sites de cette adresse restent connectés.
    if (!auth) {
      auth = firebase.initializeApp({
        apiKey: 'AIzaSyD39GIbGoaZepVfNB1Qj33VLus_x-hR5Jg',
        authDomain: 'budget-master-pro-27c23.firebaseapp.com',
        projectId: 'budget-master-pro-27c23',
        appId: '1:625395489880:web:14d8a071d7573d93dafe2d'
      }, 'CARDCHAOS').auth();
      auth.setPersistence(firebase.auth.Auth.Persistence.NONE);
    }
    auth.languageCode = lang;
    var p = new firebase.auth.GoogleAuthProvider();
    p.setCustomParameters({ prompt: 'select_account' });
    return auth.signInWithPopup(p).then(function (r) {
      auth.signOut();
      if (!r.credential || !r.credential.idToken) throw new Error('INVALID_IDP_RESPONSE');
      return r.credential.idToken;
    }, function (e) {
      var c = String(e && e.code);
      throw new Error(/popup-closed|cancelled-popup/.test(c) ? 'cancelled' : /popup-blocked/.test(c) ? 'popup' : /network/.test(c) ? 'network' : 'INVALID_IDP_RESPONSE');
    });
  }

  function script(src) {
    return new Promise(function (ok, ko) {
      if (document.querySelector('script[src="' + src + '"]')) return ok();
      var s = document.createElement('script');
      s.src = src;
      s.onload = ok;
      s.onerror = ko;
      document.head.appendChild(s);
    });
  }

  /* Jeton de notification du navigateur (Firebase Cloud Messaging), ou chaîne vide. */
  function pushToken(vapid) {
    if (desk || !vapid || !window.firebase || !('serviceWorker' in navigator) || !('PushManager' in window) || !('Notification' in window) || Notification.permission !== 'granted') return Promise.resolve('');
    return script('vendor/firebase-messaging-compat.js').then(function () {
      var app = firebase.apps.filter(function (a) { return a.name === 'PUSH'; })[0] || firebase.initializeApp({
        apiKey: 'AIzaSyD39GIbGoaZepVfNB1Qj33VLus_x-hR5Jg',
        projectId: 'budget-master-pro-27c23',
        messagingSenderId: '625395489880',
        appId: '1:625395489880:web:14d8a071d7573d93dafe2d'
      }, 'PUSH');
      // Portée à part : le service worker de Flutter garde la racine.
      return navigator.serviceWorker.register('firebase-messaging-sw.js', { scope: './push/' }).then(function (reg) {
        return app.messaging().getToken({ vapidKey: vapid, serviceWorkerRegistration: reg });
      });
    }).then(function (t) { return t || ''; }, function () { return ''; });
  }

  window.chaos = {
    pc: !!desk || !touch,
    iosBrowser: !desk && apple && !standalone,
    pushToken: pushToken,
    /* Application Windows : rester dans la zone de notification à la fermeture, et démarrer avec Windows. */
    background: function (on) { if (desk && desk.background) desk.background(!!on); },
    desktop: !!desk,
    ogg: !!new Audio().canPlayType('audio/ogg; codecs="vorbis"'),
    /* Réponse : « +jeton » ou « -code d'erreur ». */
    google: function (lang) {
      return google(lang).then(function (t) { return '+' + t; }, function (e) {
        var m = /(cancelled|popup|network|INVALID_IDP_RESPONSE)/.exec(String(e && e.message));
        return '-' + (m ? m[1] : 'INVALID_IDP_RESPONSE');
      });
    },
    /* Lien d'invitation : lu une fois, puis retiré de l'adresse. */
    takeLink: function () {
      var c = new URLSearchParams(location.search).get('code') || '';
      if (c && !desk) history.replaceState(history.state, '', location.pathname);
      return c;
    },
    version: function () { return fetch('version.json', { cache: 'no-cache' }).then(function (r) { return r.text(); }); },
    open: function (url) { if (desk) desk.open(url); else window.open(url, '_blank', 'noopener'); },
    askNotify: function () {
      if (!('Notification' in window)) return Promise.resolve(false);
      return Promise.resolve(Notification.requestPermission()).then(function (r) { return r === 'granted'; });
    },
    notify: function (title, body) {
      if (!('Notification' in window) || Notification.permission !== 'granted' || !document.hidden) return;
      try {
        var n = new Notification(title, { body: body, icon: 'icone-192.png' });
        n.onclick = function () { if (desk && desk.show) desk.show(); else window.focus(); n.close(); };
      } catch (e) { /* Chrome Android : réservé aux applications */ }
    },
    /* Mises à jour de l'application Windows. */
    onUpdate: function (f) { if (desk) desk.onUpdate(function (s) { f(JSON.stringify(s)); }); },
    check: function () { if (desk) desk.check(); },
    install: function () { if (desk) desk.install(); else location.reload(); },
    fullscreen: function () {
      if (desk) desk.fullscreen();
      else if (document.fullscreenElement) document.exitFullscreen();
      else document.documentElement.requestFullscreen().catch(function () {});
    }
  };
})();
