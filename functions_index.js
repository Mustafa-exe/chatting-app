// Firebase Cloud Function for Push Notifications
// Place this in functions/index.js after running: firebase init functions

const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

exports.onNewMessage = onDocumentCreated('chats/{chatId}/messages/{messageId}', async (event) => {
  try {
    const message = event.data.data();
    const chatId = event.params.chatId;

    // Get chat to find recipient
    const chatDoc = await getFirestore().doc(`chats/${chatId}`).get();
    if (!chatDoc.exists) {
      console.log('Chat not found');
      return;
    }

    const chat = chatDoc.data();
    const recipientUid = chat.participants.find(uid => uid !== message.senderId);

    if (!recipientUid) {
      console.log('Recipient not found');
      return;
    }

    // Get recipient data
    const recipientDoc = await getFirestore().doc(`users/${recipientUid}`).get();
    if (!recipientDoc.exists) {
      console.log('Recipient user not found');
      return;
    }

    const recipient = recipientDoc.data();

    // Don't send notification if recipient is online
    if (recipient.isOnline) {
      console.log('Recipient is online, skipping notification');
      return;
    }

    // Don't send if no FCM token
    if (!recipient.fcmToken) {
      console.log('No FCM token for recipient');
      return;
    }

    // Get sender name
    const senderDoc = await getFirestore().doc(`users/${message.senderId}`).get();
    const senderName = senderDoc.exists ? senderDoc.data().displayName : 'Someone';

    // Build notification body
    let body;
    if (message.type === 'image') {
      body = '📷 Photo';
    } else {
      body = message.content.length > 100 
        ? message.content.substring(0, 100) + '...'
        : message.content;
    }

    // Send FCM notification
    const notificationMessage = {
      token: recipient.fcmToken,
      notification: {
        title: senderName,
        body: body,
      },
      data: {
        chatId: chatId,
        senderId: message.senderId,
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
      },
      android: {
        priority: 'high',
        notification: {
          channelId: 'messages',
          sound: 'default',
        },
      },
      apns: {
        payload: {
          aps: {
            sound: 'default',
            badge: 1,
            contentAvailable: true,
          },
        },
      },
    };

    try {
      await getMessaging().send(notificationMessage);
      console.log('Notification sent successfully');
    } catch (sendError) {
      console.error('Error sending notification:', sendError);
      
      // If token is invalid, remove it from Firestore
      if (sendError.code === 'messaging/registration-token-not-registered' ||
          sendError.code === 'messaging/invalid-registration-token') {
        await getFirestore().doc(`users/${recipientUid}`).update({ 
          fcmToken: '' 
        });
        console.log('Removed invalid FCM token');
      }
    }
  } catch (error) {
    console.error('Error in onNewMessage function:', error);
  }
});

// Optional: Function to clean up old messages (run daily)
exports.cleanupOldMessages = require('firebase-functions').pubsub
  .schedule('every 24 hours')
  .onRun(async (context) => {
    const firestore = getFirestore();
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    try {
      // This is a simplified version - in production, you'd need batch processing
      console.log('Cleanup function triggered');
      // Add your cleanup logic here
    } catch (error) {
      console.error('Error in cleanup function:', error);
    }
  });
