import 'package:material_ui/material_ui.dart';
import 'enemies_data.dart';

class LText {
  final String id;
  final String en;

  const LText({required this.id, required this.en});

  String of(String lang) => lang == 'en' ? en : id;
}

class StorySlide {
  final String speaker;
  final LText speakerTitle;
  final LText body;
  final String? portraitAsset;
  final bool isFourFrameStrip;
  final Color accentColor;
  final bool showBackdrop;

  const StorySlide({
    required this.speaker,
    required this.speakerTitle,
    required this.body,
    this.portraitAsset,
    this.isFourFrameStrip = false,
    this.accentColor = const Color(0xFFFFD444),
    this.showBackdrop = false,
  });
}

class StoryActDef {
  final String arenaId;
  final String actNumber;
  final LText title;
  final LText summary;
  final Color accentColor;
  final List<StorySlide> briefing;
  final List<StorySlide> epilogue;

  const StoryActDef({
    required this.arenaId,
    required this.actNumber,
    required this.title,
    required this.summary,
    required this.accentColor,
    required this.briefing,
    required this.epilogue,
  });
}

class HeroLoreDef {
  final String heroId;
  final LText origin;
  final LText story;
  final LText quote;

  const HeroLoreDef({
    required this.heroId,
    required this.origin,
    required this.story,
    required this.quote,
  });
}

class DialogueCue {
  final String speaker;
  final String text;
  final String portraitAsset;
  final bool isFourFrameStrip;
  final Color accentColor;

  const DialogueCue({
    required this.speaker,
    required this.text,
    required this.portraitAsset,
    this.isFourFrameStrip = true,
    required this.accentColor,
  });
}

// ---------------- PROLOGUE ("THE SHATTERED EMBER") ----------------

const List<StorySlide> kPrologueSlides = [
  StorySlide(
    speaker: 'CHRONICLE OF VALEN',
    speakerTitle: LText(id: 'PROLOG • MALAM EMBERFALL', en: 'PROLOGUE • THE NIGHT OF EMBERFALL'),
    body: LText(
      id: 'Seratus tahun lalu, Eternal Ember—jantung api abadi pelindung Kerajaan Valen—dihancurkan oleh Crimson Dreadlord Malakor. Langit runtuh dalam hujan bara yang dikenal sebagai Emberfall.',
      en: 'A century ago, the Eternal Ember—the undying heart of flame protecting Valen—was shattered by Crimson Dreadlord Malakor. The sky fell in a rain of ash known as the Emberfall.',
    ),
    portraitAsset: 'logo_emblem.png',
    accentColor: Color(0xFFF67E24),
    showBackdrop: true,
  ),
  StorySlide(
    speaker: 'MALAKOR',
    speakerTitle: LText(id: 'CRIMSON DREADLORD', en: 'CRIMSON DREADLORD'),
    body: LText(
      id: 'Dari abu bara yang padam, pasukan mayat hidup dan monster kegelapan bangkit menelan kerajaan. Lima serpihan suci Eternal Ember tersebar ke lima wilayah terkutuk hingga celah Abyssal Rift.',
      en: 'From the dying embers rose legions of undead and shadow beasts. Five sacred shards of the Eternal Ember scattered across five cursed realms all the way to the Abyssal Rift.',
    ),
    portraitAsset: 'enemy_boss.png',
    isFourFrameStrip: true,
    accentColor: Color(0xFFDA3038),
    showBackdrop: true,
  ),
  StorySlide(
    speaker: 'KAEL',
    speakerTitle: LText(id: 'PENYINTAS TERAKHIR', en: 'THE LAST SHARDBEARERS'),
    body: LText(
      id: 'Kini hanya tiga pewaris bara tersisa—Kael, Lyra, dan Vex. Tembus 5 babak kegelapan, bangkitkan evolusi Relic kuno, dan rebut kembali cahaya Valen!',
      en: 'Now only three shardbearers remain—Kael, Lyra, and Vex. Conquer all 5 dark acts, awaken ancient Relic evolutions, and reclaim the dawn of Valen!',
    ),
    portraitAsset: 'hero_kael.png',
    isFourFrameStrip: true,
    accentColor: Color(0xFFFFD444),
    showBackdrop: true,
  ),
];

// ---------------- 5-ACT CAMPAIGN ----------------

