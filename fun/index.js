const { onRequest } = require("firebase-functions/v2/https");
const {
  onDocumentCreated,
  onDocumentUpdated,
  onDocumentWritten,
} = require("firebase-functions/v2/firestore");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const { defineSecret } = require("firebase-functions/params");
const crypto = require("crypto");
const cors = require("cors")({ origin: true });
function hashPassword(password) {
  return crypto
    .createHash("sha256")
    .update(password)
    .digest("hex");
}
const admin = require("firebase-admin");

admin.initializeApp();

const {
  messagePreview,
  shouldSendInboxPush,
  buildFcmMessage,
  localizedField,
  verificationNotification,
  isInvalidFcmTokenError,
} = require("./notification_message");

async function sendPushToUser(userId, item) {
  const userRef = admin.firestore().collection("users").doc(userId);
  const userDoc = await userRef.get();

  if (!userDoc.exists) {
    console.log("user not found", userId);
    return false;
  }

  const userData = userDoc.data() || {};
  const token = userData.fcmToken;

  if (!token) {
    console.log("no token", userId);
    return false;
  }

  try {
    await admin.messaging().send(
      buildFcmMessage({
        token,
        title: localizedField(userData, item, "title"),
        body: localizedField(userData, item, "body"),
        data: {
          type: item.type,
          otherUserId: item.otherUserId,
          chatId: item.chatId,
          offerId: item.offerId,
        },
      }),
    );
    return true;
  } catch (error) {
    console.error(error);
    if (isInvalidFcmTokenError(error)) {
      await userRef.set(
        { fcmToken: admin.firestore.FieldValue.delete() },
        { merge: true },
      );
    }
    return false;
  }
}

const INFOBIP_API_KEY =
  defineSecret("INFOBIP_API_KEY");
/// ===============================
/// 1. إرسال يدوي من Flutter (Gen2)
/// ===============================
exports.sendNotification = onRequest(async (req, res) => {
  try {
    const body = req.body || {};
    const extra = body.data && typeof body.data === "object" ? body.data : {};

    if (!body.token) {
      return res.status(400).send("Missing token");
    }

    const message = buildFcmMessage({
      token: body.token,
      title: body.title,
      body: body.body,
      data: {
        type: body.type || extra.type || "manual",
        otherUserId: body.otherUserId || extra.otherUserId || "",
        chatId: body.chatId || extra.chatId || "",
        offerId: body.offerId || extra.offerId || "",
      },
    });

    await admin.messaging().send(message);

    return res.status(200).send({ success: true });
  } catch (e) {
    console.error(e);
    return res.status(500).send(e.toString());
  }
});
exports.sendOtp = onRequest(
  {
    secrets: [INFOBIP_API_KEY],
  },
  (req, res) => {
    cors(req, res, async () => {
      try {
        const { phone } = req.body;

        if (!phone) {
          return res.status(400).json({
            success: false,
            message: "Phone is required",
          });
        }

        const otp = (
          Math.floor(
            100000 + Math.random() * 900000
          )
        ).toString();

        await admin
          .firestore()
          .collection("otp_codes")
          .doc(phone)
          .set({
            otp,
            createdAt: Date.now(),
            expiresAt:
              Date.now() + (5 * 60 * 1000),
          });

        const response = await fetch(
          "https://y41jjp.api.infobip.com/sms/3/messages",
          {
            method: "POST",
            headers: {
              Authorization: `App ${INFOBIP_API_KEY.value()}`,
              "Content-Type": "application/json",
              Accept: "application/json",
            },
            body: JSON.stringify({
              messages: [
                {
                  destinations: [
                    {
                      to: phone,
                    },
                  ],
          
                  content: {
                    text: `رمز التحقق الخاص بك هو ${otp}`,
                  },
                },
              ],
            }),
          }
        );

        const data = await response.json();
console.log(
  "MESSAGE ID =>",
  data.messages?.[0]?.messageId
);console.log("PHONE =>", phone);
console.log("OTP =>", otp);
console.log("INFOBIP RESPONSE =>", JSON.stringify(data));
console.log("MESSAGE ID =>", data.messages?.[0]?.messageId);
        console.log(data);

        if (!response.ok) {
          return res.status(400).json({
            success: false,
            otpSent: false,
            data,
          });
        }

        return res.status(200).json({
          success: true,
          otpSent: true,
          data,
        });
      } catch (e) {
        console.error(e);

        return res.status(500).json({
          success: false,
          error: e.toString(),
        });
      }
    });
  }
);
exports.verifyOtp = onRequest(
  (req, res) => {
    cors(req, res, async () => {
      try {
        const { phone, otp } = req.body;

        if (!phone || !otp) {
          return res.status(400).json({
            success: false,
            message: "Phone and OTP are required",
          });
        }

        const doc = await admin
          .firestore()
          .collection("otp_codes")
          .doc(phone)
          .get();

        if (!doc.exists) {
          return res.status(400).json({
            success: false,
            message: "OTP not found",
          });
        }

        const data = doc.data();

        if (Date.now() > data.expiresAt) {
          return res.status(400).json({
            success: false,
            message: "OTP expired",
          });
        }

        if (data.otp !== otp) {
          return res.status(400).json({
            success: false,
            message: "Invalid OTP",
          });
        }

        await admin
          .firestore()
          .collection("otp_codes")
          .doc(phone)
          .delete();

        return res.status(200).json({
          success: true,
          verified: true,
        });
      } catch (e) {
        console.error(e);

        return res.status(500).json({
          success: false,
          error: e.toString(),
        });
      }
    });
  }
);

