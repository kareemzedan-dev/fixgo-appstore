const { onRequest } = require("firebase-functions/v2/https");
const { defineSecret } = require("firebase-functions/params");
const crypto = require("crypto");
const cors = require("cors")({ origin: true });
const admin = require("firebase-admin");

admin.initializeApp();

function hashPassword(password) {
  return crypto
    .createHash("sha256")
    .update(password)
    .digest("hex");
}

const TWILIO_ACCOUNT_SID = defineSecret("TWILIO_ACCOUNT_SID");
const TWILIO_API_KEY = defineSecret("TWILIO_API_KEY");
const TWILIO_API_SECRET = defineSecret("TWILIO_API_SECRET");
const TWILIO_AUTH_TOKEN = defineSecret("TWILIO_AUTH_TOKEN");
const TWILIO_VERIFY_SERVICE_SID = defineSecret("TWILIO_VERIFY_SERVICE_SID");

const TWILIO_SECRETS = [
  TWILIO_ACCOUNT_SID,
  TWILIO_API_KEY,
  TWILIO_API_SECRET,
  TWILIO_AUTH_TOKEN,
  TWILIO_VERIFY_SERVICE_SID,
];

const ONE_MINUTE_MS = 60 * 1000;
const TWO_MINUTES_MS = 2 * 60 * 1000;
const ONE_HOUR_MS = 60 * 60 * 1000;

function getTwilioAuthHeader() {
  let apiKey = "";
  let apiSecret = "";
  try {
    apiKey = TWILIO_API_KEY.value();
    apiSecret = TWILIO_API_SECRET.value();
  } catch (_) {}

  if (apiKey && apiSecret) {
    return "Basic " + Buffer.from(`${apiKey}:${apiSecret}`).toString("base64");
  }

  const accountSid = TWILIO_ACCOUNT_SID.value();
  const authToken = TWILIO_AUTH_TOKEN.value();
  if (!accountSid || !authToken) {
    throw new Error("Missing Twilio credentials in environment/secrets.");
  }
  return "Basic " + Buffer.from(`${accountSid}:${authToken}`).toString("base64");
}

function evaluateRateLimit(sendHistory, now = Date.now()) {
  const recentSends = (sendHistory || [])
    .filter((ts) => typeof ts === "number" && now - ts < ONE_HOUR_MS)
    .sort((a, b) => a - b);

  const count = recentSends.length;

  if (count === 0) {
    return {
      allowed: true,
      waitTimeSeconds: 0,
      nextWaitTimeSeconds: 60,
      recentSends,
    };
  }

  if (count === 1) {
    const elapsed = now - recentSends[0];
    if (elapsed < ONE_MINUTE_MS) {
      const waitTimeSeconds = Math.ceil((ONE_MINUTE_MS - elapsed) / 1000);
      return {
        allowed: false,
        waitTimeSeconds,
        nextWaitTimeSeconds: waitTimeSeconds,
        recentSends,
      };
    }
    return {
      allowed: true,
      waitTimeSeconds: 0,
      nextWaitTimeSeconds: 120,
      recentSends,
    };
  }

  if (count === 2) {
    const lastSend = recentSends[1];
    const elapsed = now - lastSend;
    if (elapsed < TWO_MINUTES_MS) {
      const waitTimeSeconds = Math.ceil((TWO_MINUTES_MS - elapsed) / 1000);
      return {
        allowed: false,
        waitTimeSeconds,
        nextWaitTimeSeconds: waitTimeSeconds,
        recentSends,
      };
    }
    return {
      allowed: true,
      waitTimeSeconds: 0,
      nextWaitTimeSeconds: 3600,
      recentSends,
    };
  }

  const thirdSend = recentSends[2];
  const waitFromThird = thirdSend + ONE_HOUR_MS - now;
  const waitFromEarliest = recentSends[recentSends.length - 3] + ONE_HOUR_MS - now;
  const remainingWaitMs = Math.max(waitFromThird, waitFromEarliest);

  if (remainingWaitMs > 0) {
    const waitTimeSeconds = Math.ceil(remainingWaitMs / 1000);
    return {
      allowed: false,
      waitTimeSeconds,
      nextWaitTimeSeconds: waitTimeSeconds,
      recentSends,
    };
  }

  return {
    allowed: true,
    waitTimeSeconds: 0,
    nextWaitTimeSeconds: 60,
    recentSends,
  };
}