const List<StoryActDef> kStoryActs = [
  StoryActDef(
    arenaId: 'crypt',
    actNumber: 'ACT I',
    title: LText(id: 'Penjaga yang Gugur', en: 'The Fallen Watch'),
    summary: LText(
      id: 'Masuki Ashen Crypt (5m) untuk merebut Serpihan Pertama dari cengkeraman Bone Warden dan bayangan Malakor.',
      en: 'Descend into Ashen Crypt (5m) to reclaim the First Shard from the Bone Warden and Malakor’s vanguard.',
    ),
    accentColor: Color(0xFFF67E24),
    briefing: [
      StorySlide(
        speaker: 'KAEL',
        speakerTitle: LText(id: 'ACT I • ASHEN CRYPT', en: 'ACT I • ASHEN CRYPT'),
        body: LText(
          id: 'Makam para ksatria Valen kini dipenuhi abu dan tulang yang hidup kembali. Aku bisa merasakan denyut Serpihan Pertama di kedalaman ruang ini.',
          en: 'The tombs of Valen’s knights now stir with ash and restless bone. I can feel the First Shard pulsing deep within these halls.',
        ),
        portraitAsset: 'hero_kael.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFFF67E24),
      ),
      StorySlide(
        speaker: 'BONE WARDEN',
        speakerTitle: LText(id: 'PENJAGA MAKAM', en: 'CRYPT WARDEN'),
        body: LText(
          id: '“Tidak ada api yang boleh menyala di sini lagi! Bertahanlah 5 menit jika kau mampu—tuan kami menunggumu di ujung kegelapan.”',
          en: '“No flame shall burn in these halls again! Survive five minutes if you can—our Lord awaits at the edge of darkness.”',
        ),
        portraitAsset: 'enemy_miniboss.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFFFFB84D),
      ),
    ],
    epilogue: [
      StorySlide(
        speaker: 'ACT I COMPLETE',
        speakerTitle: LText(id: 'SERPIHAN PERTAMA DIRAIH', en: 'FIRST SHARD RECLAIMED'),
        body: LText(
          id: 'Bayangan Dreadlord di Ashen Crypt telah tumbang! Serpihan Pertama kembali bersinar hangat, dan jejak asap gelap mengarah ke utara menuju Cursed Forest.',
          en: 'The Dreadlord’s vanguard in Ashen Crypt has fallen! The First Shard blazes anew, revealing a trail of ash north into the Cursed Forest.',
        ),
        portraitAsset: 'logo_emblem.png',
        accentColor: Color(0xFFFFD444),
        showBackdrop: true,
      ),
    ],
  ),
  StoryActDef(
    arenaId: 'forest',
    actNumber: 'ACT II',
    title: LText(id: 'Bisikan Kabut Es', en: 'Whispers of Frost & Thorns'),
    summary: LText(
      id: 'Tembus Cursed Forest (5m) yang dipenuhi kawanan cepat untuk membebaskan Serpihan Kedua dari kutukan.',
      en: 'Cut through the swift swarms of Cursed Forest (5m) to break the curse sealing the Second Shard.',
    ),
    accentColor: Color(0xFF44C454),
    briefing: [
      StorySlide(
        speaker: 'LYRA',
        speakerTitle: LText(id: 'ACT II • CURSED FOREST', en: 'ACT II • CURSED FOREST'),
        body: LText(
          id: 'Dulu hutan ini tempat perlindunganku sebelum kabut Malakor membekukan akarnya. Monster di sini jauh lebih cepat—jangan pernah berhenti bergerak!',
          en: 'This forest was once my sanctuary before Malakor’s mist poisoned its roots. The swarms here move fast—never stop moving!',
        ),
        portraitAsset: 'hero_lyra.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFF56C8F0),
      ),
    ],
    epilogue: [
      StorySlide(
        speaker: 'ACT II COMPLETE',
        speakerTitle: LText(id: 'GERBANG CITADEL TERBUKA', en: 'THE CITADEL GATE OPENS'),
        body: LText(
          id: 'Kabut beracun terbelah dan Serpihan Kedua menyatu dengan Relic-mu. Di cakrawala merah menyala, benteng Obsidian Citadel menanti.',
          en: 'The poisoned mist parts as the Second Shard resonates with your Relics. On the crimson horizon looms the Obsidian Citadel.',
        ),
        portraitAsset: 'hero_lyra.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFF44C454),
        showBackdrop: true,
      ),
    ],
  ),
  StoryActDef(
    arenaId: 'citadel',
    actNumber: 'ACT III',
    title: LText(id: 'Takhta Crimson Dreadlord', en: 'Throne of the Dreadlord'),
    summary: LText(
      id: 'Serbu Obsidian Citadel (5m) untuk menumbangkan wujud fisik Crimson Dreadlord dan merebut Serpihan Ketiga.',
      en: 'Storm Obsidian Citadel (5m) to shatter the Crimson Dreadlord’s mortal vessel and claim the Third Shard.',
    ),
    accentColor: Color(0xFFDA3038),
    briefing: [
      StorySlide(
        speaker: 'VEX',
        speakerTitle: LText(id: 'ACT III • OBSIDIAN CITADEL', en: 'ACT III • OBSIDIAN CITADEL'),
        body: LText(
          id: 'Langit di atas Citadel retak oleh petir merah. Bangkitkan evolusi senjatamu—kita harus mematahkan kekuasaan Malakor di benteng ini!',
          en: 'The sky above the Citadel cracks with crimson thunder. Awaken your evolved weapons—we break Malakor’s reign inside this fortress!',
        ),
        portraitAsset: 'hero_vex.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFFA855F7),
      ),
      StorySlide(
        speaker: 'MALAKOR',
        speakerTitle: LText(id: 'CRIMSON DREADLORD', en: 'CRIMSON DREADLORD'),
        body: LText(
          id: '“Bara kecil berani menantang badai abadi? Datanglah, penyintas—biar abu tubuhmu menyuburkan takhtaku!”',
          en: '“Tiny sparks daring to defy the eternal storm? Come, survivor—let your ashes feed my throne!”',
        ),
        portraitAsset: 'enemy_boss.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFFDA3038),
      ),
    ],
    epilogue: [
      StorySlide(
        speaker: 'ACT III COMPLETE',
        speakerTitle: LText(id: 'RAHASIA BEKU TERUNGKAP', en: 'A FROZEN SECRET REVEALED'),
        body: LText(
          id: 'Tubuh baja Malakor hancur—namun jiwanya kabur menembus gerbang es menuju utara! Dua serpihan terakhir masih terperangkap di Frozen Sanctum dan Abyssal Rift.',
          en: 'Malakor’s armored vessel shatters—yet his spirit flees north through a glacial gate! Two final shards remain trapped in the Frozen Sanctum and Abyssal Rift.',
        ),
        portraitAsset: 'enemy_glacial_boss.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFF56C8F0),
        showBackdrop: true,
      ),
    ],
  ),
  StoryActDef(
    arenaId: 'sanctum',
    actNumber: 'ACT IV',
    title: LText(id: 'Kuil Es Abadi', en: 'The Frozen Sanctum'),
    summary: LText(
      id: 'Bertahan 7 menit di Frozen Sanctum dan kalahkan Glacial Sovereign untuk merebut Serpihan Keempat.',
      en: 'Survive 7 minutes in the Frozen Sanctum and vanquish the Glacial Sovereign for the Fourth Shard.',
    ),
    accentColor: Color(0xFF56C8F0),
    briefing: [
      StorySlide(
        speaker: 'LYRA',
        speakerTitle: LText(id: 'ACT IV • FROZEN SANCTUM', en: 'ACT IV • FROZEN SANCTUM'),
        body: LText(
          id: 'Hawa dingin di kuil kristal ini sanggup membekukan api sekalipun. Glacial Sovereign menjaga segel menuju Abyssal Rift—kita harus bertahan 7 menit penuh!',
          en: 'The chill inside this crystal temple freezes even fire. The Glacial Sovereign guards the seal to the Abyssal Rift—hold out for 7 full minutes!',
        ),
        portraitAsset: 'hero_lyra.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFF56C8F0),
      ),
      StorySlide(
        speaker: 'GLACIAL SOVEREIGN',
        speakerTitle: LText(id: 'PENGUASA KUIL ES', en: 'WARDEN OF ETERNAL FROST'),
        body: LText(
          id: '“Api hanya membawa kehancuran. Di dalam es abadi, tidak ada lagi rasa sakit... membekulah bersama kami!”',
          en: '“Flame brings only ruin. Within eternal frost, all suffering ends... freeze alongside us!”',
        ),
        portraitAsset: 'enemy_glacial_boss.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFF9EECFF),
      ),
    ],
    epilogue: [
      StorySlide(
        speaker: 'ACT IV COMPLETE',
        speakerTitle: LText(id: 'SEGEL ABYSSAL TERBUKA', en: 'THE ABYSSAL SEAL BREAKS'),
        body: LText(
          id: 'Mahkota es Glacial Sovereign retak dan Serpihan Keempat menyala terang di tanganmu. Di hadapanmu kini menganga retakan ungu langit: Abyssal Rift—pertarungan terakhir!',
          en: 'The Glacial Sovereign’s ice crown shatters as the Fourth Shard ignites in your grasp. Before you yawns a cosmic violet tear: the Abyssal Rift—the final battle awaits!',
        ),
        portraitAsset: 'enemy_ascended_boss.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFFE060E0),
        showBackdrop: true,
      ),
    ],
  ),
  StoryActDef(
    arenaId: 'rift',
    actNumber: 'ACT V',
    title: LText(id: 'Celah Kehampaan', en: 'The Abyssal Rift'),
    summary: LText(
      id: 'Babak Final (8m)! Hadapi Malakor Ascended di jantung Abyssal Rift untuk membuka Movie Ending & Credits!',
      en: 'Grand Finale (8m)! Confront Malakor Ascended at the heart of Abyssal Rift to unlock the Movie Ending & Credits!',
    ),
    accentColor: Color(0xFFE060E0),
    briefing: [
      StorySlide(
        speaker: 'KAEL',
        speakerTitle: LText(id: 'ACT V • BABAK FINAL', en: 'ACT V • GRAND FINALE'),
        body: LText(
          id: 'Empat serpihan telah bersatu, dan serpihan terakhir berdenyut di dada Malakor Ascended. Delapan menit menuju fajar Valen—semuanya berakhir di sini!',
          en: 'Four shards burn as one, and the fifth pulses inside Malakor Ascended. Eight minutes until the dawn of Valen—everything ends right here!',
        ),
        portraitAsset: 'hero_kael.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFFFFD444),
      ),
      StorySlide(
        speaker: 'MALAKOR ASCENDED',
        speakerTitle: LText(id: 'DEWA KEHAMPAAN', en: 'ASCENDED VOID LORD'),
        body: LText(
          id: '“Aku telah melampaui daging dan api! Jadilah saksi akhir dunia Valen di dalam Abyssal Rift!”',
          en: '“I have transcended flesh and flame alike! Witness the end of Valen within the Abyssal Rift!”',
        ),
        portraitAsset: 'enemy_ascended_boss.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFFE060E0),
      ),
    ],
    epilogue: [
      StorySlide(
        speaker: 'FINAL SCENE I',
        speakerTitle: LText(id: 'RUNTUHNYA MALAKOR ASCENDED', en: 'THE FALL OF MALAKOR ASCENDED'),
        body: LText(
          id: 'Pedang astral Malakor hancur menjadi debu bintang. Serpihan Kelima terlepas dari kehampaan, berputar kencang di udara menyatu bersama empat serpihan lain dalam ledakan cahaya keemasan.',
          en: 'Malakor’s astral blade shatters into stardust. The Fifth Shard breaks free from the void, spiraling upward to unite with its four siblings in a blinding golden Nova.',
        ),
        portraitAsset: 'enemy_ascended_boss.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFFE060E0),
        showBackdrop: true,
      ),
      StorySlide(
        speaker: 'FINAL SCENE II',
        speakerTitle: LText(id: 'KEMBALINYA ETERNAL EMBER', en: 'REBIRTH OF THE ETERNAL EMBER'),
        body: LText(
          id: 'Untuk pertama kalinya dalam seratus tahun, hujan abu Emberfall berhenti. Awan kelam terbelah di atas Ashen Crypt, Cursed Forest, dan Frozen Sanctum—menyambut matahari pagi Kerajaan Valen.',
          en: 'For the first time in a hundred years, the ash rain of Emberfall ceases. Dark clouds part over Ashen Crypt, Cursed Forest, and Frozen Sanctum—welcoming Valen’s sunrise.',
        ),
        portraitAsset: 'logo_emblem.png',
        accentColor: Color(0xFFFFD444),
        showBackdrop: true,
      ),
      StorySlide(
        speaker: 'KAEL, LYRA & VEX',
        speakerTitle: LText(id: 'FAJAR BARU VALEN', en: 'A NEW DAWN FOR VALEN'),
        body: LText(
          id: 'Berdiri di puncak menara yang kini hangat oleh cahaya Eternal Ember, Kael, Lyra, dan Vex menurunkan senjata mereka. “Api telah kembali menyala. Kerajaan Valen akhirnya bebas.”',
          en: 'Standing atop the sunlit spire warmed by the reborn Eternal Ember, Kael, Lyra, and Vex lower their weapons. “The flame burns once more. Valen is finally free.”',
        ),
        portraitAsset: 'hero_kael.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFF5CE1E6),
        showBackdrop: true,
      ),
    ],
  ),
];

