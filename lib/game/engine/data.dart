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
  final String image;
  final String story;

  const StageDefinition({
    required this.name,
    required this.place,
    required this.time,
    required this.enemyCrew,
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
        'Arga Gema memasang speaker di jalan menuju Kualanamu. Cari alat terakhirnya.',
  ),
];

const Map<FighterId, String> endings = {
  FighterId.raka:
      'Ahmad kembali ke bengkel. Untuk pertama kalinya malam itu, lampu menyala tanpa berkedip.',
  FighterId.nala:
      'Dinda menyeberangi Lau Dendang saat fajar. Jalur pulang kembali tenang.',
  FighterId.bima:
      'Anggi membuka lapak bersama para pedagang. Pajak Gambir kembali riuh oleh suara tawar-menawar.',
  FighterId.sari:
      'Yoga menutup alat ukurnya di Batang Kuis. Sinyal ganjil itu akhirnya hilang.',
  FighterId.fatih:
      'Fatih duduk di warung dekat jalan masuk Kualanamu. Kedengaran lagi angin lewat di pohon, sama ibu warung manggil orang minum kopi.',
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
