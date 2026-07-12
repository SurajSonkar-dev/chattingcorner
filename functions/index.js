const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

// Jab bhi koi naya message add ho, receiver ko notification bhejo.
exports.sendChatNotification = functions.firestore
  .document("chats/{chatId}/messages/{messageId}")
  .onCreate(async (snap, context) => {
    const message = snap.data();
    const chatId = context.params.chatId;

    // chatId = "uid1_uid2" -> dono uid nikaalo
    const uids = chatId.split("_");
    const receiverUid = uids.find((u) => u !== message.senderId);
    if (!receiverUid) return null;

    // Sender ka naam
    const senderDoc = await admin.firestore()
      .collection("users").doc(message.senderId).get();
    const senderName = senderDoc.data()?.name || "New message";

    // Receiver ka FCM token
    const receiverDoc = await admin.firestore()
      .collection("users").doc(receiverUid).get();
    const token = receiverDoc.data()?.fcmToken;
    if (!token) return null;

    // Notification bhejo
    return admin.messaging().send({
      token: token,
      notification: {
        title: senderName,
        body: message.type === "text" ? message.text : "📎 Media",
      },
      android: { priority: "high" },
    });
  });
