import 'types.dart';

class AbilitySpec {
  final String name;
  final int damage;
  final double range;
  final double cooldown;
  final double duration;

  const AbilitySpec({
    required this.name,
    required this.damage,
    required this.range,
    this.cooldown = 0,
    required this.duration,
  });
}

class FighterDefinition {
  final FighterId id;
  final String name;
  final String epithet;
  final String origin;
  final String element;
  final FighterElement elementType;
  final int color;
  final int accentRgb;
  final int hp;
  final double speed;
  final String portrait;
  final AbilitySpec special1;
  final AbilitySpec special2;
  final AbilitySpec special3;
  final AbilitySpec ultimate;

  const FighterDefinition({
    required this.id,
    required this.name,
    required this.epithet,
    required this.origin,
    required this.element,
    required this.elementType,
    required this.color,
    required this.accentRgb,
    required this.hp,
    required this.speed,
    required this.portrait,
    required this.special1,
    required this.special2,
    required this.special3,
    required this.ultimate,
  });

  AbilitySpec ability(AbilityId abilityId) {
    switch (abilityId) {
      case AbilityId.special1:
        return special1;
      case AbilityId.special2:
        return special2;
      case AbilityId.special3:
        return special3;
      case AbilityId.ultimate:
        return ultimate;
    }
  }
}

class BossDefinition {
  final String name;
  final String title;
  final String element;
  final FighterElement elementType;
  final String image;
  final int color;
  final String move;

  const BossDefinition({
    required this.name,
    required this.title,
    required this.element,
    required this.elementType,
    required this.image,
    required this.color,
    required this.move,
  });
}

class StageDefinition {
  final String name;
  final String place;
  final String time;
  final String enemyCrew;
  final String runnerName;
  final String image;
  final String story;

  const StageDefinition({
    required this.name,
    required this.place,
    required this.time,
    required this.enemyCrew,
    this.runnerName = 'Bocil Usil',
    required this.image,
    required this.story,
  });
}

class CreditLink {
  final String label;
  final String href;
  final String detail;

  const CreditLink({
    required this.label,
    required this.href,
    required this.detail,
  });
}

class GameCredits {
  final String name;
  final String role;
  final List<CreditLink> links;

  const GameCredits({
    required this.name,
    required this.role,
    required this.links,
  });
}

String fighterAssetId(FighterId id) => id == FighterId.sari ? 'yoga' : id.name;

String heroJumpAsset(FighterId id) =>
    'assets/game/fighters/poses/${fighterAssetId(id)}-jump.png';

