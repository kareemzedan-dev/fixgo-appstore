/**
 * One-time migration for the service list changes (Dec 2026).
 *
 * What it changes:
 *   offers: serviceId / serviceCategory "construction" -> "building_works"
 *   offers: serviceId / serviceCategory "gardening"    -> "garden_care"
 *   offers: serviceCategory "نقل عفش"                  -> "نقل أثاث"
 *   users:  profession "نقل عفش"                       -> "نقل أثاث"
 *
 * What it only reports (no change):
 *   offers whose service was removed from the app (carpentry / parquet).
 *
 * It never touches category / categoryId: "construction" and "gardening"
 * are still valid category IDs there.
 *
 * Usage (from the fun/ folder):
 *   node scripts/migrate_service_ids.js            -> dry run, writes nothing
 *   node scripts/migrate_service_ids.js --apply    -> writes the changes
 *
 * Credentials: run `gcloud auth application-default login`, or set
 * GOOGLE_APPLICATION_CREDENTIALS to a service-account key file.
 */

const admin = require("firebase-admin");

const PROJECT_ID = "fixgo-f6e15";
const APPLY = process.argv.includes("--apply");

admin.initializeApp({ projectId: PROJECT_ID });
const db = admin.firestore();

const RENAMED_SERVICE_IDS = {
  construction: "building_works",
  gardening: "garden_care",
};

const RENAMED_SERVICE_NAMES = {
  "نقل عفش": "نقل أثاث",
};

const RETIRED = {
  ids: ["carpentry", "parquet"],
  names: ["نجارة", "باركيه"],
};

function offerUpdate(data) {
  const update = {};

  const newId = RENAMED_SERVICE_IDS[data.serviceId];
  if (newId) update.serviceId = newId;

  const category = data.serviceCategory;
  if (RENAMED_SERVICE_IDS[category]) {
    update.serviceCategory = RENAMED_SERVICE_IDS[category];
  } else if (RENAMED_SERVICE_NAMES[category]) {
    update.serviceCategory = RENAMED_SERVICE_NAMES[category];
  }

  return update;
}

function isRetiredOffer(data) {
  return (
    RETIRED.ids.includes(data.serviceId) ||
    RETIRED.ids.includes(data.serviceCategory) ||
    RETIRED.names.includes(data.serviceCategory)
  );
}

async function commitInBatches(updates) {
  // Firestore allows at most 500 writes per batch.
  for (let i = 0; i < updates.length; i += 450) {
    const batch = db.batch();
    for (const { ref, data } of updates.slice(i, i + 450)) {
      batch.update(ref, {
        ...data,
        serviceMigratedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}

async function migrateOffers() {
  const snapshot = await db.collection("offers").get();
  const updates = [];
  const retired = [];

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const update = offerUpdate(data);
    if (Object.keys(update).length > 0) {
      updates.push({ ref: doc.ref, data: update });
      console.log(`offer ${doc.id}:`, JSON.stringify(update));
    }
    if (isRetiredOffer(data)) {
      retired.push(
        `${doc.id}  service=${data.serviceId || data.serviceCategory}` +
          `  user=${data.userName || data.userId}` +
          `  active=${data.isProviderActive}`
      );
    }
  }

  console.log(`\nOffers scanned: ${snapshot.size}, to update: ${updates.length}`);
  if (retired.length > 0) {
    console.log(
      `\nOffers on removed services (not changed, decide what to do):`
    );
    retired.forEach((line) => console.log("  " + line));
  }

  if (APPLY) await commitInBatches(updates);
  return updates.length;
}

async function migrateUsers() {
  const updates = [];

  for (const [oldName, newName] of Object.entries(RENAMED_SERVICE_NAMES)) {
    const snapshot = await db
      .collection("users")
      .where("profession", "==", oldName)
      .get();
    for (const doc of snapshot.docs) {
      updates.push({ ref: doc.ref, data: { profession: newName } });
      console.log(`user ${doc.id}: profession -> ${newName}`);
    }
  }

  console.log(`\nUsers to update: ${updates.length}`);
  if (APPLY) await commitInBatches(updates);
  return updates.length;
}

async function main() {
  console.log(
    APPLY
      ? `APPLYING changes to project ${PROJECT_ID}\n`
      : `DRY RUN on project ${PROJECT_ID} (nothing is written; add --apply)\n`
  );

  const offers = await migrateOffers();
  const users = await migrateUsers();

  console.log(
    APPLY
      ? `\nDone: ${offers} offers and ${users} users updated.`
      : `\nDry run finished: ${offers} offers and ${users} users would change.`
  );
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
