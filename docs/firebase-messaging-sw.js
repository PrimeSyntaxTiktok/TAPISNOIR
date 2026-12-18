/* Notifications de Tapis Noir quand l'onglet est fermé : affichées par le navigateur. */
importScripts('vendor/firebase-app-compat.js', 'vendor/firebase-messaging-compat.js');
firebase.initializeApp({
  apiKey: 'AIzaSyD39GIbGoaZepVfNB1Qj33VLus_x-hR5Jg',
  projectId: 'budget-master-pro-27c23',
  messagingSenderId: '625395489880',
  appId: '1:625395489880:web:14d8a071d7573d93dafe2d'
});
firebase.messaging();
