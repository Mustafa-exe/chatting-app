importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyDxPQIfa_8eGhyoJFKX76xGSUNu9AbKC8I",
  authDomain: "chattingapp-fbb0e.firebaseapp.com",
  projectId: "chattingapp-fbb0e",
  storageBucket: "chattingapp-fbb0e.firebasestorage.app",
  messagingSenderId: "250546914916",
  appId: "1:250546914916:web:d1448ab6c814a7dc42c171"
});

const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage((payload) => {
  console.log('Received background message ', payload);
  
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/icons/Icon-192.png'
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