const Map<FighterId, FighterDefinition> fighters = {
  FighterId.raka: FighterDefinition(
    id: FighterId.raka,
    name: 'Ahmad',
    epithet: 'Mekanik Bara',
    origin: 'Tembung',
    element: 'Api',
    elementType: FighterElement.fire,
    color: 0xFF9E3D29,
    accentRgb: 0xFFFF8B45,
    hp: 100,
    speed: 235,
    portrait: 'assets/game/fighters/raka-bara.png',
    special1: AbilitySpec(
        name: 'Tinju Bara', damage: 12, range: 108, cooldown: 4, duration: 0.42),
    special2: AbilitySpec(
        name: 'Luncur Pijar', damage: 15, range: 115, cooldown: 8, duration: 0.54),
    special3: AbilitySpec(
        name: 'Sembur Bara', damage: 18, range: 130, cooldown: 8, duration: 0.66),
    ultimate: AbilitySpec(
        name: 'Lingkar Bara', damage: 32, range: 135, duration: 0.88),
  ),
  FighterId.nala: FighterDefinition(
    id: FighterId.nala,
    name: 'Dinda',
    epithet: 'Ombak Lau Dendang',
    origin: 'Lau Dendang',
    element: 'Air',
    elementType: FighterElement.water,
    color: 0xFF217B85,
    accentRgb: 0xFF67D9E4,
    hp: 95,
    speed: 210,
    portrait: 'assets/game/fighters/nala-ombak.png',
    special1: AbilitySpec(
        name: 'Arus Datar', damage: 10, range: 290, cooldown: 5, duration: 0.5),
    special2: AbilitySpec(
        name: 'Tirai Air', damage: 0, range: 0, cooldown: 10, duration: 0.48),
    special3: AbilitySpec(
        name: 'Pusaran Parit', damage: 13, range: 190, cooldown: 8, duration: 0.69),
    ultimate: AbilitySpec(
        name: 'Arus Balik', damage: 28, range: 185, duration: 0.88),
  ),
  FighterId.bima: FighterDefinition(
    id: FighterId.bima,
    name: 'Anggi',
    epithet: 'Benteng Gambir',
    origin: 'Pajak Gambir',
    element: 'Tanah',
    elementType: FighterElement.earth,
    color: 0xFF746B39,
    accentRgb: 0xFFD2B071,
    hp: 120,
    speed: 160,
    portrait: 'assets/game/fighters/bima-tanah.png',
    special1: AbilitySpec(
        name: 'Retak Tanah', damage: 14, range: 150, cooldown: 6, duration: 0.52),
    special2: AbilitySpec(
        name: 'Teguh', damage: 0, range: 0, cooldown: 12, duration: 0.48),
    special3: AbilitySpec(
        name: 'Dorong Batu', damage: 17, range: 130, cooldown: 8, duration: 0.67),
    ultimate: AbilitySpec(
        name: 'Gempa Gambir', damage: 34, range: 160, duration: 0.95),
  ),
  FighterId.sari: FighterDefinition(
    id: FighterId.sari,
    name: 'Yoga',
    epithet: 'Kilat Batang Kuis',
    origin: 'Batang Kuis',
    element: 'Petir',
    elementType: FighterElement.lightning,
    color: 0xFFC8A12C,
    accentRgb: 0xFF9AE8FF,
    hp: 90,
    speed: 240,
    portrait: 'assets/game/fighters/yoga-kilat.png',
    special1: AbilitySpec(
        name: 'Sambar Garis', damage: 11, range: 330, cooldown: 5, duration: 0.4),
    special2: AbilitySpec(
        name: 'Langkah Tegangan', damage: 0, range: 0, cooldown: 8, duration: 0.3),
    special3: AbilitySpec(
        name: 'Sambar Langit', damage: 16, range: 240, cooldown: 9, duration: 0.64),
    ultimate: AbilitySpec(
        name: 'Jaring Kilat', damage: 29, range: 260, duration: 0.78),
  ),
  FighterId.fatih: FighterDefinition(
    id: FighterId.fatih,
    name: 'Fatih',
    epithet: 'Si Kaki Angin',
    origin: 'Kualanamu',
    element: 'Angin',
    elementType: FighterElement.wind,
    color: 0xFF386D58,
    accentRgb: 0xFFB2ED9B,
    hp: 92,
    speed: 248,
    portrait: 'assets/game/fighters/fatih-angin.png',
    special1: AbilitySpec(
        name: 'Hembus Samping', damage: 11, range: 192, cooldown: 5, duration: 0.43),
    special2: AbilitySpec(
        name: 'Putar Angin', damage: 13, range: 123, cooldown: 7, duration: 0.53),
    special3: AbilitySpec(
        name: 'Tarik Pusaran', damage: 10, range: 217, cooldown: 8, duration: 0.64),
    ultimate: AbilitySpec(
        name: 'Langit Berputar', damage: 27, range: 236, duration: 0.85),
  ),
};

const List<FighterId> fighterOrder = [
  FighterId.raka,
  FighterId.sari,
  FighterId.bima,
  FighterId.nala,
  FighterId.fatih,
];

const int firstSeasonStageCount = 5;

