const admin = require("firebase-admin");
admin.initializeApp();
const db = admin.firestore();

const destinations = [
  {
    name: "Anstens Fyr",
    description: "Du kan parkere p\u00e5 friomr\u00e5det p\u00e5 Flekker\u00f8ya. Det er ogs\u00e5 noen f\u00e5 plasser langs veien ved Belteviga. Parkerer du i Belteviga er det ca. 3 km tur/retur.",
    latitude: 58.059485, longitude: 7.971667,
    elevation: 0, imageUrl: "", tags: ["utsikt", "lettg\u00e5tt"]
  },
  {
    name: "Daudmannsholmen",
    description: "Parkering p\u00e5 Friomr\u00e5de p\u00e5 Flekker\u00f8y. Fin grusvei ut til den gamle bunkersen p\u00e5 holmen. Mulig \u00e5 komme frem med vogn/rullestol, men det er en bratt bakke p\u00e5 turen.",
    latitude: 58.062317, longitude: 7.991660,
    elevation: 0, imageUrl: "", tags: ["utsikt", "lettg\u00e5tt", "grussti"]
  },
  {
    name: "Veden i Voie",
    description: "Parkering p\u00e5 Kroodden i M\u00f8vik. Her er det en stor parkering til h\u00f8yre for veien n\u00e5r du kj\u00f8rer mot M\u00f8vik fort. Det tar ca 30 minutter \u00e5 g\u00e5 til toppen.",
    latitude: 58.089303, longitude: 7.949630,
    elevation: 0, imageUrl: "", tags: ["utsikt", "lettg\u00e5tt"]
  },
  {
    name: "Buvannet",
    description: "Parkering ved Voie Grendehus/Voiebyen skole. G\u00e5 forbi skolen og f\u00f8lg lysl\u00f8ypa til du kommer til Buvannet",
    latitude: 58.096165, longitude: 7.945323,
    elevation: 0, imageUrl: "", tags: ["skogstur", "lysl\u00f8ype", "grussti"]
  },
  {
    name: "Hellemyr Lysl\u00f8ype",
    description: "Parkering ved Hellemyr kirke. Lysl\u00f8ypa er 3 km og du bruker 1 time p\u00e5 runden. Noen bratte partier, men er fullt mulig \u00e5 g\u00e5 med vogn eller rullestol",
    latitude: 58.151013, longitude: 7.905334,
    elevation: 0, imageUrl: "", tags: ["skogstur", "lysl\u00f8ype"]
  },
  {
    name: "S\u00f8sterhytta",
    description: "Parkering p\u00e5 Dale. Det er 1 km inn til hytta, og du m\u00e5 beregne 20-30 minutters gange.",
    latitude: 58.907265, longitude: 5.777278,
    elevation: 0, imageUrl: "", tags: ["lettg\u00e5tt", "dagsturhytte"]
  },
  {
    name: "Melderskin",
    description: "Parkering \u00f8verst p\u00e5 Melsvegen i Rosendal. Turen er bratt og lang, og du m\u00e5 beregene 8-9 timer tur/retur.",
    latitude: 60.005871, longitude: 6.084039,
    elevation: 0, imageUrl: "", tags: ["fjelltopp", "utsikt", "topper over 1000 moh"]
  },
  {
    name: "Buarbreen",
    description: "Parkering p\u00e5 Buer (150 kr). Herfra bruker du 1,5 time inn til Buarbreen.",
    latitude: 60.042360, longitude: 6.440218,
    elevation: 0, imageUrl: "", tags: ["lettg\u00e5tt"]
  },
  {
    name: "Dagsturhytta Knibenro",
    description: "Parkering p\u00e5 Kaldvell i Lillesand. Herfra er det 30 minutter \u00e5 g\u00e5 inn til hytta.",
    latitude: 58.284760, longitude: 8.407307,
    elevation: 0, imageUrl: "", tags: ["dagsturhytte", "utsikt", "skogstur"]
  },
  {
    name: "Aurebu Dagsturhytte",
    description: "Parkering i n\u00e6rheten av Aurebekk Gartneri. Du bruker ca. 30 minutter inn til hytta.",
    latitude: 58.053460, longitude: 7.529203,
    elevation: 0, imageUrl: "", tags: ["dagsturhytte"]
  },
  {
    name: "Sherpahytta Dagsturhytte",
    description: "Parkering finner du i n\u00e6rheten av Lyngdal Helsehus. Det tar 30 minutter \u00e5 g\u00e5 opp til hytta.",
    latitude: 58.132385, longitude: 7.072230,
    elevation: 0, imageUrl: "", tags: ["dagsturhytte", "utsikt"]
  },
  {
    name: "Havblikk Dagsturhytte",
    description: "Parkering ved avkj\u00f8ringen til Loshavn i Farsund. Grusvei frem til hytta som er tilrettelagt for rullestol og vogn. Turen tar 30 minutter hver vei.",
    latitude: 58.065072, longitude: 6.808809,
    elevation: 0, imageUrl: "", tags: ["dagsturhytte", "utsikt", "tilrettelagt"]
  },
  {
    name: "Lomsesanden",
    description: "Stor parkering i n\u00e6rheten av stranden. Liten g\u00e5tur ned til selve stranda.",
    latitude: 58.065459, longitude: 6.793261,
    elevation: 0, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Hanangersanden",
    description: "Parkering ved Haviksanden",
    latitude: 58.069764, longitude: 6.714801,
    elevation: 0, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Vetlevardhytto Dagsturhytte",
    description: "Dagsturhytta i Eikelandsosen. Parkering ved Fjorden Arena. Beregn 45-60 minutters gange opp til hytta.",
    latitude: 60.254926, longitude: 5.762418,
    elevation: 0, imageUrl: "", tags: ["dagsturhytte", "skogstur", "utsikt"]
  },
  {
    name: "Prestakvilet Dagsturhytte",
    description: "Parkering ved \u00c5dland kyrkje i Samnanger. Det tar 30-45 minutter \u00e5 g\u00e5 inn til hytta.",
    latitude: 60.383050, longitude: 5.710995,
    elevation: 0, imageUrl: "", tags: ["dagsturhytte", "skogstur"]
  },
  {
    name: "Kvilekroken Dagsturhytte",
    description: "Parkering p\u00e5 Solhaug (bomvei). Det tar 45 min \u2013 1 time opp til hytta.",
    latitude: 60.348797, longitude: 6.121722,
    elevation: 0, imageUrl: "", tags: ["dagsturhytte"]
  },
  {
    name: "Vardetangen Dagsturhytte",
    description: "Det er tilrettelagt for parkering rett ovenfor Vardetangen kai. Det tar 15-30 minutter \u00e5 g\u00e5 p\u00e5 fin grussti inn til hytta.",
    latitude: 60.809556, longitude: 4.946316,
    elevation: 0, imageUrl: "", tags: ["tilrettelagt", "grussti", "dagsturhytte"]
  },
  {
    name: "Vetehytta Dagsturhytte",
    description: "Parkering p\u00e5 Grotlesanden. Beregn 1,5 timer opp.",
    latitude: 61.860179, longitude: 4.852687,
    elevation: 0, imageUrl: "", tags: ["dagsturhytte", "utsikt"]
  },
  {
    name: "Dosabu",
    description: "Parkering p\u00e5 Nesje. Det tar 1,5-2 timer \u00e5 g\u00e5 opp. V\u00e5tt terreng, s\u00e5 man b\u00f8r ha gode sko.",
    latitude: 61.794277, longitude: 4.811166,
    elevation: 0, imageUrl: "", tags: ["utsikt", "hytte"]
  },
  {
    name: "Dalamot",
    description: "Parkering p\u00e5 Byrkjeland eller ved Norheimsund Friskule (utenfor skoletid). Fra Byrkjeland er det grusvei og tilrettelagt for vogn/rullestol.",
    latitude: 60.337942, longitude: 6.189076,
    elevation: 0, imageUrl: "", tags: ["skogstur"]
  },
  {
    name: "Tj\u00f8nshaugtj\u00f8rn",
    description: "Parkering \u00f8verst i Breimyr\u00e5sen. Ca 30-40 minutters gange.",
    latitude: 60.336629, longitude: 6.167397,
    elevation: 0, imageUrl: "", tags: ["skogstur"]
  },
  {
    name: "Sl\u00e5ttenuten",
    description: "",
    latitude: 60.330487, longitude: 6.131644,
    elevation: 0, imageUrl: "", tags: ["utsikt", "fjelltopp"]
  },
  {
    name: "Kvinen",
    description: "DNT hytte i Sirdalsheiene. Parkering p\u00e5 Donsen \u00f8verst i Soleheimsdalen (parkeringsavgift). Det er 7 km og tar 2 timer inn til hytta.",
    latitude: 58.879203, longitude: 7.064324,
    elevation: 0, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Raud\u00e5knuten",
    description: "Parkering p\u00e5 Neset.",
    latitude: 58.892199, longitude: 6.888422,
    elevation: 0, imageUrl: "", tags: ["fjelltopp"]
  },
  {
    name: "Hilleknuten",
    description: "Parkering ved Fidjeland Skisenter.",
    latitude: 58.979640, longitude: 6.968062,
    elevation: 0, imageUrl: "", tags: ["topper over 1000 moh", "fjelltopp"]
  },
  {
    name: "Hovsknuten",
    description: "Parkering \u00f8verst i Josdal",
    latitude: 58.728640, longitude: 6.855077,
    elevation: 0, imageUrl: "", tags: ["fjelltopp", "utsikt"]
  },
  {
    name: "Myren G\u00e5rd",
    description: "F\u00f8lg skilting til Myren g\u00e5rd.",
    latitude: 58.132971, longitude: 7.969291,
    elevation: 0, imageUrl: "", tags: ["lettg\u00e5tt", "tilrettelagt"]
  },
  {
    name: "Sloaros",
    description: "DNT-hytte p\u00e5 Hovden. Parkering ved Hovden skisenter. Du kan ta trekket opp og derfra g\u00e5 videre inn til hytta. Totalt 12 km hver vei.",
    latitude: 59.646592, longitude: 7.258571,
    elevation: 0, imageUrl: "", tags: ["hytter"]
  },
  {
    name: "Galten",
    description: "Parkering p\u00e5 Lundane, nord for Hovden Hyttegrend.",
    latitude: 59.574942, longitude: 7.452326,
    elevation: 0, imageUrl: "", tags: ["topper over 1000 moh"]
  },
  {
    name: "Hovdenut",
    description: "Dagsturhytte p\u00e5 Hovden. Parkering i Hovden sentrum. Turen tar 45 min \u2013 1 time opp.",
    latitude: 59.564791, longitude: 7.327972,
    elevation: 0, imageUrl: "", tags: ["hytte", "topper over 1000 moh"]
  },
  {
    name: "Tj\u00f8rnbrotbu",
    description: "DNT hytte p\u00e5 Hovden. Parkering ved Hovden Fjellstoge. Turen tar 3-4 timer hver vei.",
    latitude: 59.537214, longitude: 7.520295,
    elevation: 0, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Berdalsbu",
    description: "Parkering i Berdalen. Det tar 2 timer \u00e5 g\u00e5 inn til hytta.",
    latitude: 59.443315, longitude: 7.508563,
    elevation: 0, imageUrl: "", tags: ["hytte"]
  },
  {
    name: "Nordlysobservatoriet Haldde",
    description: "Parkering i K\u00e5fjord. 3 timers gange p\u00e5 kjerrevei opp til toppen.",
    latitude: 69.938882, longitude: 22.922491,
    elevation: 0, imageUrl: "", tags: ["hytte", "utsikt"]
  },
  {
    name: "Komsatoppen",
    description: "Parkering i n\u00e6rheten av Komsa skole. Herfra er det 40-50 minutters gange til toppen.",
    latitude: 69.984028, longitude: 23.283597,
    elevation: 0, imageUrl: "", tags: ["hytte", "utsikt"]
  },
  {
    name: "Offers\u00f8ykammen",
    description: "Parkering p\u00e5 Skreda langs E10. Turen opp tar 1 time.",
    latitude: 68.161227, longitude: 13.501915,
    elevation: 0, imageUrl: "", tags: ["fjelltopp"]
  },
  {
    name: "Sp\u00e5tind",
    description: "Det er flere ruter opp til toppen, men den korteste er fra Gammals\u00e6tra. Her er det stor, gratis parkeringsplass.",
    latitude: 61.076943, longitude: 9.789168,
    elevation: 0, imageUrl: "", tags: ["topper over 1000 moh", "hytter"]
  },
  {
    name: "Frognerparken",
    description: "Sjekkpunktet ligger ved Monolitten i Frognerparken.",
    latitude: 59.927669, longitude: 10.698879,
    elevation: 0, imageUrl: "", tags: ["lettg\u00e5tt"]
  },
  {
    name: "Stol",
    description: "Parkeringsplass ligger rett ved Riksvei 9. Nord for Valle sentrum kommer du til en Veistasjon, og rett etter dette kommer en avstikker til venstre. Her er det god plass til \u00e5 parkere flere biler.",
    latitude: 59.250855, longitude: 7.522620,
    elevation: 0, imageUrl: "", tags: ["topper over 1000 moh", "fjelltopp"]
  },
  {
    name: "Knabenr\u00f8ysa",
    description: "Parkering p\u00e5 Knaben.",
    latitude: 58.670749, longitude: 7.159354,
    elevation: 0, imageUrl: "", tags: []
  },
  {
    name: "Bitihorn",
    description: "Parkeringsplass ved Bygdinvegen. Turen beregnes til 1,5 time hver vei.",
    latitude: 61.294443, longitude: 8.798977,
    elevation: 0, imageUrl: "", tags: ["topper over 1000 moh", "fjelltopp"]
  },
  {
    name: "Fannar\u00e5ki",
    description: "Start fra Turtagr\u00f8.",
    latitude: 61.516114, longitude: 7.907074,
    elevation: 0, imageUrl: "", tags: ["topper over 2000 moh", "fjelltopp", "hytter"]
  },
  {
    name: "Erviksanden",
    description: "Parkering ved Ervik kyrkje.",
    latitude: 62.165751, longitude: 5.113127,
    elevation: 0, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Hoddevik",
    description: "Fin strand i Hoddevik.",
    latitude: 62.123232, longitude: 5.160985,
    elevation: 0, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Refviksanden",
    description: "",
    latitude: 62.002714, longitude: 5.084830,
    elevation: 0, imageUrl: "", tags: ["strandtur"]
  },
  {
    name: "Samlen",
    description: "Det er opparbeidet parkering for turen. Du kj\u00f8rer av ved skilt mot \u0022Hardanger kulturgalleri\u0022. Det er ogs\u00e5 fine sherpatrapper p\u00e5 veien opp",
    latitude: 60.359663, longitude: 6.379677,
    elevation: 0, imageUrl: "", tags: ["fjelltopp", "trapper"]
  },
  {
    name: "Vatnasete",
    description: "Parkering p\u00e5 V\u00e5rhaug i Herand (bomvei).",
    latitude: 60.345634, longitude: 6.465213,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Gullbergnotten",
    description: "Parkering i Selsvik. Det st\u00e5r informasjonstavle om turen her.",
    latitude: 60.287653, longitude: 6.273717,
    elevation: 0, imageUrl: "", tags: ["utsikt"]
  },
  {
    name: "M\u00f8dal",
    description: "Parkering i Furedalen eller ved starten av M\u00f8dalsvegen. Det er grusvei hele veien opp, passer for rullestol og barnevogn.",
    latitude: 60.349533, longitude: 5.974215,
    elevation: 0, imageUrl: "", tags: ["tilrettelagt", "grusvei", "st\u00f8l"]
  },
  {
    name: "Fossdal",
    description: "Parkering ved Furedalen Alpinanlegg.",
    latitude: 60.359867, longitude: 5.957788,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Bj\u00f8rkeveten",
    description: "Parkering p\u00e5 Bj\u00f8rke. F\u00f8lg taktorvei mot Nyasete og ta deretter av p\u00e5 sti ut mot Bj\u00f8rkeveten.",
    latitude: 60.403267, longitude: 6.327128,
    elevation: 0, imageUrl: "", tags: ["utsikt", "fjelltopp"]
  },
  {
    name: "Stavdal",
    description: "Parkering p\u00e5 Bj\u00f8rke. F\u00f8lg vei mot Nyasete og deretter videre mot Stavdal.",
    latitude: 60.422203, longitude: 6.316806,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l", "skogstur"]
  },
  {
    name: "Syrdal",
    description: "Parkering p\u00e5 Bj\u00f8rke.",
    latitude: 60.420269, longitude: 6.296133,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l", "skogstur"]
  },
  {
    name: "Nyasete",
    description: "Parkering p\u00e5 Bj\u00f8rke.",
    latitude: 60.408033, longitude: 6.300838,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l", "skogstur"]
  },
  {
    name: "Bj\u00f8lvesete",
    description: "F\u00f8lg skogsveien fra Krokatveit opp til parkering.",
    latitude: 60.424429, longitude: 6.353819,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l", "skogstur"]
  },
  {
    name: "H\u00e5sete",
    description: "Parkering i Fitjadalen. F\u00f8lg r\u00f8dmerket sti mot Skrott.",
    latitude: 60.442915, longitude: 6.154643,
    elevation: 0, imageUrl: "", tags: ["st\u00f8l"]
  },
  {
    name: "Breidablik",
    description: "Parkering i Fitjadalen. F\u00f8lg merket sti til Breidablik. Turen tar 2 timer opp.",
    latitude: 60.466019, longitude: 6.125669,
    elevation: 0, imageUrl: "", tags: ["hytte"]
  },
];

async function main() {
  console.log(`Adding ${destinations.length} destinations...`);

  // Firestore batches support max 500 operations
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
