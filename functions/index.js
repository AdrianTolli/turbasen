const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const admin = require("firebase-admin");

admin.initializeApp();

exports.setAdminClaim = onCall(async (request) => {
  // Only existing admins can promote other users
  if (!request.auth || request.auth.token.admin !== true) {
    throw new HttpsError(
      "permission-denied",
      "Only admins can grant admin privileges."
    );
  }

  const { uid } = request.data;
  if (!uid || typeof uid !== "string") {
    throw new HttpsError("invalid-argument", "A valid uid is required.");
  }

  await admin.auth().setCustomUserClaims(uid, { admin: true });
  return { message: `Admin claim set for user ${uid}` };
});

exports.reconcileLeaderboards = onSchedule(
  { schedule: "every sunday 03:00", timeZone: "Europe/Oslo" },
  async () => {
    const db = admin.firestore();

    const destinationsSnap = await db.collection("destinations").get();
    if (destinationsSnap.empty) return;

    for (const destDoc of destinationsSnap.docs) {
      const destinationId = destDoc.id;

      const checkinsSnap = await db
        .collection("checkins")
        .where("destinationId", "==", destinationId)
        .get();

      const visitCounts = {};
      const userNames = {};
      const userPhotos = {};

      for (const checkinDoc of checkinsSnap.docs) {
        const data = checkinDoc.data();
        const userId = data.userId;
        visitCounts[userId] = (visitCounts[userId] || 0) + 1;
        userNames[userId] = data.userName;
        userPhotos[userId] = data.userPhotoUrl || null;
      }

      const rankings = Object.keys(visitCounts)
        .map((userId) => ({
          userId,
          userName: userNames[userId],
          userPhotoUrl: userPhotos[userId],
          visitCount: visitCounts[userId],
        }))
        .sort((a, b) => b.visitCount - a.visitCount);

      await db.collection("leaderboards").doc(destinationId).set({
        rankings,
        lastUpdated: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    console.log(
      `Reconciled leaderboards for ${destinationsSnap.size} destinations`
    );
  }
);

exports.cleanupExpiredNotes = onSchedule(
  { schedule: "every sunday 04:00", timeZone: "Europe/Oslo" },
  async () => {
    const db = admin.firestore();
    const oneWeekAgo = new Date();
    oneWeekAgo.setDate(oneWeekAgo.getDate() - 7);

    const expiredSnap = await db
      .collection("notes")
      .where("timestamp", "<", oneWeekAgo)
      .get();

    if (expiredSnap.empty) {
      console.log("No expired notes to clean up");
      return;
    }

    const batch = db.batch();
    for (const doc of expiredSnap.docs) {
      batch.delete(doc.ref);
    }
    await batch.commit();

    console.log(`Deleted ${expiredSnap.size} expired notes`);
  }
);
