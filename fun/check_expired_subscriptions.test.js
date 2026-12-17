// Runs checkExpiredSubscriptions against the Firestore emulator.
// From the project root:
//   firebase emulators:exec --only firestore --project demo-fixgo "node --test fun/check_expired_subscriptions.test.js"
// Skipped when no emulator is running, so it never touches a real project.
const test = require("node:test");
const assert = require("node:assert/strict");

const emulator = process.env.FIRESTORE_EMULATOR_HOST;

test("checkExpiredSubscriptions expires only due subscriptions", { skip: !emulator && "FIRESTORE_EMULATOR_HOST not set" }, async () => {
  const admin = require("firebase-admin");
  const functions = require("./index");
  const db = admin.firestore();
  const { Timestamp } = admin.firestore;

  const DAY = 24 * 60 * 60 * 1000;
  const now = new Date();
  const todayUtc = new Date(
    Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()),
  );
  const at = (days) => Timestamp.fromDate(new Date(todayUtc.getTime() + days * DAY));

  const subscriptions = {
    // Trial ended yesterday: must expire.
    trialDue: { userId: "userA", status: "trial", endDate: at(-1) },
    // Paid yesterday, endDate is today 00:00 UTC: must expire.
    paidDueToday: { userId: "userB", status: "active", endDate: at(0) },
    // Ends in 30 days: untouched.
    activeFuture: { userId: "userC", status: "active", endDate: at(30) },
    // Already expired long ago: must not even be read.
    oldExpired: { userId: "userD", status: "expired", endDate: at(-60) },
    // userE has a due trial plus a valid paid one: status expires, offers stay.
    eDue: { userId: "userE", status: "trial", endDate: at(-1) },
    eValid: { userId: "userE", status: "active", endDate: at(30) },
    // Missing userId: status still expires, no crash.
    noUser: { status: "trial", endDate: at(-1) },
  };
  const offers = {
    offerA: "userA",
    offerB: "userB",
    offerC: "userC",
    offerD: "userD",
    offerE: "userE",
  };

  const batch = db.batch();
  for (const [id, data] of Object.entries(subscriptions)) {
    batch.set(db.collection("subscriptions").doc(id), data);
  }
  for (const [id, userId] of Object.entries(offers)) {
    const initiallyActive = userId !== "userD";
    batch.set(db.collection("offers").doc(id), {
      userId,
      isProviderActive: initiallyActive,
    });
  }
  await batch.commit();

  // Record what the first subscriptions query returns, to prove the
  // status filter keeps long-expired documents out of the daily read.
  const Query = admin.firestore.Query;
  const originalGet = Query.prototype.get;
  const subscriptionQuerySizes = [];
  Query.prototype.get = async function (...args) {
    const snapshot = await originalGet.apply(this, args);
    if (this._queryOptions?.collectionId === "subscriptions") {
      subscriptionQuerySizes.push(snapshot.size);
    }
    return snapshot;
  };

  try {
    await functions.checkExpiredSubscriptions.run({});
  } finally {
    Query.prototype.get = originalGet;
  }

  const status = async (id) =>
    (await db.collection("subscriptions").doc(id).get()).data().status;
  const active = async (id) =>
    (await db.collection("offers").doc(id).get()).data().isProviderActive;

  // The daily query reads only the 4 due active/trial subscriptions.
  assert.equal(subscriptionQuerySizes[0], 4);

  assert.equal(await status("trialDue"), "expired");
  assert.equal(await status("paidDueToday"), "expired");
  assert.equal(await status("activeFuture"), "active");
  assert.equal(await status("oldExpired"), "expired");
  assert.equal(await status("eDue"), "expired");
  assert.equal(await status("eValid"), "active");
  assert.equal(await status("noUser"), "expired");

  assert.equal(await active("offerA"), false);
  assert.equal(await active("offerB"), false);
  assert.equal(await active("offerC"), true);
  assert.equal(await active("offerD"), false);
  assert.equal(await active("offerE"), true);
});