const List<StorySlide> kNightmareSecretEpilogue = [
  StorySlide(
    speaker: 'SECRET NIGHTMARE EPILOGUE',
    speakerTitle: LText(id: 'EPILOG RAHASIA • NIGHTMARE', en: 'SECRET EPILOGUE • NIGHTMARE'),
    body: LText(
      id: 'Bahkan di dalam mimpi tergelap Malakor tempat pasukan kegelapan bangkit dua kali lebih ganas, apimu tak tergoyahkan. Para sejarawan Valen mencatat namamu sebagai Ascended Sovereign!',
      en: 'Even inside Malakor’s darkest nightmare where legions surge twice as fierce, your flame never wavered. Valen’s chroniclers hail you as the Ascended Sovereign!',
    ),
    portraitAsset: 'logo_emblem.png',
    accentColor: Color(0xFFE060E0),
    showBackdrop: true,
  ),
];

StoryActDef actForArena(String arenaId) {
  return kStoryActs.firstWhere((a) => a.arenaId == arenaId, orElse: () => kStoryActs.first);
}

// ---------------- HERO BACKSTORIES ----------------

const Map<String, HeroLoreDef> kHeroLore = {
  'kael': HeroLoreDef(
    heroId: 'kael',
    origin: LText(id: 'Mantan Penjaga Menara Api Valen', en: 'Former Keeper of the Valen Beacon'),
    story: LText(
      id: 'Kael adalah murid termuda Ordo Api yang berhasil menyelamatkan percikan terakhir Eternal Ember saat malam Emberfall. Tongkat apinya menyala dari tekadnya untuk menebus kegagalan malam itu.',
      en: 'Kael was the youngest acolyte of the Flame Order to salvage a dying spark on the night of Emberfall. His ember staff burns with his oath to redeem that fallen night.',
    ),
    quote: LText(
      id: '“Selama satu percikan masih menyala, kegelapan tidak akan pernah menang.”',
      en: '“As long as a single spark endures, the dark will never win.”',
    ),
  ),
  'lyra': HeroLoreDef(
    heroId: 'lyra',
    origin: LText(id: 'Pemburu Bayangan dari Hutan Utara', en: 'Shadow Ranger of the Northern Woods'),
    story: LText(
      id: 'Desa Lyra membeku dalam satu malam saat kabut Malakor menyapu Cursed Forest. Alih-alih menyerah pada dingin, ia menempa belati kristal es untuk membekukan para monster dengan kecepatan kilat.',
      en: 'Lyra’s village froze overnight when Malakor’s mist swept the Cursed Forest. Instead of yielding to the chill, she forged frost blades to outpace and freeze the horde.',
    ),
    quote: LText(
      id: '“Jangan berhenti berlari—diam berarti mati.”',
      en: '“Never stop moving—stillness is death.”',
    ),
  ),
  'vex': HeroLoreDef(
    heroId: 'vex',
    origin: LText(id: 'Cendekiawan Badai Menara Astral', en: 'Storm Scholar of the Astral Spire'),
    story: LText(
      id: 'Vex meneliti naskah terlarang tentang Chrono Tome dan evolusi Relic kuno selama puluhan tahun. Ia memanggil petir langit untuk melenyapkan ribuan musuh dalam sekejap mata.',
      en: 'Vex spent decades deciphering forbidden Chrono Tomes and ancient Relic evolutions. He calls down sky-rending lightning to scatter legions in a heartbeat.',
    ),
    quote: LText(
      id: '“Waktu dan petir tunduk pada mereka yang mengerti rahasia Relic.”',
      en: '“Time and thunder obey those who master the ancient Relics.”',
    ),
  ),
};

