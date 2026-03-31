const admin = require("firebase-admin");

// Initialize with default credentials (uses GOOGLE_APPLICATION_CREDENTIALS
// or the default service account if running in a GCP environment).
// For local use: set GOOGLE_APPLICATION_CREDENTIALS to your service account key file,
// or run: npx firebase login && npx firebase use <project-id>
admin.initializeApp();

const db = admin.firestore();

const destinations = [
  {
    name: "\u00c5rdalsknapen",
    description:
      "Parkering p\u00e5 Vassenden i Byglandsfjord eller Neset camping.",
    latitude: 58.674249,
    longitude: 7.84114,
    elevation: 0,
    imageUrl: "",
    tags: ["topptur", "utsikt"],
  },
  {
    name: "Dagsturhytta \u00d8yliblikk",
    description:
      "Parkering p\u00e5 \u00d8vre Slettheia eller ved Karuss. Godt merket vei og fine sherpatrapper opp til toppen.",
    latitude: 58.135731,
    longitude: 7.918821,
    elevation: 0,
    imageUrl: "",
    tags: ["topptur", "dagsturhytte", "utsikt"],
  },
  {
    name: "Indre Eigevann",
    description:
      "Fin badeplass ved Indre Eigevann. Parkering ved Klatreparken (H\u00f8yt og Lavt), p\u00e5 Hellemyr eller p\u00e5 Tinnheia.",
    latitude: 58.150137,
    longitude: 7.940443,
    elevation: 0,
    imageUrl: "",
    tags: ["badeplass", "skogstur"],
  },
  {
    name: "Odder\u00f8ya",
    description:
      "Toppen av Odder\u00f8ya. Flott utsikt over havet. Parkering p\u00e5 Odder\u00f8ya P-hus eller ved S\u00f8rlandet Klatresenter (mot betaling)",
    latitude: 58.132488,
    longitude: 8.004677,
    elevation: 0,
    imageUrl: "",
    tags: ["utsikt"],
  },
  {
    name: "Vesoldo",
    description:
      "Topptur i Kvam. Parkering p\u00e5 Byrkjenes i Strandebarm (bomvei) eller p\u00e5 Solhaug i Norheimsund (bomvei). Du m\u00e5 beregne 2-3 timer opp fra Byrkjenes.",
    latitude: 60.312319,
    longitude: 6.092033,
    elevation: 0,
    imageUrl: "",
    tags: ["topptur", "topper over 1000 moh", "utsikt"],
  },
  {
    name: "Hornelen",
    description:
      "Topptur til Europas h\u00f8yeste sj\u00f8klippe. Du kan g\u00e5 fra Berle eller fra Hunsk\u00e5r",
    latitude: 61.855817,
    longitude: 5.247349,
    elevation: 0,
    imageUrl: "",
    tags: ["topptur", "utsikt"],
  },
];

async function main() {
  console.log("Deleting all existing destinations...");
  const existing = await db.collection("destinations").get();
  const batch1 = db.batch();
  for (const doc of existing.docs) {
    batch1.delete(doc.ref);
  }
  await batch1.commit();
  console.log(`Deleted ${existing.size} destinations.`);

  console.log("Adding new destinations...");
  const batch2 = db.batch();
  for (const dest of destinations) {
    const ref = db.collection("destinations").doc();
    batch2.set(ref, dest);
  }
  await batch2.commit();
  console.log(`Added ${destinations.length} destinations.`);

  console.log("Done!");
  process.exit(0);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
