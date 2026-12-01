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
      id: 'Dari abu bara yang padam, pasukan mayat hidup dan monster kegelapan bangkit menelan kerajaan. Tiga serpihan suci Eternal Ember tersebar ke wilayah terkutuk dan dijaga para jenderal kegelapan.',
      en: 'From the dying embers rose legions of the undead and shadow beasts. Three sacred shards of the Eternal Ember scattered across cursed lands, guarded by Malakor’s dread wardens.',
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
      id: 'Kini hanya tiga pewaris bara tersisa—Kael, Lyra, dan Vex. Bertahanlah melewati malam terkutuk, bangkitkan evolusi Relic kuno, dan rebut kembali cahaya Valen!',
      en: 'Now only three shardbearers remain—Kael, Lyra, and Vex. Survive the cursed night, awaken ancient Relic evolutions, and reclaim the light of Valen!',
    ),
    portraitAsset: 'hero_kael.png',
    isFourFrameStrip: true,
    accentColor: Color(0xFFFFD444),
    showBackdrop: true,
  ),
];

// ---------------- 3-ACT CAMPAIGN ----------------

const List<StoryActDef> kStoryActs = [
  StoryActDef(
    arenaId: 'crypt',
    actNumber: 'ACT I',
    title: LText(id: 'Penjaga yang Gugur', en: 'The Fallen Watch'),
    summary: LText(
      id: 'Masuki Ashen Crypt untuk merebut Serpihan Pertama dari cengkeraman Bone Warden dan bayangan Malakor.',
      en: 'Descend into the Ashen Crypt to reclaim the First Shard from the Bone Warden and Malakor’s vanguard.',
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
          id: 'Dengan tumbangnya bayangan Dreadlord di Ashen Crypt, Serpihan Pertama kembali bersinar hangat. Jejak asap gelap mengarah jauh ke utara—menuju Cursed Forest.',
          en: 'With the Dreadlord’s vanguard vanquished in Ashen Crypt, the First Shard blazes anew. A trail of dark ash leads north—into the Cursed Forest.',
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
      id: 'Tembus Cursed Forest yang dipenuhi kawanan cepat untuk membebaskan Serpihan Kedua dari kutukan.',
      en: 'Cut through the swift swarms of the Cursed Forest to break the curse sealing the Second Shard.',
    ),
    accentColor: Color(0xFF44C454),
    briefing: [
      StorySlide(
        speaker: 'LYRA',
        speakerTitle: LText(id: 'ACT II • CURSED FOREST', en: 'ACT II • CURSED FOREST'),
        body: LText(
          id: 'Dulu hutan ini adalah tempat perlindunganku sebelum kabut Malakor membekukan akarnya. Monster di sini jauh lebih cepat—jangan pernah berhenti bergerak!',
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
          id: 'Kabut beracun terbelah dan Serpihan Kedua menyatu dengan Relic-mu. Di cakrawala merah menyala, menara Obsidian Citadel berdiri menantang—sarang sejati Malakor.',
          en: 'The poisoned mist parts as the Second Shard resonates with your Relics. On the crimson horizon looms the Obsidian Citadel—Malakor’s true seat of power.',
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
      id: 'Pertarungan penentuan di Obsidian Citadel melawan Malakor demi menyalakan kembali Eternal Ember.',
      en: 'The final reckoning inside Obsidian Citadel against Malakor to rekindle the Eternal Ember.',
    ),
    accentColor: Color(0xFFDA3038),
    briefing: [
      StorySlide(
        speaker: 'VEX',
        speakerTitle: LText(id: 'ACT III • OBSIDIAN CITADEL', en: 'ACT III • OBSIDIAN CITADEL'),
        body: LText(
          id: 'Langit di atas Citadel retak oleh petir merah. Semua yang kita perjuangkan bermuara di sini. Bangkitkan evolusi senjatamu dan akhiri zaman Emberfall!',
          en: 'The sky above the Citadel cracks with crimson thunder. Everything we fought for ends here. Awaken your evolved weapons and end the age of Emberfall!',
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
        speaker: 'TRUE ENDING',
        speakerTitle: LText(id: 'FAJAR BARU VALEN', en: 'A NEW DAWN FOR VALEN'),
        body: LText(
          id: 'Pedang Malakor hancur berkeping-keping. Ketiga Serpihan menyatu di langit Obsidian Citadel, memadamkan hujan abu dan menyalakan kembali Eternal Ember untuk pertama kalinya dalam seratus tahun.',
          en: 'Malakor’s greatsword shatters into dust. All three Shards unite above Obsidian Citadel, banishing the ash rain and rekindling the Eternal Ember for the first time in a century.',
        ),
        portraitAsset: 'logo_emblem.png',
        accentColor: Color(0xFFFFD444),
        showBackdrop: true,
      ),
      StorySlide(
        speaker: 'CHRONICLE OF VALEN',
        speakerTitle: LText(id: 'LEGENDA ABADI', en: 'THE ENDLESS LEGEND'),
        body: LText(
          id: 'Namamu kini terukir abadi dalam Chronicle of Valen. Namun gema kegelapan masih mengintai di alam Endless—seberapa jauh legendamu dapat bertahan?',
          en: 'Your name is now etched forever in the Chronicle of Valen. Yet echoes of darkness linger in Endless Mode—how far will your legend endure?',
        ),
        portraitAsset: 'hero_kael.png',
        isFourFrameStrip: true,
        accentColor: Color(0xFF5CE1E6),
        showBackdrop: true,
      ),
    ],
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

// ---------------- BESTIARY LORE ----------------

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
    id: 'Malakor, penghancur Eternal Ember dan penguasa Obsidian Citadel. Serangan cincin apinya menjadi ujian puncak setiap penyintas.',
    en: 'Malakor, shatterer of the Eternal Ember and lord of Obsidian Citadel. His ring of fire tests every survivor’s build.',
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
}) {
  final line = switch (arenaId) {
    'forest' => const LText(
        id: 'Kabut semakin tebal... tetap waspada dan kumpulkan XP!',
        en: 'The mist thickens... stay sharp and gather every XP shard!',
      ),
    'citadel' => const LText(
        id: 'Inilah jantung Obsidian Citadel. Malakor akan jatuh malam ini!',
        en: 'The heart of Obsidian Citadel. Malakor falls tonight!',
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
          id: '“Api kecilmu takkan melewati makam ini! Hadapi bilahku!”',
          en: '“Your puny flame will not pass this crypt! Face my cleaver!”',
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

DialogueCue buildFinalBossCue({required String lang}) {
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
