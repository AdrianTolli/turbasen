const admin = require("firebase-admin");
admin.initializeApp();
const db = admin.firestore();

function flattenTags(tags) {
  if (!Array.isArray(tags)) return [];
  const result = [];
  for (const t of tags) {
    if (Array.isArray(t)) {
      result.push(...t.filter((s) => typeof s === "string"));
    } else if (typeof t === "string") {
      result.push(t);
    }
  }
  return [...new Set(result)]; // deduplicate
}

async function reverseGeocode(lat, lng) {
  const url = `https://nominatim.openstreetmap.org/reverse?format=json&lat=${lat}&lon=${lng}&zoom=10&addressdetails=1`;
  const res = await fetch(url, {
    headers: { "User-Agent": "Turbasen-App/1.0" },
  });
  if (!res.ok) return null;
  const data = await res.json();
  return data.address?.county || data.address?.state || null;
}

async function main() {
  console.log("Fetching all destinations...");
  const snapshot = await db.collection("destinations").get();
  console.log(`Found ${snapshot.size} destinations.`);

  let updated = 0;
  for (const doc of snapshot.docs) {
    const data = doc.data();
    const rawTags = data.tags || [];
    const tags = flattenTags(rawTags);

    const fylke = await reverseGeocode(data.latitude, data.longitude);
    if (!fylke) {
      console.log(`  ${data.name}: could not determine fylke`);
      // Still fix broken tags if needed
      if (JSON.stringify(rawTags) !== JSON.stringify(tags)) {
        await db.collection("destinations").doc(doc.id).update({ tags });
        console.log(`  ${data.name}: fixed nested tags`);
      }
      continue;
    }

    const fylkeLower = fylke.toLowerCase();
    if (tags.map((t) => t.toLowerCase()).includes(fylkeLower)) {
      console.log(`  ${data.name}: already has tag "${fylke}"`);
      // Still fix broken tags if needed
      if (JSON.stringify(rawTags) !== JSON.stringify(tags)) {
        await db.collection("destinations").doc(doc.id).update({ tags });
        console.log(`  ${data.name}: fixed nested tags`);
      }
      continue;
    }

    tags.push(fylke);
    await db.collection("destinations").doc(doc.id).update({ tags });
    updated++;
    console.log(`  ${data.name}: added "${fylke}"`);

    // Rate limit: Nominatim allows 1 request per second
    await new Promise((r) => setTimeout(r, 1100));
  }

  console.log(`\nDone! Updated ${updated} destinations with fylke tags.`);
  process.exit(0);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