exports.sendOtp = onRequest(
  {
    secrets: TWILIO_SECRETS,
  },
  (req, res) => {
    cors(req, res, async () => {
      try {
        if (req.method !== "POST") {
          return res.status(405).json({
            success: false,
            code: "method-not-allowed",
            message: "Method not allowed",
          });
        }

        const { phone, purpose = "register" } = req.body || {};

        if (!phone || typeof phone !== "string" || !phone.trim()) {
          return res.status(400).json({
            success: false,
            code: "missing-phone",
            message: "Phone is required",
          });
        }

        const normalizedPhone = phone.trim();

        if (purpose === "login") {
          const userSnapshot = await admin
            .firestore()
            .collection("users")
            .where("phone", "==", normalizedPhone)
            .limit(1)
            .get();

          if (userSnapshot.empty) {
            return res.status(404).json({
              success: false,
              code: "user-not-found",
              message: "User not found",
            });
          }
        }

        const verificationRef = admin
          .firestore()
          .collection("phone_verifications")
          .doc(normalizedPhone);

        const verificationDoc = await verificationRef.get();
        const verificationData = verificationDoc.exists ? verificationDoc.data() : {};
        const now = Date.now();

        const rateLimitResult = evaluateRateLimit(verificationData.sends, now);
        if (!rateLimitResult.allowed) {
          return res.status(429).json({
            success: false,
            code: "rate-limited",
            message: "Rate limit exceeded. Please wait before requesting another OTP.",
            waitTimeSeconds: rateLimitResult.waitTimeSeconds,
          });
        }

        const serviceSid = TWILIO_VERIFY_SERVICE_SID.value();
        const authHeader = getTwilioAuthHeader();

        const twilioResponse = await fetch(
          `https://verify.twilio.com/v2/Services/${encodeURIComponent(serviceSid)}/Verifications`,
          {
            method: "POST",
            headers: {
              Authorization: authHeader,
              "Content-Type": "application/x-www-form-urlencoded",
              Accept: "application/json",
            },
            body: new URLSearchParams({
              To: normalizedPhone,
              Channel: "sms",
            }).toString(),
          }
        );

        const twilioData = await twilioResponse.json();

        if (!twilioResponse.ok) {
          console.error("Twilio send verification error:", twilioData);
          return res.status(twilioResponse.status >= 500 ? 502 : 400).json({
            success: false,
            otpSent: false,
            code: twilioData.code ? `twilio-${twilioData.code}` : "send-failed",
            message: twilioData.message || "Failed to send OTP",
            data: twilioData,
          });
        }

        const updatedSends = [...rateLimitResult.recentSends, now];
        await verificationRef.set(
          {
            phone: normalizedPhone,
            sends: updatedSends,
            lastSentAt: now,
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            status: "pending",
            purpose,
            verifyAttempts: 0,
            twilioSid: twilioData.sid || null,
          },
          { merge: true }
        );

        return res.status(200).json({
          success: true,
          otpSent: true,
          verificationId: normalizedPhone,
          waitTimeSeconds: rateLimitResult.nextWaitTimeSeconds,
          message: "OTP sent successfully",
        });
      } catch (e) {
        console.error("sendOtp error:", e);
        return res.status(500).json({
          success: false,
          code: "internal-error",
          error: e.toString(),
        });
      }
    });
  }
);

