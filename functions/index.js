const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendMessageNotification = functions.firestore
  .document("chat_rooms/{roomId}/messages/{messageId}")
  .onCreate(async (snap, context) => {
    const message = snap.data();

    const receiverId = message.receiverId;
    const senderName = message.senderName;
    const text = message.text;

    if (!receiverId) return null;

    const userDoc = await admin
      .firestore()
      .collection("users")
      .doc(receiverId)
      .get();

    if (!userDoc.exists) return null;

    const token = userDoc.data().fcmToken;
    if (!token) return null;

    const payload = {
      notification: {
        title: senderName || "New Message",
        body: text || "You received a message",
      },
    };

    return admin.messaging().sendToDevice(token, payload);
  });
