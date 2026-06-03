const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

exports.notifyNewMessage = functions.firestore
  .document('messages/{messageId}')
  .onCreate(async (snap) => {
    const data = snap.data() || {};
    const to = (data.to || '').toString().trim();
    const from = (data.from || '').toString().trim();
    const text = (data.text || '').toString().trim();
    const imageUrl = (data.imageUrl || '').toString().trim();

    if (!to || !from) {
      return null;
    }

    const tokenSnap = await admin
      .firestore()
      .collection('user_tokens')
      .where('email', '==', to)
      .limit(1)
      .get();

    if (tokenSnap.empty) {
      return null;
    }

    const token = tokenSnap.docs[0].get('fcmToken');
    if (!token) {
      return null;
    }

    const body = text || (imageUrl ? 'Te envió una imagen' : 'Tienes un mensaje nuevo');

    await admin.messaging().send({
      token,
      notification: {
        title: 'Find Pet',
        body: `${from}: ${body}`,
      },
      data: {
        type: 'chat',
        from,
        to,
      },
      android: {
        priority: 'high',
        notification: {
          channelId: 'find_pet_messages',
        },
      },
    });

    return null;
  });
