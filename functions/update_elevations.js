const admin = require("firebase-admin");
admin.initializeApp();
const db = admin.firestore();

async function fetchElevations(locations) {
  // Open Elevation API accepts batch requests
  const url = "https://api.open-elevation.com/api/v1/lookup";
  const body = JSON.stringify({
    locations: locations.map((l) => ({ latitude: l.lat, longitude: l.lng })),
  });

  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body,
  });

  if (!res.ok) {
    throw new Error(`API returned ${res.status}: ${await res.text()}`);
  }

  const data = await res.json();
  return data.results.map((r) => r.elevation);
}

async function main() {
  console.log("Fetching all destinations from Firestore...");
  const snapshot = await db.collection("destinations").get();

  const toUpdate = [];
  for (const doc of snapshot.docs) {
    const data = doc.data();
    if (data.elevation === 0 || data.elevation === undefined) {
      toUpdate.push({
        id: doc.id,
        name: data.name,
        lat: data.latitude,
        lng: data.longitude,
      });
    }
  }

  if (toUpdate.length === 0) {
    console.log("All destinations already have elevation data.");
    process.exit(0);
  }

  console.log(`Found ${toUpdate.length} destinations with elevation 0.`);
  console.log("Fetching elevations from Open Elevation API...");

  // Process in batches of 50 to avoid overwhelming the API
  const batchSize = 50;
  for (let i = 0; i < toUpdate.length; i += batchSize) {
    const batch = toUpdate.slice(i, i + batchSize);
    const elevations = await fetchElevations(batch);

    for (let j = 0; j < batch.length; j++) {
      const dest = batch[j];
      const elevation = Math.round(elevations[j]);
      console.log(`  ${dest.name}: ${elevation} moh`);
      await db.collection("destinations").doc(dest.id).update({ elevation });
    }

    // Small delay between batches
    if (i + batchSize < toUpdate.length) {
      await new Promise((r) => setTimeout(r, 1000));
    }
  }

  console.log(`\nUpdated ${toUpdate.length} destinations with elevation data.`);
  process.exit(0);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