const List<BossDefinition> bosses = [
  BossDefinition(
    name: 'Bang Peluit',
    title: 'Raja Palang',
    element: 'Angin',
    elementType: FighterElement.wind,
    image: 'assets/game/enemies/boss-peluit.png',
    color: 0xFFFFB35C,
    move: 'Tiupan Peluit',
  ),
  BossDefinition(
    name: 'Si Rawa',
    title: 'Juru Kunci Kanal',
    element: 'Air',
    elementType: FighterElement.water,
    image: 'assets/game/enemies/boss-rawa.png',
    color: 0xFF70D5CF,
    move: 'Pusaran Kanal',
  ),
  BossDefinition(
    name: 'Guntur Kabel',
    title: 'Si Tangan Korslet',
    element: 'Petir',
    elementType: FighterElement.lightning,
    image: 'assets/game/enemies/boss-kabel.png',
    color: 0xFFF9DF70,
    move: 'Sengat Kabel',
  ),
  BossDefinition(
    name: 'Damar Peti',
    title: 'Raja Palak Gambir',
    element: 'Tanah',
    elementType: FighterElement.earth,
    image: 'assets/game/enemies/boss-peti.png',
    color: 0xFFD9A86A,
    move: 'Hantam Peti',
  ),
  BossDefinition(
    name: 'Arga Gema',
    title: 'Juragan Speaker',
    element: 'Gema',
    elementType: FighterElement.echo,
    image: 'assets/game/enemies/boss-gema.png',
    color: 0xFFC897ED,
    move: 'Gelombang Gema',
  ),
  BossDefinition(
    name: 'Raksa Segel',
    title: 'Juragan Cap',
    element: 'Tanah',
    elementType: FighterElement.earth,
    image: 'assets/game/enemies/boss-segel.png',
    color: 0xFFD9A86A,
    move: 'Cap Batu',
  ),
  BossDefinition(
    name: 'Rudi Giling',
    title: 'Jagoan Cerobong',
    element: 'Angin',
    elementType: FighterElement.wind,
    image: 'assets/game/enemies/boss-giling.png',
    color: 0xFFE0C27B,
    move: 'Hembus Sekam',
  ),
  BossDefinition(
    name: 'Jaka Dinamo',
    title: 'Si Tangan Setrum',
    element: 'Petir',
    elementType: FighterElement.lightning,
    image: 'assets/game/enemies/boss-dinamo.png',
    color: 0xFFF9DF70,
    move: 'Sengat Dinamo',
  ),
  BossDefinition(
    name: 'Nurdin Arus',
    title: 'Juragan Tambat',
    element: 'Air',
    elementType: FighterElement.water,
    image: 'assets/game/enemies/boss-arus.png',
    color: 0xFF70D5CF,
    move: 'Pusaran Tambat',
  ),
  BossDefinition(
    name: 'Seno Rantai',
    title: 'Juragan Gudang',
    element: 'Gema',
    elementType: FighterElement.echo,
    image: 'assets/game/enemies/boss-rantai.png',
    color: 0xFFC897ED,
    move: 'Dentum Rantai',
  ),
];