exports.resetPassword = onRequest(
  (req, res) => {
    cors(req, res, async () => {
      try {
        const { phone, password } = req.body;

        if (!phone || !password) {
          return res.status(400).json({
            success: false,
            message: "Phone and password are required",
          });
        }

        const users = await admin
          .firestore()
          .collection("users")
          .where("phone", "==", phone)
          .limit(1)
          .get();

        if (users.empty) {
          return res.status(404).json({
            success: false,
            message: "User not found",
          });
        }

        await users.docs[0].ref.update({
          password: hashPassword(password),
        });

        await admin
          .firestore()
          .collection("otp_codes")
          .doc(phone)
          .delete();

        return res.status(200).json({
          success: true,
          message: "Password updated successfully",
        });
      } catch (e) {
        console.error(e);

        return res.status(500).json({
          success: false,
          error: e.toString(),
        });
      }
    });
  }
);
/// ===============================
/// 2. إشعار عند رسالة جديدة + حفظه 🔥
/// ===============================
exports.onNewMessage = onDocumentCreated(
  "chats/{chatId}/messages/{messageId}",
  async (event) => {
    console.log("🔥 FUNCTION START");

    try {
      const snap = event.data;
      if (!snap) {
        console.log("❌ no snap");
        return;
      }

      const message = snap.data();
      console.log("📩 MESSAGE:", message);

      const receiverId = message.receiverId;
      const senderId = message.senderId;

      console.log("receiverId:", receiverId);
      console.log("senderId:", senderId);

      if (!receiverId || !senderId || receiverId === senderId) {
        console.log("❌ missing receiverId or senderId");
        return;
      }

      /// 👇 هات بيانات المستقبل
      const userDoc = await admin.firestore()
        .collection("users")
        .doc(receiverId)
        .get();

      if (!userDoc.exists) {
        console.log("❌ user not found");
        return;
      }

      const preview = messagePreview(message);
      const item = {
        title: "رسالة جديدة",
        title_ar: "رسالة جديدة",
        title_en: "New message",
        body: preview,
        body_ar: preview,
        body_en: preview,
        type: "chat",
        otherUserId: senderId,
        chatId: event.params.chatId,
      };

      const sent = await sendPushToUser(receiverId, item);
      console.log(sent ? "✅ NOTIFICATION SENT" : "❌ notification not sent");

      await admin.firestore()
        .collection("notifications")
        .doc(receiverId)
        .collection("items")
        .add({
          ...item,
          isRead: false,
          pushSent: sent,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });

      console.log("✅ NOTIFICATION SAVED");

    } catch (e) {
      console.error("🔥 ERROR:", e);
    }
  }
);