// ---------------- BESTIARY LORE (10 ENTRIES) ----------------

const Map<EnemyKind, LText> kBestiaryLore = {
  EnemyKind.slime: LText(
    id: 'Gumpalan racun yang lahir dari genangan hujan abu Emberfall. Lambat, tetapi mematikan saat mengepung dalam jumlah besar.',
    en: 'Toxic ooze born from pools of Emberfall ash. Slow alone, yet deadly when closing in from every side.',
  ),
  EnemyKind.bat: LText(
    id: 'Kelelawar bermata merah penghuni langit-langit makam kuno. Terbang cepat dalam kawanan untuk memutus rute pelarian penyintas.',
    en: 'Crimson-eyed bats haunting ancient crypt ceilings. They swoop in rapid flocks to cut off escape routes.',
  ),
  EnemyKind.skeleton: LText(
    id: 'Sisa-sisa ksatria penjaga Valen yang dibangkitkan oleh sihir Malakor. Masih memegang pedang berkarat demi melayani tuan barunya.',
    en: 'Remains of Valen’s fallen watchmen raised by Malakor’s curse, gripping rusted blades in unholy service.',
  ),
  EnemyKind.goblin: LText(
    id: 'Penjarah ganas dari pinggiran Cursed Forest yang terobsesi dengan koin emas dan Relic berkilau. Bergerak sangat agresif.',
    en: 'Fierce raiders from the fringes of Cursed Forest obsessed with gold and gleaming Relics. Relentlessly fast.',
  ),
  EnemyKind.mage: LText(
    id: 'Pemuja api gelap yang melontarkan bola sihir dari kejauhan. Waspadai pola tembakannya saat ruang gerak mulai sempit.',
    en: 'Dark cultists hurling arcane orbs from afar. Watch their projectiles closely when the arena grows crowded.',
  ),
  EnemyKind.golem: LText(
    id: 'Raksasa batu obsidian yang dialiri retakan magma. Memiliki ketahanan luar biasa tinggi dan menjatuhkan kristal XP besar.',
    en: 'Colossal obsidian brutes veined with glowing magma. Immensely durable, rewarding slayers with radiant XP gems.',
  ),
  EnemyKind.miniBoss: LText(
    id: 'Jenderal kerangka bermahkota emas penjaga peti Relic kuno. Mengalahkannya akan menjatuhkan Treasure Chest berisi berkah besar.',
    en: 'A gold-crowned skeletal general guarding ancient Relic vaults. Defeating it drops a multi-upgrade Treasure Chest.',
  ),
  EnemyKind.finalBoss: LText(
    id: 'Malakor dalam wujud baja Crimson Dreadlord, penghancur Eternal Ember dan penguasa Obsidian Citadel.',
    en: 'Malakor in his armored Crimson Dreadlord form, shatterer of the Eternal Ember and lord of Obsidian Citadel.',
  ),
  EnemyKind.glacialBoss: LText(
    id: 'Penjaga kuno Frozen Sanctum yang membekukan waktu demi mengurung Serpihan Keempat. Tombak kristalnya membelah ruang.',
    en: 'Ancient warden of the Frozen Sanctum who froze time to seal the Fourth Shard. Its crystal halberd cleaves the storm.',
  ),
  EnemyKind.ascendedBoss: LText(
    id: 'Wujud kosmik bersayap enam sang Malakor di jantung Abyssal Rift. Menumbangkannya mengakhiri era Emberfall selamanya.',
    en: 'Malakor’s six-winged cosmic form inside the Abyssal Rift. Vanquishing him ends the age of Emberfall forever.',
  ),
};