const List<StageDefinition> stages = [
  StageDefinition(
    name: 'Simpang Beo',
    place: 'Lau Dendang',
    time: 'Sore',
    enemyCrew: 'peluit',
    image: 'assets/game/stages/simpang-beo.png',
    story:
        'Bang Peluit dan anak buahnya bikin orang susah lewat dekat tugu beo.',
  ),
  StageDefinition(
    name: 'Lau Dendang',
    place: 'Jalur air',
    time: 'Senja',
    enemyCrew: 'rawa',
    image: 'assets/game/stages/lau-dendang.png',
    story: 'Si Rawa bikin kanal naik. Warga jadi tak bisa menyeberang.',
  ),
  StageDefinition(
    name: 'Tembung',
    place: 'Jalan besar',
    time: 'Malam hujan',
    enemyCrew: 'kabel',
    image: 'assets/game/stages/tembung.png',
    story:
        'Guntur Kabel bikin lampu jalan mati hidup. Cari dia sebelum makin kacau.',
  ),
  StageDefinition(
    name: 'Pajak Gambir',
    place: 'Pasar',
    time: 'Pagi',
    enemyCrew: 'peti',
    image: 'assets/game/stages/pajak-gambir.png',
    story:
        'Damar Peti minta uang dari pedagang dan menutup lapak dengan peti.',
  ),
  StageDefinition(
    name: 'Kualanamu',
    place: 'Batang Kuis',
    time: 'Menjelang malam',
    enemyCrew: 'gema',
    image: 'assets/game/stages/kualanamu.png',
    story:
        'Arga Gema memasang speaker di jalan menuju Kualanamu. Cari tahu siapa yang mengirimnya.',
  ),
  StageDefinition(
    name: 'Kopdes Merah Putih',
    place: 'Halaman koperasi',
    time: 'Fajar',
    enemyCrew: 'segel',
    runnerName: 'Kurir Segel',
    image: 'assets/game/stages/kopdes-merah-putih.png',
    story: 'Raksa menyegel koperasi. Cari surat kirim dari pos Kualanamu.',
  ),
  StageDefinition(
    name: 'Penggilingan Padi',
    place: 'Kampung sawah',
    time: 'Pagi',
    enemyCrew: 'giling',
    runnerName: 'Pelari Gilingan',
    image: 'assets/game/stages/penggilingan-padi.png',
    story: 'Rudi menguasai penggilingan. Ikuti jejak kiriman di antara karung padi.',
  ),
  StageDefinition(
    name: 'Bengkel Angkutan',
    place: 'Jalur truk',
    time: 'Siang',
    enemyCrew: 'dinamo',
    runnerName: 'Kurir Dinamo',
    image: 'assets/game/stages/bengkel-angkutan.png',
    story: 'Cari truk yang dipakai anak buah Jaka untuk membawa peralatan.',
  ),
  StageDefinition(
    name: 'Dermaga Sungai',
    place: 'Tepi Sungai Deli',
    time: 'Senja',
    enemyCrew: 'arus',
    runnerName: 'Pengintai Tambat',
    image: 'assets/game/stages/dermaga-sungai.png',
    story: 'Hadapi Nurdin di dermaga dan cari tahu ke mana muatan dibawa.',
  ),
  StageDefinition(
    name: 'Gudang Rantai',
    place: 'Pergudangan',
    time: 'Malam',
    enemyCrew: 'rantai',
    runnerName: 'Kurir Gudang',
    image: 'assets/game/stages/gudang-rantai.png',
    story: 'Temukan sumber gema di gudang yang dikuasai Seno Rantai.',
  ),
];

String stageNumber(int stageIndex) => (stageIndex + 1).toString().padLeft(2, '0');

const Map<FighterId, String> endings = {
  FighterId.raka:
      'Ahmad membetulkan pintu gudang yang macet, lalu ikut warga mengangkat karung pertama ke mobil Kopdes.',
  FighterId.nala:
      'Dinda menemani perahu muatan terakhir berlabuh. Warga yang menunggu di Kopdes akhirnya dapat beras pagi itu.',
  FighterId.bima:
      'Anggi ikut menimbang karung di Kopdes. Kali ini petani melihat sendiri timbangannya, dari karung pertama sampai terakhir.',
  FighterId.sari:
      'Yoga membetulkan radio di pos dermaga. Saat truk Kopdes berangkat, kabarnya sampai ke petani sebelum matahari terbit.',
  FighterId.fatih:
      'Fatih mengantar kabar ke sopir dari dermaga sampai bengkel. Begitu jalan terbuka, dia singgah dulu bawa nasi bungkus buat mereka.',
};

const GameCredits gameCredits = GameCredits(
  name: 'Ahmad Syah Lubis',
  role: 'Pembuat Tembung Adventure · Software Engineer',
  links: [
    CreditLink(
      label: 'LinkedIn',
      href: 'https://linkedin.com/in/ahmadsyahlubis',
      detail: 'ahmadsyahlubis',
    ),
    CreditLink(
      label: 'GitHub',
      href: 'https://github.com/ahmadsyahlubis',
      detail: 'ahmadsyahlubis',
    ),
    CreditLink(
      label: 'Instagram',
      href: 'https://www.instagram.com/ahmadsyah_62/',
      detail: '@ahmadsyah_62',
    ),
    CreditLink(
      label: 'Gmail',
      href: 'mailto:ahmadsyahlubis62@gmail.com',
      detail: 'ahmadsyahlubis62@gmail.com',
    ),
  ],
);