exports.onInboxNotification = onDocumentCreated(
  "notifications/{userId}/items/{itemId}",
  async (event) => {
    const item = event.data && event.data.data();
    if (!shouldSendInboxPush(item)) return;

    const sent = await sendPushToUser(event.params.userId, item);
    if (!sent) return;

    await event.data.ref.set({ pushSent: true }, { merge: true });
  },
);

exports.onVerificationStatusChanged = onDocumentUpdated(
  "users/{userId}",
  async (event) => {
    const before = event.data.before.data() || {};
    const after = event.data.after.data() || {};

    if (before.verificationStatus === after.verificationStatus) return;

    const item = verificationNotification(after.verificationStatus);
    if (!item) return;

    await admin
      .firestore()
      .collection("notifications")
      .doc(event.params.userId)
      .collection("items")
      .add({
        ...item,
        isRead: false,
        pushSent: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
  },
);

async function updateProviderOffersActiveStatus(userId, isActive) {
  const offers = admin.firestore().collection("offers");
  const offersSnap = await offers.where("userId", "==", userId).get();

  for (let offset = 0; offset < offersSnap.docs.length; offset += 500) {
    const batch = admin.firestore().batch();
    for (const offer of offersSnap.docs.slice(offset, offset + 500)) {
      batch.update(offer.ref, { isProviderActive: isActive });
    }
    await batch.commit();
  }
}

async function hasActiveSubscription(userId, now = new Date()) {
  const subscriptions = await admin
    .firestore()
    .collection("subscriptions")
    .where("userId", "==", userId)
    .get();

  return subscriptions.docs.some((document) => {
    const subscription = document.data();
    const endDate = subscription.endDate;

    return (
      (subscription.status === "active" || subscription.status === "trial") &&
      endDate &&
      typeof endDate.toDate === "function" &&
      endDate.toDate() > now
    );
  });
}

exports.onSubscriptionActivated = onDocumentWritten(
  "subscriptions/{subId}",
  async (event) => {
    const before = event.data?.before.data();
    const sub = event.data?.after.data();
    if (!sub) return;
    if (
      before &&
      before.status === sub.status &&
      before.userId === sub.userId &&
      before.endDate?.toMillis?.() === sub.endDate?.toMillis?.()
    ) {
      return;
    }
    if (!sub.userId) {
      throw new Error("Subscription is missing userId.");
    }

    const isActive = await hasActiveSubscription(sub.userId);
    await updateProviderOffersActiveStatus(sub.userId, isActive);
  },
);

exports.checkExpiredSubscriptions = onSchedule(
  { schedule: "0 0 * * *", timeZone: "Etc/UTC" },
  async () => {
    const now = new Date();
    const expiredSubs = await admin
      .firestore()
      .collection("subscriptions")
      .where("endDate", "<=", admin.firestore.Timestamp.fromDate(now))
      .get();

    const expiredUsers = new Set();
    const subscriptionsToExpire = expiredSubs.docs.filter((document) => {
      const subscription = document.data();
      const shouldExpire =
        subscription.status === "active" || subscription.status === "trial";

      if (shouldExpire && subscription.userId) {
        expiredUsers.add(subscription.userId);
      } else if (shouldExpire) {
        console.error(
          "Cannot update provider visibility for subscription without userId.",
          document.id,
        );
      }

      return shouldExpire;
    });

    for (
      let offset = 0;
      offset < subscriptionsToExpire.length;
      offset += 500
    ) {
      const batch = admin.firestore().batch();
      for (const subscription of subscriptionsToExpire.slice(
        offset,
        offset + 500,
      )) {
        batch.update(subscription.ref, { status: "expired" });
      }
      await batch.commit();
    }

    for (const userId of expiredUsers) {
      const isActive = await hasActiveSubscription(userId, now);
      await updateProviderOffersActiveStatus(userId, isActive);
    }

    console.log(
      `Expired ${subscriptionsToExpire.length} subscriptions for ${expiredUsers.size} providers.`,
    );
  },
);