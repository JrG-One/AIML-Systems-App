const {onDocumentCreated} = require("firebase-functions/v2/firestore");
const {setGlobalOptions} = require("firebase-functions/v2");
const admin = require("firebase-admin");

admin.initializeApp();

// Ensure the same region is used across your project
setGlobalOptions({region: "asia-south2"});

exports.sendpushnotification = onDocumentCreated(
    "aimlsystems_notifications/{notificationId}",
    async (event) => {
      const data = event.data.data();
      if (!data) return null;

      const payload = {
        notification: {
          title: data.title,
          body: data.body,
        },
        data: {
          click_action: "FLUTTER_NOTIFICATION_CLICK",
          message_type: "announcement",
        },
      };

      // Sends to everyone subscribed to "aimlsystems_announcements"
      return admin.messaging()
          .sendToTopic("aimlsystems_announcements", payload);
    },
);
