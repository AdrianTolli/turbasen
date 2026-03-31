const admin = require("firebase-admin");
admin.initializeApp();
const db = admin.firestore();

const destinations = [
  {
    name: "Sn\u00f8fjellet",
    description: "",
    latitude: 58.5580452, longitude: 7.5220583,
    elevation: 0, imageUrl: "", tags: []
  },
  {
    name: "Flatbrehytta",
    description: "Parkering i Supphelledalen i Fj\u00e6rland",
    latitude: 61.4738432, longitude: 6.7953871,
    elevation: 0, imageUrl: "", tags: ["hytte", "utsikt"]
  },
  {
    name: "Vedafjell",
    description: "Parkering i Melshei",
    latitude: 58.8353815, longitude: 5.7906796,
    elevation: 0, imageUrl: "", tags: ["fjelltopp", "utsikt"]
  },
  {
    name: "Dalsnuten",
    description: "Parkering p\u00e5 Gramstad",
    latitude: 58.8936080, longitude: 5.7866421,
    elevation: 0, imageUrl: "", tags: ["fjelltopp", "utsikt"]
  },
  {
    name: "Hafstadfjellet",
    description: "Parkering i F\u00f8rde sentrum.",
    latitude: 61.4370055, longitude: 5.8579883,
    elevation: 0, imageUrl: "", tags: ["fjelltopp", "trapper"]
  },
  {
    name: "Ryssingen",
    description: "Du kan kj\u00f8re nesten helt frem til st\u00f8len (bomvei).",
    latitude: 60.2909954, longitude: 6.1303069,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Klepp",
    description: "Parkering lang Gr\u00f8ningsvegen.",
    latitude: 60.2525588, longitude: 5.9790509,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l", "utsikt"]
  },
  {
    name: "Fadnast\u00f8l",
    description: "Parkering p\u00e5 Byrkjenes.",
    latitude: 60.2907816, longitude: 6.0773091,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l", "skogstur", "utsikt"]
  },
  {
    name: "Linghiller",
    description: "Parkering p\u00e5 Byrkjenes",
    latitude: 60.2866784, longitude: 6.0765346,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l", "skogstur", "utsikt"]
  },
  {
    name: "Kjepsos\u00f8len",
    description: "Parkering ved \u00c5lvik skule.",
    latitude: 60.4540485, longitude: 6.4914528,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l", "utsikt"]
  },
  {
    name: "Gamlest\u00f8len",
    description: "Parkering p\u00e5 Velteplassen. F\u00f8lg vei mot Solhaug, og over p\u00e5 sti n\u00e5r du ser skilt mot st\u00f8len",
    latitude: 60.3457321, longitude: 6.1492523,
    elevation: 489, imageUrl: "", tags: ["utsikt", "st\u00f8l"]
  },
  {
    name: "Maste",
    description: "Parkering p\u00e5 Solhaug (bomvei).",
    latitude: 60.3449535, longitude: 6.1411998,
    elevation: 668, imageUrl: "", tags: ["utsikt", "fjelltopp"]
  },
  {
    name: "Aksneshella",
    description: "Parkering p\u00e5 Solhaug (bomvei)",
    latitude: 60.3306171, longitude: 6.1143101,
    elevation: 630, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Finnheller",
    description: "Parkering p\u00e5 Persl\u00e5 i T\u00f8rvikbygd.",
    latitude: 60.3240206, longitude: 6.1034891,
    elevation: 640, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Nyst\u00f8l",
    description: "Parkering p\u00e5 Solhaug (bomvei) eller ved Tordal i Strandebarm.",
    latitude: 60.3268777, longitude: 6.0870032,
    elevation: 598, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "T\u00f8rvikenuten",
    description: "",
    latitude: 60.3095436, longitude: 6.1045766,
    elevation: 1025, imageUrl: "", tags: ["fjelltopp", "utsikt", "topper over 1000 moh"]
  },
  {
    name: "Sk\u00e5rsete",
    description: "",
    latitude: 60.2846749, longitude: 6.1180438,
    elevation: 579, imageUrl: "", tags: ["st\u00f8l", "utsikt"]
  },
  {
    name: "Gjuva",
    description: "Parkering p\u00e5 Ugletveit",
    latitude: 60.2787010, longitude: 6.1086143,
    elevation: 468, imageUrl: "", tags: ["st\u00f8l", "utsikt"]
  },
  {
    name: "Olshiller",
    description: "Parkering ved eika langs Kolltveitvegen.",
    latitude: 60.2721367, longitude: 6.0924918,
    elevation: 404, imageUrl: "", tags: ["st\u00f8l", "utsikt"]
  },
  {
    name: "Fagersete",
    description: "Parkering p\u00e5 Tordal eller Byrkjenes.",
    latitude: 60.3081251, longitude: 6.0629311,
    elevation: 422, imageUrl: "", tags: ["st\u00f8l", "skogstur"]
  },
  {
    name: "Koldal",
    description: "Parkering p\u00e5 Tordal i Strandebarm.",
    latitude: 60.3131740, longitude: 6.0735146,
    elevation: 544, imageUrl: "", tags: ["st\u00f8l", "skogstur"]
  },
  {
    name: "Sjusete",
    description: "Parkering p\u00e5 Persl\u00e5",
    latitude: 60.3139587, longitude: 6.1256596,
    elevation: 368, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Osadal",
    description: "Parkering p\u00e5 Persl\u00e5",
    latitude: 60.3163372, longitude: 6.1250261,
    elevation: 361, imageUrl: "", tags: ["st\u00f8l", "skogstur"]
  },
  {
    name: "Gullfjelltoppen",
    description: "Parkering ved Gullbotn friluftsomr\u00e5de, like ved Rv. 49",
    latitude: 60.3875358, longitude: 5.5903829,
    elevation: 987, imageUrl: "", tags: ["fjelltopp", "utsikt"]
  },
  {
    name: "Redningshytten",
    description: "Parkering ved Osavatnet i Bj\u00f8rndalen. Husk parkeringsavgift. Du bruker ca. 1 time \u00e5 g\u00e5 opp til hytta.",
    latitude: 60.3693151, longitude: 5.5592915,
    elevation: 597, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Hausdalshorga",
    description: "Det er flere utgangspunkt for denne turen, men du kan eksempelvis starte fra parkeringen p\u00e5 Bontveit.",
    latitude: 60.3446459, longitude: 5.5292134,
    elevation: 772, imageUrl: "", tags: ["utsikt"]
  },
  {
    name: "Stoltzekleiven",
    description: "",
    latitude: 60.4123896, longitude: 5.3352241,
    elevation: 371, imageUrl: "", tags: ["skogstur", "trapper"]
  },
  {
    name: "Rundemanen",
    description: "",
    latitude: 60.4131587, longitude: 5.3665340,
    elevation: 568, imageUrl: "", tags: ["fjelltopp", "grussti"]
  },
  {
    name: "Fl\u00f8yen",
    description: "Ta Fl\u00f8ybanen opp, eller ta beina fatt og g\u00e5 opp Fl\u00f8ysvingene",
    latitude: 60.3945402, longitude: 5.3428468,
    elevation: 313, imageUrl: "", tags: ["utsikt", "grusvei"]
  },
  {
    name: "Skomakerdiket",
    description: "",
    latitude: 60.3954334, longitude: 5.3533806,
    elevation: 317, imageUrl: "", tags: ["grussti", "skogstur"]
  },
  {
    name: "S\u00f8re Midtfjellet",
    description: "",
    latitude: 60.3941780, longitude: 5.3592488,
    elevation: 451, imageUrl: "", tags: ["fjelltopp"]
  },
  {
    name: "Ulriken",
    description: "",
    latitude: 60.3770594, longitude: 5.3812909,
    elevation: 603, imageUrl: "", tags: ["utsikt", "fjelltopp", "hytte"]
  },
  {
    name: "Nubbevannet",
    description: "Du kan parkere p\u00e5 Nedre S\u00e6dal eller p\u00e5 Helgeseter.",
    latitude: 60.3615734, longitude: 5.3889135,
    elevation: 387, imageUrl: "", tags: ["skogstur"]
  },
  {
    name: "L\u00f8vstakken",
    description: "",
    latitude: 60.3613652, longitude: 5.3192670,
    elevation: 473, imageUrl: "", tags: ["utsikt", "fjelltopp"]
  },
  {
    name: "Storrinden",
    description: "",
    latitude: 60.3077644, longitude: 5.2497626,
    elevation: 149, imageUrl: "", tags: ["skogstur"]
  },
  {
    name: "Lyderhorn",
    description: "",
    latitude: 60.3737812, longitude: 5.2419986,
    elevation: 397, imageUrl: "", tags: ["fjelltopp", "utsikt"]
  },
  {
    name: "Eldsbu dagsturhytte",
    description: "Parkeringsplass like ved motorcrossbanen p\u00e5 Rossland. Du m\u00e5 beregne 45-60 minutter hver vei.",
    latitude: 60.5853920, longitude: 5.0530881,
    elevation: 315, imageUrl: "", tags: ["utsikt", "dagsturhytte"]
  },
  {
    name: "Brakstadfjellet",
    description: "",
    latitude: 60.5487257, longitude: 5.1285170,
    elevation: 318, imageUrl: "", tags: ["utsikt"]
  },
  {
    name: "Keiservarden",
    description: "",
    latitude: 67.3152339, longitude: 14.4788668,
    elevation: 366, imageUrl: "", tags: ["utsikt", "fjelltopp"]
  },
  {
    name: "Sn\u00f8hetta",
    description: "Parker p\u00e5 Hjerkinn og ta buss inn til Sn\u00f8heim. Herfra er det r\u00f8dmerket sti til toppen.",
    latitude: 62.3199785, longitude: 9.2674907,
    elevation: 2286, imageUrl: "", tags: ["utsikt", "topper over 2000 moh", "fjelltopp"]
  },
  {
    name: "Peer Gynt-hytta",
    description: "",
    latitude: 61.8701813, longitude: 9.6283123,
    elevation: 1103, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Br\u00e5kdalsbelgen",
    description: "",
    latitude: 61.8942760, longitude: 9.6746847,
    elevation: 1910, imageUrl: "", tags: ["fjelltopp", "utsikt", "topper over 1000 moh"]
  },
  {
    name: "Veslesmeden",
    description: "",
    latitude: 61.9164257, longitude: 9.7571929,
    elevation: 2015, imageUrl: "", tags: ["topper over 2000 moh", "fjelltopp", "utsikt"]
  },
  {
    name: "Rondslottet",
    description: "",
    latitude: 61.9148997, longitude: 9.8511491,
    elevation: 2178, imageUrl: "", tags: ["topper over 2000 moh", "utsikt", "fjelltopp"]
  },
  {
    name: "Vinjeronden",
    description: "",
    latitude: 61.9038841, longitude: 9.8487534,
    elevation: 2044, imageUrl: "", tags: ["fjelltopp", "utsikt", "topper over 2000 moh"]
  },
  {
    name: "Storronden",
    description: "",
    latitude: 61.8915306, longitude: 9.8616192,
    elevation: 2137, imageUrl: "", tags: ["fjelltopp", "utsikt", "topper over 2000 moh"]
  },
  {
    name: "Prestholtskarvet",
    description: "Du kan kj\u00f8re helt frem til Prestholtseter (bomvei). Parker her. Du kan g\u00e5 over Prestholtskarvet som en rundtur, da er turen 13 km og du m\u00e5 beregne 6 timer.",
    latitude: 60.5584281, longitude: 8.0125417,
    elevation: 1860, imageUrl: "", tags: ["fjelltopp", "utsikt", "topper over 1000 moh"]
  },
  {
    name: "Ustetind",
    description: "Parkering i Geilo sentrum. Tidsestimat opp til toppen er 3,5 time. Det er ogs\u00e5 fint \u00e5 g\u00e5 opp hit fra Tuva turisthytte, da bruker du ca. 1,5 time. Da parkerer du ved Tuva turisthytte.",
    latitude: 60.4586061, longitude: 8.0902054,
    elevation: 1376, imageUrl: "", tags: ["topper over 1000 moh", "utsikt", "fjelltopp"]
  },
  {
    name: "Bjordalss\u00f8lan",
    description: "Parkering ved \u00c5an turisthytte eller Tuva turisthytte.",
    latitude: 60.3987346, longitude: 8.0673521,
    elevation: 1130, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Bjordalsh\u00f8gdin",
    description: "",
    latitude: 60.4085407, longitude: 8.0626238,
    elevation: 1282, imageUrl: "", tags: ["fjelltopp", "topper over 1000 moh"]
  },
  {
    name: "Sandhaug turisthytte",
    description: "Parkering ved Trondsbu. 3 timers gange inn til hytta",
    latitude: 60.1842258, longitude: 7.4807929,
    elevation: 1247, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Appelsinhytta",
    description: "",
    latitude: 60.5704991, longitude: 7.4869210,
    elevation: 1353, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Jonsknuten",
    description: "",
    latitude: 59.6710329, longitude: 9.5221484,
    elevation: 900, imageUrl: "", tags: ["fjelltopp"]
  },
  {
    name: "Knutehytta",
    description: "",
    latitude: 59.6726802, longitude: 9.5392489,
    elevation: 718, imageUrl: "", tags: ["hytte"]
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