exports.verifyOtp = onRequest(
  {
    secrets: TWILIO_SECRETS,
  },
  (req, res) => {
    cors(req, res, async () => {
      try {
        if (req.method !== "POST") {
          return res.status(405).json({
            success: false,
            code: "method-not-allowed",
            message: "Method not allowed",
          });
        }

        const { phone, otp, code } = req.body || {};
        const verificationCode = (otp || code || "").toString().trim();

        if (!phone || !verificationCode) {
          return res.status(400).json({
            success: false,
            code: "missing-parameters",
            message: "Phone and OTP are required",
          });
        }

        const normalizedPhone = String(phone).trim();

        const verificationRef = admin
          .firestore()
          .collection("phone_verifications")
          .doc(normalizedPhone);

        const verificationDoc = await verificationRef.get();
        const verificationData = verificationDoc.exists ? verificationDoc.data() : {};

        const currentAttempts = verificationData.verifyAttempts || 0;
        if (currentAttempts >= 5) {
          return res.status(429).json({
            success: false,
            code: "max-attempts-exceeded",
            message: "Too many failed attempts. Please request a new code.",
          });
        }

        const serviceSid = TWILIO_VERIFY_SERVICE_SID.value();
        const authHeader = getTwilioAuthHeader();

        const twilioResponse = await fetch(
          `https://verify.twilio.com/v2/Services/${encodeURIComponent(serviceSid)}/VerificationCheck`,
          {
            method: "POST",
            headers: {
              Authorization: authHeader,
              "Content-Type": "application/x-www-form-urlencoded",
              Accept: "application/json",
            },
            body: new URLSearchParams({
              To: normalizedPhone,
              Code: verificationCode,
            }).toString(),
          }
        );

        const twilioData = await twilioResponse.json();

        if (!twilioResponse.ok) {
          if (twilioResponse.status === 404) {
            const expired =
              twilioData.status === "expired" ||
              (typeof twilioData.message === "string" &&
                /expired/i.test(twilioData.message));
            return res.status(400).json({
              success: false,
              code: expired ? "code-expired" : "invalid-code",
              message: expired ? "OTP expired" : "Invalid OTP",
            });
          }

          if (twilioData.code === 60203) {
            return res.status(429).json({
              success: false,
              code: "max-attempts-exceeded",
              message: "Too many failed attempts. Please request a new code.",
            });
          }

          await verificationRef.set(
            {
              verifyAttempts: admin.firestore.FieldValue.increment(1),
            },
            { merge: true }
          );

          return res.status(400).json({
            success: false,
            code: twilioData.code ? `twilio-${twilioData.code}` : "verification-failed",
            message: twilioData.message || "Invalid OTP",
          });
        }

        if (twilioData.status !== "approved") {
          await verificationRef.set(
            {
              verifyAttempts: admin.firestore.FieldValue.increment(1),
            },
            { merge: true }
          );
          return res.status(400).json({
            success: false,
            code: "invalid-code",
            message: "Invalid OTP",
          });
        }

        await verificationRef.set(
          {
            status: "verified",
            verifyAttempts: 0,
            verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
          },
          { merge: true }
        );

        const userSnapshot = await admin
          .firestore()
          .collection("users")
          .where("phone", "==", normalizedPhone)
          .limit(1)
          .get();

        let userData = null;
        let customToken = null;

        if (!userSnapshot.empty) {
          const userDoc = userSnapshot.docs[0];
          userData = { uid: userDoc.id, ...userDoc.data() };
          try {
            customToken = await admin.auth().createCustomToken(userDoc.id);
          } catch (tokenErr) {
            console.error("Could not create custom token:", tokenErr);
          }
        }

        return res.status(200).json({
          success: true,
          verified: true,
          userExists: !userSnapshot.empty,
          customToken,
          user: userData,
        });
      } catch (e) {
        console.error("verifyOtp error:", e);
        return res.status(500).json({
          success: false,
          code: "internal-error",
          error: e.toString(),
        });
      }
    });
  }
);

exports.resetPassword = onRequest((req, res) => {
  cors(req, res, async () => {
    try {
      if (req.method !== "POST") {
        return res.status(405).json({
          success: false,
          code: "method-not-allowed",
          message: "Method not allowed",
        });
      }

      const { phone, password } = req.body || {};

      if (!phone || !password) {
        return res.status(400).json({
          success: false,
          code: "missing-parameters",
          message: "Phone and password are required",
        });
      }

      if (typeof password !== "string" || password.length < 6) {
        return res.status(400).json({
          success: false,
          code: "weak-password",
          message: "Password must be at least 6 characters",
        });
      }

      const normalizedPhone = String(phone).trim();
      const verificationRef = admin
        .firestore()
        .collection("phone_verifications")
        .doc(normalizedPhone);
      const verification = await verificationRef.get();
      const verifiedAt = verification.exists
        ? verification.data().verifiedAt
        : null;
      const verificationAgeMs =
        verifiedAt && typeof verifiedAt.toMillis === "function"
          ? Date.now() - verifiedAt.toMillis()
          : null;

      if (
        !verification.exists ||
        verification.data().status !== "verified" ||
        verification.data().purpose !== "password_reset" ||
        verificationAgeMs === null ||
        verificationAgeMs < 0 ||
        verificationAgeMs > 10 * 60 * 1000
      ) {
        return res.status(403).json({
          success: false,
          code: "otp-not-verified",
          message: "Verify a recent password reset code before changing the password",
        });
      }

      const users = await admin
        .firestore()
        .collection("users")
        .where("phone", "==", normalizedPhone)
        .limit(1)
        .get();

      if (users.empty) {
        return res.status(404).json({
          success: false,
          code: "user-not-found",
          message: "User not found",
        });
      }

      const user = users.docs[0];
      await admin.auth().updateUser(user.id, { password });

      await user.ref.update({
        password: hashPassword(password),
      });

      await verificationRef.delete();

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
});