const admin = require("firebase-admin");
admin.initializeApp();
const db = admin.firestore();

const destinations = [
  {
    name: "Eidsveden",
    description: "Parkering ved infoskilt som er mellom Vigebo og Salthaug. Distanse til toppen er 2 km. Du m\u00e5 beregne 30 minutter opp.",
    latitude: 58.0367774, longitude: 7.6516532,
    elevation: 129, imageUrl: "", tags: ["utsikt", "fjelltopp"]
  },
  {
    name: "Kua",
    description: "Parkering ved Vassmyra ungdomsskole. Distanse er 3 km.",
    latitude: 58.0212704, longitude: 7.4866520,
    elevation: 119, imageUrl: "", tags: ["fjelltopp", "skogstur", "utsikt"]
  },
  {
    name: "Uranienborg",
    description: "Fint utsiktspunkt over Mandal sentrum. Parker i sentrum og f\u00f8lg trapper opp til toppen",
    latitude: 58.0284553, longitude: 7.4526893,
    elevation: 62, imageUrl: "", tags: ["trapper", "utsikt"]
  },
  {
    name: "Kanelstranda",
    description: "Parkering p\u00e5 Furulunden friomr\u00e5de.",
    latitude: 58.0149943, longitude: 7.4368428,
    elevation: 2, imageUrl: "", tags: ["strandtur", "grusvei"]
  },
  {
    name: "Hobdeheia",
    description: "Parkering ved Furulunden friomr\u00e5de",
    latitude: 58.0173156, longitude: 7.4429309,
    elevation: 55, imageUrl: "", tags: ["utsikt"]
  },
  {
    name: "Langestranda",
    description: "Parkering ved Furulunden friomr\u00e5de",
    latitude: 58.0221683, longitude: 7.4324845,
    elevation: 0, imageUrl: "", tags: ["strandtur", "grusvei"]
  },
  {
    name: "Flovarden",
    description: "Parkering p\u00e5 H\u00e5land i Mandal (Gjervoldstadveien).",
    latitude: 58.0510625, longitude: 7.4677590,
    elevation: 199, imageUrl: "", tags: ["utsikt", "skogstur"]
  },
  {
    name: "Tjortedal",
    description: "Det finnes en liten parkeringsplass nord for Nyvoll, langs Mandalselva. Turen opp til DNT hytta tar 30 minutter.",
    latitude: 58.0521816, longitude: 7.4816142,
    elevation: 86, imageUrl: "", tags: ["hytte", "skogstur"]
  },
  {
    name: "Herst\u00f8l",
    description: "Parkering ved Lindesneshallen.",
    latitude: 58.0722259, longitude: 7.3148741,
    elevation: 85, imageUrl: "", tags: ["grusvei", "st\u00f8l"]
  },
  {
    name: "Fl\u00f8yheia",
    description: "Parkering ved Lindesneshallen",
    latitude: 58.0659649, longitude: 7.2966417,
    elevation: 157, imageUrl: "", tags: ["skogstur", "utsikt"]
  },
  {
    name: "Kongskniben",
    description: "Parkering ved Lindesneshallen",
    latitude: 58.0712309, longitude: 7.3065376,
    elevation: 114, imageUrl: "", tags: ["fjelltopp", "skogstur"]
  },
  {
    name: "Fl\u00f8yheia (Vigeland)",
    description: "",
    latitude: 58.0878109, longitude: 7.3017569,
    elevation: 110, imageUrl: "", tags: ["utsikt", "fjelltopp"]
  },
  {
    name: "Kjerringheia",
    description: "",
    latitude: 58.0503280, longitude: 7.2567426,
    elevation: 143, imageUrl: "", tags: ["utsikt", "skogstur"]
  },
  {
    name: "Mollsheia",
    description: "",
    latitude: 58.0382600, longitude: 7.2664600,
    elevation: 123, imageUrl: "", tags: ["skogstur", "utsikt"]
  },
  {
    name: "Draiet strand",
    description: "",
    latitude: 58.0312291, longitude: 7.2645503,
    elevation: 0, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Bakkanosi",
    description: "Parkering i Jordalen.",
    latitude: 60.9119482, longitude: 6.8453226,
    elevation: 1397, imageUrl: "", tags: ["fjelltopp", "utsikt"]
  },
  {
    name: "Breiskrednosi",
    description: "",
    latitude: 60.9439258, longitude: 6.8734159,
    elevation: 1188, imageUrl: "", tags: ["fjelltopp", "utsikt"]
  },
  {
    name: "Gaukhei",
    description: "DNT hytte i Sirdalsheiene. Du kan komme til hytta b\u00e5de fra Bortelid, Ljosland, Langeid i Setesdal eller Suleskar",
    latitude: 58.9160799, longitude: 7.3058689,
    elevation: 833, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Josephsbu",
    description: "Adkomst fra Sirdal eller Ljosland",
    latitude: 58.8786665, longitude: 7.2057843,
    elevation: 882, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Spornes",
    description: "Rullesteinstrand p\u00e5 Tr\u00f8m\u00f8ya i Arendal.",
    latitude: 58.4439339, longitude: 8.8604924,
    elevation: 11, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Krossen",
    description: "Strandtur i n\u00e6rheten av Hove camping",
    latitude: 58.4328026, longitude: 8.8260360,
    elevation: 4, imageUrl: "", tags: ["tilrettelagt", "strandtur"]
  },
  {
    name: "Briksdalsbreen",
    description: "Parkering ved Briksdalsbre Fjellstove. Fin grusvei opp til vannet ved breen.",
    latitude: 61.6643104, longitude: 6.8590788,
    elevation: 350, imageUrl: "", tags: ["grusvei"]
  },
  {
    name: "Oldeskaret",
    description: "Tur som g\u00e5r fra Briksdalsbre Fjellstove, over Oldeskaret til H\u00f8yset i Stardalen.",
    latitude: 61.6621155, longitude: 6.7710945,
    elevation: 1090, imageUrl: "", tags: []
  },
  {
    name: "Flatsteinbu",
    description: "",
    latitude: 61.6957962, longitude: 6.8770420,
    elevation: 1268, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Kvamss\u00e6tra",
    description: "",
    latitude: 61.7008483, longitude: 6.8347176,
    elevation: 570, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Utforsetra",
    description: "",
    latitude: 61.7060240, longitude: 6.8316053,
    elevation: 522, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Sk\u00e5lat\u00e5rnet",
    description: "Parkering ved Loelva",
    latitude: 61.8683573, longitude: 6.9655856,
    elevation: 1834, imageUrl: "", tags: ["fjelltopp", "utsikt", "hytte"]
  },
  {
    name: "Hoven",
    description: "",
    latitude: 61.8854356, longitude: 6.8334240,
    elevation: 1005, imageUrl: "", tags: ["utsikt", "grusvei"]
  },
  {
    name: "Skuggenatten",
    description: "",
    latitude: 59.0065328, longitude: 8.5015025,
    elevation: 706, imageUrl: "", tags: ["utsikt", "fjelltopp"]
  },
  {
    name: "Rimstigen",
    description: "",
    latitude: 60.9241610, longitude: 6.8487128,
    elevation: 715, imageUrl: "", tags: []
  },
  {
    name: "Aokanbu dagsturhytte",
    description: "Parkering ved Eidfjord gamle kyrkje. 20-30 minutters gange opp til hytta. Fin grusvei nesten helt opp til hytta.",
    latitude: 60.4549596, longitude: 7.0830099,
    elevation: 150, imageUrl: "", tags: ["grusvei", "dagsturhytte"]
  },
  {
    name: "Hereidsanden",
    description: "",
    latitude: 60.4594808, longitude: 7.0974257,
    elevation: 20, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Trollpikken",
    description: "Parkering ved Hornnesvatnet. God parkeringsplass. Du bruker 30-40 min \u00e5 g\u00e5 inn til turm\u00e5let.",
    latitude: 58.4695864, longitude: 6.0802223,
    elevation: 187, imageUrl: "", tags: []
  },
  {
    name: "Tvitj\u00f8rn dagsturhytte",
    description: "",
    latitude: 58.5079460, longitude: 5.8480591,
    elevation: 87, imageUrl: "", tags: ["dagsturhytte", "grusvei"]
  },
  {
    name: "Ognasanden",
    description: "",
    latitude: 58.5121710, longitude: 5.7957557,
    elevation: 0, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Holmasanden",
    description: "",
    latitude: 58.5237575, longitude: 5.7796247,
    elevation: 0, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Brusanden",
    description: "",
    latitude: 58.5356659, longitude: 5.7479326,
    elevation: 7, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Synesvarden",
    description: "Parkering ved Holmavatnet.",
    latitude: 58.6174460, longitude: 5.8142409,
    elevation: 359, imageUrl: "", tags: []
  },
  {
    name: "Steinkjerringa",
    description: "Parkering ved Holmavatnet",
    latitude: 58.5998694, longitude: 5.7865945,
    elevation: 257, imageUrl: "", tags: []
  },
];

async function main() {
  console.log(`Adding ${destinations.length} destinations...`);

  for (let i = 0; i < destinations.length; i += 500) {
    const batch = db.batch();
    const chunk = destinations.slice(i, i + 500);
    for (const dest of chunk) {
      const ref = db.collection("destinations").doc();
      batch.set(ref, dest);
    }
    await batch.commit();
    console.log(`Committed batch ${Math.floor(i / 500) + 1}`);
  }

  console.log("Done!");
  process.exit(0);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
