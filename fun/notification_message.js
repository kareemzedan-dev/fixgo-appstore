function messagePreview(message) {
  if (!message) return "📩 رسالة جديدة";
  if (message.type === "image") return "📷 صورة";
  if (message.type === "document") return "📄 مستند مرفق";

  const text = String(message.text || "").trim();
  return text || "📩 رسالة جديدة";
}

function shouldSendInboxPush(data) {
  if (!data || data.pushSent === true) return false;
  return Boolean(data.type);
}

function stringifyData(data = {}) {
  const out = {};

  Object.entries(data).forEach(([key, value]) => {
    if (value === undefined || value === null) return;

    const text = String(value).trim();
    if (!text) return;

    out[key] = text;
  });

  return out;
}

function localizedField(userData, item, field) {
  const english = userData && userData.notificationLocale === "en";
  const localized = english ? item[`${field}_en`] : item[`${field}_ar`];

  if (localized && String(localized).trim()) return String(localized);
  if (item[field] && String(item[field]).trim()) return String(item[field]);

  return "";
}

function buildFcmMessage({ token, title, body, data }) {
  return {
    token,
    notification: {
      title: title || "إشعار",
      body: body || "",
    },
    data: stringifyData(data),
    android: {
      priority: "high",
      notification: {
        channelId: "fixgo_high",
        sound: "default",
      },
    },
    apns: {
      payload: {
        aps: {
          sound: "default",
        },
      },
    },
  };
}

function verificationNotification(status) {
  if (status === "approved") {
    return {
      title: "تم توثيق حسابك",
      title_ar: "تم توثيق حسابك",
      title_en: "Your account is verified",
      body: "حسابك أصبح موثقًا ويمكن للعملاء الوثوق به",
      body_ar: "حسابك أصبح موثقًا ويمكن للعملاء الوثوق به",
      body_en: "Your account is verified and customers can trust it",
      type: "verification",
    };
  }

  if (status === "rejected") {
    return {
      title: "تم رفض طلب التوثيق",
      title_ar: "تم رفض طلب التوثيق",
      title_en: "Verification was rejected",
      body: "راجع صور الهوية وأعد إرسال الطلب",
      body_ar: "راجع صور الهوية وأعد إرسال الطلب",
      body_en: "Review your ID photos and submit the request again",
      type: "verification",
    };
  }

  return null;
}

function isInvalidFcmTokenError(error) {
  const code = error && (error.code || (error.errorInfo && error.errorInfo.code));
  return (
    code === "messaging/registration-token-not-registered" ||
    code === "messaging/invalid-registration-token"
  );
}

module.exports = {
  messagePreview,
  shouldSendInboxPush,
  stringifyData,
  localizedField,
  buildFcmMessage,
  verificationNotification,
  isInvalidFcmTokenError,
};
