const test = require("node:test");
const assert = require("node:assert/strict");
const {
  messagePreview,
  shouldSendInboxPush,
  buildFcmMessage,
  localizedField,
  verificationNotification,
  isInvalidFcmTokenError,
} = require("./notification_message");

test("message preview hides file urls", () => {
  assert.equal(messagePreview({ type: "image", text: "https://file" }), "📷 صورة");
  assert.equal(
    messagePreview({ type: "document", text: "https://file" }),
    "📄 مستند مرفق",
  );
  assert.equal(messagePreview({ type: "text", text: "  مرحبا  " }), "مرحبا");
  assert.equal(messagePreview({ type: "text", text: "   " }), "📩 رسالة جديدة");
});

test("inbox push skips items that were already delivered", () => {
  assert.equal(shouldSendInboxPush({ type: "chat", pushSent: true }), false);
  assert.equal(shouldSendInboxPush({ type: "chat", pushSent: false }), true);
  assert.equal(shouldSendInboxPush({ type: "rating" }), true);
  assert.equal(shouldSendInboxPush({ type: "favorite", pushSent: true }), false);
  assert.equal(shouldSendInboxPush(null), false);
});

test("fcm payload uses the high priority android channel and string data", () => {
  const message = buildFcmMessage({
    token: "token-1",
    title: "رسالة جديدة",
    body: "مرحبا",
    data: {
      type: "chat",
      otherUserId: "user-2",
      chatId: "a_b",
      offerId: "",
      ignored: null,
    },
  });

  assert.equal(message.token, "token-1");
  assert.equal(message.notification.title, "رسالة جديدة");
  assert.equal(message.android.notification.channelId, "fixgo_high");
  assert.equal(message.android.priority, "high");
  assert.deepEqual(message.data, {
    type: "chat",
    otherUserId: "user-2",
    chatId: "a_b",
  });
});

test("notification copy follows the saved user locale", () => {
  const item = {
    title: "تم تقييم خدمتك",
    title_ar: "تم تقييم خدمتك",
    title_en: "Your service was reviewed",
    body: "أحمد قام بتقييم خدمتك",
    body_en: "Ahmed reviewed your service",
  };

  assert.equal(
    localizedField({ notificationLocale: "en" }, item, "title"),
    "Your service was reviewed",
  );
  assert.equal(localizedField({ notificationLocale: "ar" }, item, "body"), "أحمد قام بتقييم خدمتك");
});

test("verification status maps to a notification", () => {
  assert.equal(verificationNotification("pending"), null);
  assert.equal(verificationNotification("approved").type, "verification");
  assert.equal(verificationNotification("rejected").title_en, "Verification was rejected");
});

test("invalid token errors are recognized", () => {
  assert.equal(
    isInvalidFcmTokenError({ code: "messaging/registration-token-not-registered" }),
    true,
  );
  assert.equal(isInvalidFcmTokenError({ code: "messaging/internal-error" }), false);
});