// ---------------- IN-RUN DYNAMIC DIALOGUE CUES ----------------

DialogueCue buildRunStartCue({
  required String heroId,
  required String heroName,
  required String heroSprite,
  required Color heroColor,
  required String arenaId,
  required String lang,
  bool nightmare = false,
}) {
  if (nightmare) {
    final nm = const LText(
      id: 'NIGHTMARE MODE! Aura kegelapan jauh lebih pekat—bertahanlah!',
      en: 'NIGHTMARE MODE! The dark aura surges twice as fierce—hold fast!',
    );
    return DialogueCue(
      speaker: heroName.toUpperCase(),
      text: nm.of(lang),
      portraitAsset: heroSprite,
      accentColor: const Color(0xFFE060E0),
    );
  }
  final line = switch (arenaId) {
    'forest' => const LText(
        id: 'Kabut semakin tebal... tetap waspada dan kumpulkan XP!',
        en: 'The mist thickens... stay sharp and gather every XP shard!',
      ),
    'citadel' => const LText(
        id: 'Inilah jantung Obsidian Citadel. Malakor akan jatuh malam ini!',
        en: 'The heart of Obsidian Citadel. Malakor falls tonight!',
      ),
    'sanctum' => const LText(
        id: 'Hawa Frozen Sanctum menusuk tulang... nyalakan api Relic!',
        en: 'Frozen Sanctum bites to the bone... ignite the Relic flames!',
      ),
    'rift' => const LText(
        id: 'Inilah Abyssal Rift—babak terakhir demi fajar Kerajaan Valen!',
        en: 'The Abyssal Rift—our final stand for the dawn of Valen!',
      ),
    _ => const LText(
        id: 'Ashen Crypt bergetar... saatnya menyalakan kembali api Valen!',
        en: 'Ashen Crypt trembles... time to rekindle the flame of Valen!',
      ),
  };
  return DialogueCue(
    speaker: heroName.toUpperCase(),
    text: line.of(lang),
    portraitAsset: heroSprite,
    accentColor: heroColor,
  );
}

