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

  const todayUtc = Date.UTC(
    now.getUTCFullYear(),
    now.getUTCMonth(),
    now.getUTCDate(),
  );

  return subscriptions.docs.some((document) => {
    const subscription = document.data();
    const endDate = subscription.endDate;

    return (
      (subscription.status === "active" || subscription.status === "trial") &&
      endDate &&
      typeof endDate.toDate === "function" &&
      Date.UTC(
        endDate.toDate().getUTCFullYear(),
        endDate.toDate().getUTCMonth(),
        endDate.toDate().getUTCDate(),
      ) > todayUtc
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
    const startOfTomorrowUtc = new Date(
      Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() + 1),
    );
    const expiredSubs = await admin
      .firestore()
      .collection("subscriptions")
      .where(
        "endDate",
        "<",
        admin.firestore.Timestamp.fromDate(startOfTomorrowUtc),
      )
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

const THAWANI_API_KEY = defineSecret("THAWANI_API_KEY");
const THAWANI_PUBLIC_KEY = defineSecret("THAWANI_PUBLIC_KEY");
const THAWANI_WEBHOOK_SECRET = defineSecret("THAWANI_WEBHOOK_SECRET");
const THAWANI_API_BASE_URL = "https://uatcheckout.thawani.om/api/v1";
const THAWANI_CHECKOUT_BASE_URL = "https://uatcheckout.thawani.om/pay";

function addCalendarMonth(date) {
  const next = new Date(date);
  const day = next.getUTCDate();
  next.setUTCDate(1);
  next.setUTCMonth(next.getUTCMonth() + 1);
  const lastDay = new Date(
    Date.UTC(next.getUTCFullYear(), next.getUTCMonth() + 1, 0),
  ).getUTCDate();
  next.setUTCDate(Math.min(day, lastDay));
  return next;
}

async function authenticateFirebaseRequest(req) {thr 
  const authorization = req.get("Authorization") || "";
  const match = authorization.match(/^Bearer (.+)$/);
  if (!match) return null;

  try {
    return await admin.auth().verifyIdToken(match[1]);
  } catch (error) {
    console.warn("Invalid Firebase ID token for payment request.", error);
    return null;
  }
}

async function readThawaniResponse(response) {
  const text = await response.text();
  let payload;
  try {
    payload = text ? JSON.parse(text) : {};
  } catch {
    if (!response.ok) {
      const error = new Error(
        `Thawani rejected the request (HTTP ${response.status}) with a non-JSON response.`,
      );
      error.code = "THAWANI_API_ERROR";
      error.upstreamStatus = response.status;
      console.error("Thawani API request failed.", {
        status: response.status,
        response: text.slice(0, 1000),
      });
      throw error;
    }
    throw new Error("Thawani returned an invalid response.");
  }

  if (!response.ok) {
    console.error("Thawani API request failed.", response.status, payload);
    const providerMessage =
      [
        payload.message,
        payload.error_description,
        typeof payload.error === "string" ? payload.error : payload.error?.message,
      ].find((value) => typeof value === "string" && value.trim()) ||
      "No reason was provided.";
    const error = new Error(
      `Thawani rejected the request (HTTP ${response.status}): ${providerMessage.slice(0, 300)}`,
    );
    error.code = "THAWANI_API_ERROR";
    error.upstreamStatus = response.status;
    throw error;
  }
  return payload;
}

async function verifyAndActivateThawaniPayment(sessionId) {
  const paymentRef = admin
    .firestore()
    .collection("payment_sessions")
    .doc(sessionId);
  const paymentSnapshot = await paymentRef.get();
  if (!paymentSnapshot.exists) {
    return { notFound: true };
  }

  const payment = paymentSnapshot.data();
  if (payment.status === "paid") {
    return { paid: true };
  }

  const thawaniResponse = await fetch(
    `${THAWANI_API_BASE_URL}/checkout/session/${encodeURIComponent(sessionId)}`,
    {
      headers: {
        Accept: "application/json",
        "thawani-api-key": THAWANI_API_KEY.value(),
      },
    },
  );
  const thawaniPayload = await readThawaniResponse(thawaniResponse);
  const thawaniSession = thawaniPayload.data;
  if (
    thawaniSession?.client_reference_id &&
    thawaniSession.client_reference_id !== payment.clientReferenceId
  ) {
    return { error: "Payment reference does not match.", httpStatus: 403 };
  }

  const reportedAmount =
    thawaniSession?.total_amount ?? thawaniSession?.amount;
  if (
    reportedAmount != null &&
    Number(reportedAmount) !== payment.unitAmount
  ) {
    return { error: "Payment amount does not match.", httpStatus: 409 };
  }

  const paymentStatus = String(
    thawaniSession?.payment_status ?? thawaniSession?.status ?? "",
  ).toLowerCase();
  if (paymentStatus !== "paid") {
    return { paid: false, status: paymentStatus };
  }

  const subscriptionRef = admin
    .firestore()
    .collection("subscriptions")
    .doc(payment.subscriptionId);
  await admin.firestore().runTransaction(async (transaction) => {
    const [currentPayment, currentSubscription] = await Promise.all([
      transaction.get(paymentRef),
      transaction.get(subscriptionRef),
    ]);
    if (!currentPayment.exists || !currentSubscription.exists) {
      throw new Error("Payment or subscription record no longer exists.");
    }
    if (currentPayment.data().status === "paid") return;

    const periodStart = new Date();
    transaction.update(subscriptionRef, {
      startDate: admin.firestore.Timestamp.fromDate(periodStart),
      endDate: admin.firestore.Timestamp.fromDate(
        addCalendarMonth(periodStart),
      ),
      status: "active",
      price: payment.unitAmount / 1000,
    });
    transaction.update(paymentRef, {
      status: "paid",
      paidAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  return { paid: true };
}

exports.createThawaniCheckout = onRequest(
  { secrets: [THAWANI_API_KEY, THAWANI_PUBLIC_KEY] },
  (req, res) => {
    cors(req, res, async () => {
      if (req.method !== "POST") {
        return res.status(405).json({ error: "Method not allowed." });
      }

      try {
        const firebaseUser = await authenticateFirebaseRequest(req);
        if (!firebaseUser) {
          return res.status(401).json({ error: "Authentication required." });
        }

        const [userSnapshot, packageSnapshot, subscriptionsSnapshot] =
          await Promise.all([
            admin.firestore().collection("users").doc(firebaseUser.uid).get(),
            admin.firestore().collection("subscription_prices").doc("current").get(),
            admin
              .firestore()
              .collection("subscriptions")
              .where("userId", "==", firebaseUser.uid)
              .limit(1)
              .get(),
          ]);

        if (!userSnapshot.exists) {
          return res.status(404).json({ error: "User profile not found." });
        }
        if (!packageSnapshot.exists || subscriptionsSnapshot.empty) {
          return res.status(404).json({
            error: "Subscription plan or subscription record not found.",
          });
        }

        const user = userSnapshot.data();
        const packageData = packageSnapshot.data();
        const priceField =
          user.type === "company"
            ? "companyPrice"
            : user.type === "worker" || user.type === "freelancer"
              ? "freelancerPrice"
              : null;
        if (!priceField) {
          return res.status(400).json({
            error: `Unsupported account type for subscription: ${user.type || "missing"}.`,
          });
        }

        const priceValue = packageData[priceField];
        const price = Number(priceValue);
        if (!Number.isFinite(price) || price <= 0) {
          console.error(
            "Invalid subscription price configuration.",
            priceField,
            typeof priceValue,
          );
          return res.status(400).json({
            error: `Invalid subscription price in subscription_prices/current.${priceField}.`,
          });
        }

        // Thawani product amounts are sent in baisa (1 OMR = 1000 baisa).
        const unitAmount = Math.round(price * 1000);
        const clientReferenceId = `${firebaseUser.uid}-${crypto.randomUUID()}`;
        const subscriptionDocument = subscriptionsSnapshot.docs[0];
        const thawaniResponse = await fetch(
          `${THAWANI_API_BASE_URL}/checkout/session`,
          {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
              Accept: "application/json",
              "thawani-api-key": THAWANI_API_KEY.value(),
            },
            body: JSON.stringify({
              client_reference_id: clientReferenceId,
              mode: "payment",
              products: [
                {
                  name: "Fixgo monthly subscription",
                  quantity: 1,
                  unit_amount: unitAmount,
                },
              ],
              success_url: "https://thw.om/success",
              cancel_url: "https://thw.om/cancel",
              metadata: { user_id: firebaseUser.uid },
            }),
          },
        );
        const thawaniPayload = await readThawaniResponse(thawaniResponse);
        const sessionId = thawaniPayload.data?.session_id;
        if (typeof sessionId !== "string" || !sessionId) {
          console.error("Thawani response did not include a checkout session ID.");
          return res.status(502).json({
            error: "Thawani did not return a checkout session.",
          });
        }

        const checkoutUrl = new URL(
          `${THAWANI_CHECKOUT_BASE_URL}/${encodeURIComponent(sessionId)}`,
        );
        checkoutUrl.searchParams.set("key", THAWANI_PUBLIC_KEY.value());

        await admin.firestore().collection("payment_sessions").doc(sessionId).set({
          userId: firebaseUser.uid,
          subscriptionId: subscriptionDocument.id,
          clientReferenceId,
          unitAmount,
          currency: "OMR",
          status: "pending",
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        return res.status(200).json({ sessionId, checkoutUrl: checkoutUrl.toString() });
      } catch (error) {
        console.error("Could not create Thawani checkout session.", error);
        return res.status(error.code === "THAWANI_API_ERROR" ? 502 : 500).json({
          error: error.message || "Could not create checkout session.",
        });
      }
    });
  },
);

exports.thawaniPaymentWebhook = onRequest(
  { secrets: [THAWANI_API_KEY, THAWANI_WEBHOOK_SECRET] },
  async (req, res) => {
    if (req.method !== "POST") {
      return res.status(405).json({ error: "Method not allowed." });
    }

    const timestamp = req.get("thawani-timestamp") || "";
    const signature = req.get("thawani-signature") || "";
    const rawBody = req.rawBody;
    if (!timestamp || !signature || !Buffer.isBuffer(rawBody)) {
      return res.status(400).json({ error: "Invalid webhook request." });
    }

    const expectedSignature = crypto
      .createHmac("sha256", Buffer.from(THAWANI_WEBHOOK_SECRET.value(), "utf8"))
      .update(Buffer.concat([rawBody, Buffer.from(`-${timestamp}`, "utf8")]))
      .digest();
    const receivedSignature = /^[a-f0-9]{64}$/i.test(signature)
      ? Buffer.from(signature, "hex")
      : Buffer.alloc(0);
    if (
      receivedSignature.length !== expectedSignature.length ||
      !crypto.timingSafeEqual(receivedSignature, expectedSignature)
    ) {
      console.warn("Rejected Thawani webhook with invalid signature.");
      return res.status(401).json({ error: "Invalid webhook signature." });
    }

    let event;
    try {
      event = JSON.parse(rawBody.toString("utf8"));
    } catch (error) {
      console.warn("Rejected Thawani webhook with invalid JSON.", error);
      return res.status(400).json({ error: "Invalid webhook payload." });
    }

    if (event.event_type !== "checkout.completed") {
      return res.status(200).json({
        received: true,
        ignored: true,
        eventType: event.event_type || null,
      });
    }

    const sessionId = event.data?.session_id;
    if (typeof sessionId !== "string" || !sessionId) {
      return res.status(400).json({ error: "Webhook session_id is required." });
    }

    try {
      const result = await verifyAndActivateThawaniPayment(sessionId);
      if (result.notFound) {
        console.error(
          "Thawani webhook arrived before its payment session was stored.",
          sessionId,
        );
        return res.status(503).json({ error: "Payment session is not ready." });
      }
      if (result.error) {
        console.error("Thawani webhook verification failed.", result.error);
        return res.status(result.httpStatus).json({ error: result.error });
      }
      if (!result.paid) {
        console.warn(
          "Thawani completed event received before API reports paid.",
          sessionId,
          result.status,
        );
        return res.status(503).json({ error: "Payment is not confirmed yet." });
      }

      return res.status(200).json({ received: true, paid: true });
    } catch (error) {
      console.error("Could not process Thawani payment webhook.", error);
      return res.status(500).json({ error: "Could not process webhook." });
    }
  },
);

exports.confirmThawaniPayment = onRequest(
  { secrets: [THAWANI_API_KEY] },
  (req, res) => {
    cors(req, res, async () => {
      if (req.method !== "POST") {
        return res.status(405).json({ error: "Method not allowed." });
      }

      try {
        const firebaseUser = await authenticateFirebaseRequest(req);
        if (!firebaseUser) {
          return res.status(401).json({ error: "Authentication required." });
        }

        const sessionId = req.body?.sessionId;
        if (typeof sessionId !== "string" || !sessionId) {
          return res.status(400).json({ error: "sessionId is required." });
        }

        const paymentRef = admin
          .firestore()
          .collection("payment_sessions")
          .doc(sessionId);
        const paymentSnapshot = await paymentRef.get();
        if (!paymentSnapshot.exists) {
          return res.status(404).json({ error: "Payment session not found." });
        }

        const payment = paymentSnapshot.data();
        if (payment.userId !== firebaseUser.uid) {
          return res.status(403).json({ error: "Payment session does not belong to this user." });
        }
        const result = await verifyAndActivateThawaniPayment(sessionId);
        if (result.error) {
          return res.status(result.httpStatus).json({ error: result.error });
        }
        if (result.notFound) {
          return res.status(404).json({ error: "Payment session not found." });
        }
        return res.status(200).json(result);
      } catch (error) {
        console.error("Could not confirm Thawani payment.", error);
        return res.status(error.code === "THAWANI_API_ERROR" ? 502 : 500).json({
          error: error.message || "Could not confirm payment.",
        });
      }
    });
  },
);