DialogueCue buildMiniBossCue({required int index, required String lang}) {
  final line = index == 1
      ? const LText(
          id: '“Api kecilmu takkan melewati tempat ini! Hadapi bilahku!”',
          en: '“Your puny flame will not pass! Face my cleaver!”',
        )
      : const LText(
          id: '“Kau masih hidup?! Pasukan Dreadlord akan melumatmu habis!”',
          en: '“Still breathing?! The Dreadlord’s legion will crush you!”',
        );
  return DialogueCue(
    speaker: 'BONE WARDEN',
    text: line.of(lang),
    portraitAsset: 'enemy_miniboss.png',
    accentColor: const Color(0xFFFFB84D),
  );
}

DialogueCue buildFinalBossCue({required EnemyKind bossKind, required String lang}) {
  if (bossKind == EnemyKind.glacialBoss) {
    const line = LText(
      id: '“Akulah Glacial Sovereign! Biar kuil ini menjadi makam bekumu!”',
      en: '“I am the Glacial Sovereign! Let this sanctum become your frozen tomb!”',
    );
    return DialogueCue(
      speaker: 'GLACIAL SOVEREIGN',
      text: line.of(lang),
      portraitAsset: 'enemy_glacial_boss.png',
      accentColor: const Color(0xFF56C8F0),
    );
  }
  if (bossKind == EnemyKind.ascendedBoss) {
    const line = LText(
      id: '“MALAKOR ASCENDED TELAH TIBA! Semua serpihan api akan padam hari ini!”',
      en: '“MALAKOR ASCENDED HAS ARRIVED! Every spark of hope dies today!”',
    );
    return DialogueCue(
      speaker: 'MALAKOR ASCENDED',
      text: line.of(lang),
      portraitAsset: 'enemy_ascended_boss.png',
      accentColor: const Color(0xFFE060E0),
    );
  }
  const line = LText(
    id: '“Akulah Malakor, pembawa Emberfall! Biar dunia menyaksikan padamnya apimu!”',
    en: '“I am Malakor, bringer of Emberfall! Watch your last spark die!”',
  );
  return DialogueCue(
    speaker: 'CRIMSON DREADLORD',
    text: line.of(lang),
    portraitAsset: 'enemy_boss.png',
    accentColor: const Color(0xFFDA3038),
  );
}

DialogueCue buildEvolutionCue({
  required String heroName,
  required String heroSprite,
  required Color heroColor,
  required String evolvedWeaponName,
  required String lang,
}) {
  final text = lang == 'en'
      ? 'Ancient power awakens—$evolvedWeaponName unleashed!'
      : 'Kekuatan Relic kuno bangkit—$evolvedWeaponName terlepas!';
  return DialogueCue(
    speaker: heroName.toUpperCase(),
    text: text,
    portraitAsset: heroSprite,
    accentColor: heroColor,
  );
}
