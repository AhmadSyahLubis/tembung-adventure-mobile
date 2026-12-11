import 'dart:math' as math;
import 'animation_helpers.dart';
import 'data.dart';
import 'types.dart';

enum StoryBeat { arrival, afterWave1, afterWave2, bossEntrance, bossDefeat }

enum StoryRole { hero, boss, other }

class StoryLine {
  final String speaker;
  final String text;
  final String? portrait;
  final bool defeated;
  final StoryRole role;

  const StoryLine({
    required this.speaker,
    required this.text,
    this.portrait,
    this.defeated = false,
    required this.role,
  });
}

class StoryScene {
  final String kicker;
  final String title;
  final String? subtitle;
  final String stageImage;
  final List<StoryLine> lines;

  const StoryScene({
    required this.kicker,
    required this.title,
    this.subtitle,
    required this.stageImage,
    required this.lines,
  });
}

class _BeatDialogue {
  final String title;
  final String text;
  final String reply;

  const _BeatDialogue({
    required this.title,
    required this.text,
    required this.reply,
  });
}

class _StageScript {
  final String arrival;
  final Map<FighterId, String> opening;
  final _BeatDialogue first;
  final _BeatDialogue second;
  final String challenge;
  final String challengeReply;
  final String defeat;
  final String defeatReply;
  final String clue;

  const _StageScript({
    required this.arrival,
    required this.opening,
    required this.first,
    required this.second,
    required this.challenge,
    required this.challengeReply,
    required this.defeat,
    required this.defeatReply,
    required this.clue,
  });
}

const List<_StageScript> _scripts = [
  _StageScript(
    arrival:
        'Di Simpang Beo, orang pulang kerja disuruh putar balik. Tiap peluit bunyi, anak buah Bang Peluit tambah rapat menutup jalan dekat tugu.',
    opening: {
      FighterId.raka:
          'Tadi pagi masih bisa lewat sini aku. Coba kutengok kenapa palangnya diturunkan.',
      FighterId.sari:
          'Peluitnya bunyi tiap ada yang mendekat. Itu aba-aba buat anak buahnya rupanya.',
      FighterId.bima:
          'Banyak yang mau pulang udah antre di belakang. Kubuka dulu jalannya.',
      FighterId.nala:
          'Kulihat tadi ada ibu bawa belanjaan disuruh mutar. Jauh kali kalau lewat belakang.',
      FighterId.fatih:
          'Bah, dari ujung jalan pun kedengaran peluitnya. Apa pula yang dijaganya?',
    },
    first: _BeatDialogue(
      title: 'Jalan ditutup',
      text:
          'Mereka bilang simpang ditutup. Tapi tadi satu mobil boks malah disuruh lewat.',
      reply:
          'Berarti palangnya dipasang supaya mobil itu bisa lewat. Kutanya anak peluit di depan.',
    ),
    second: _BeatDialogue(
      title: 'Mobil boks di simpang',
      text:
          'Ke Lau Dendang, Kak. Aku yang disuruh tiup peluit kecil pas mobilnya lewat. Bang Peluit masih di dekat tugu.',
      reply:
          'Udah, sana balik ke rumah. Biar aku yang tanya Bang Peluit soal mobil itu.',
    ),
    challenge:
        'Mobilnya udah lewat. Aku masih dibayar buat tahan orang di sini. Kau pun putar baliklah.',
    challengeReply:
        'Jalan ini dipakai orang sekampung, Bang. Angkat palangnya.',
    defeat:
        'Angkatlah palangnya. Damar yang bayar aku. Mobilnya ambil jalan tanggul Lau Dendang. Si Rawa nunggu di pintu air.',
    defeatReply: 'Kau bukakan jalan buat warga. Aku nyusul ke pintu air.',
    clue:
        'Warga mulai lewat lagi. Bekas ban mobil boks masih kelihatan di belokan ke Lau Dendang.',
  ),
  _StageScript(
    arrival:
        'Bekas ban itu sampai ke tanggul Lau Dendang. Jalur di atas tanggul masih kering, tapi pintu air terbuka sampai jembatan warga kebanjiran.',
    opening: {
      FighterId.raka:
          'Mobilnya bisa lewat atas tanggul. Orang jalan kaki yang kena susahnya.',
      FighterId.sari:
          'Lampu pompa hidup terus. Kalau pintunya dibiarin begini, air bakal naik lagi.',
      FighterId.bima:
          'Kalau air sampai ke teras, barang warga dulu yang mesti diangkat.',
      FighterId.nala:
          'Aku biasa lewat jembatan ini. Airnya tak pernah setinggi ini kalau pintunya diatur betul.',
      FighterId.fatih:
          'Suara airnya deras kali. Jangan ada yang nyoba nyebrang dulu.',
    },
    first: _BeatDialogue(
      title: 'Jembatan kebanjiran',
      text:
          'Air mulai naik begitu Si Rawa buka pintu air. Kami disuruh nunggu, katanya sebentar. Udah sejam ini.',
      reply: 'Tunggu di atas tanggul dulu. Aku cari yang buka pintunya.',
    ),
    second: _BeatDialogue(
      title: 'Kunci pintu air',
      text:
          'Kuncinya di Si Rawa. Tadi dia bilang jangan cabut kabel pompa, kabelnya punya Guntur.',
      reply:
          'Kabelnya jangan kelen pegang. Bilang ke warga menjauh dulu dari tiang pompa.',
    ),
    challenge:
        'Damar janji betulkan tanggul kalau jalur mobilnya kosong. Biar lewat dulu mobil itu, baru kututup airnya.',
    challengeReply:
        'Mobilnya udah lewat, Rawa. Airnya sekarang masuk ke rumah orang. Tutup pintunya.',
    defeat:
        'Kumatikan pompanya sama kututup pintunya. Kalau mau tanya soal kabel, Guntur jaga panel listrik di Tembung.',
    defeatReply:
        'Tunggu sampai air surut baru orang boleh nyebrang. Aku ke Tembung.',
    clue:
        'Air turun dari bibir jembatan. Kabel pompa terbentang dari tanggul sampai ke jalan besar Tembung.',
  ),
  _StageScript(
    arrival:
        'Kabel dari pompa Lau Dendang masuk ke panel listrik di Tembung. Hujan mulai turun. Lampu toko padam satu-satu, tapi jalur belakang masih dipakai mobil boks itu.',
    opening: {
      FighterId.raka:
          'Panel ini biasa nyuplai lampu sampai dekat bengkelku. Siapa pula yang utak-atik malam ini?',
      FighterId.sari:
          'Arusnya dialihkan dari panel. Kalau ada kabel melintang di jalan, jangan diinjak.',
      FighterId.bima:
          'Ramai yang masih nunggu di dalam toko. Kasih ruang buat mereka keluar dulu.',
      FighterId.nala:
          'Genangannya sampai ke kaki tiang. Jauh-jauh dari situ, ya.',
      FighterId.fatih:
          'Kedengaran mesin mobil di belakang toko. Jalur itu sengaja dibiarin gelap.',
    },
    first: _BeatDialogue(
      title: 'Lampu jalan dipadamkan',
      text:
          'Tiap mobil boks mau lewat belakang, orangnya Guntur matikan lampu. Habis lewat, baru dinyalakannya lagi.',
      reply:
          'Jadi orang toko tak bisa lihat apa yang dibawanya. Kucari dulu panelnya.',
    ),
    second: _BeatDialogue(
      title: 'Panel di ujung jalan',
      text:
          'Di ujung sana. Tadi kami disuruh awasi sakelar kecil. Katanya habis ini mobilnya bongkar di Pajak Gambir.',
      reply:
          'Jangan pencet apa-apa lagi. Bilang sama yang lain jangan dekat panel.',
    ),
    challenge:
        'Cuma numpang gelap sebentar. Damar kasih bagian kalau barangnya sampai dan tak ada yang lihat.',
    challengeReply:
        'Lampu dipadamkan waktu jalan masih ramai, terus kau bilang cuma sebentar? Hidupkan lagi.',
    defeat:
        'Lampunya sudah hidup. Kalau mau susul mobilnya, mereka bongkar peti speaker di Pajak Gambir besok pagi.',
    defeatReply:
        'Besok pagi aku ke pajak. Panel ini biar orang listrik yang periksa.',
    clue:
        'Lampu toko menyala lagi. Menjelang pagi, kabar soal mobil itu sampai ke pedagang Pajak Gambir.',
  ),
  _StageScript(
    arrival:
        'Pagi di Pajak Gambir. Mobil boks dari Tembung sudah pergi. Yang tertinggal cuma peti kosong di depan lapak dan Damar yang minta bayaran untuk membukanya.',
    opening: {
      FighterId.raka:
          'Ada busa pembungkus speaker di satu peti. Isinya sudah dipindahkan rupanya.',
      FighterId.sari:
          'Kabel yang tersisa kabel speaker. Kalau barangnya sudah berangkat, harus ada yang lihat mobilnya.',
      FighterId.bima:
          'Lapak langgananku pun dipalangi. Kita angkat petinya dulu, baru cari Damar.',
      FighterId.nala:
          'Pedagang sayur dari tadi nunggu di pinggir. Bantu bukakan jalan masuk dulu, ya.',
      FighterId.fatih:
          'Petinya kosong tapi dibariskan sampai ke jalan. Memang sengaja disuruh antre di sini orang.',
    },
    first: _BeatDialogue(
      title: 'Lapak dipalang peti',
      text:
          'Damar minta uang kalau kami mau buka kios. Padahal petinya dipindah sendiri pun kami sanggup.',
      reply:
          'Nggak usah bayar. Nanti kita angkat sama-sama. Kucari dulu siapa yang angkut isinya.',
    ),
    second: _BeatDialogue(
      title: 'Kiriman speaker',
      text:
          'Diangkut orangnya Arga. Ada tulisan Batang Kuis di surat kirimnya. Damar masih di belakang pasar.',
      reply: 'Oke, pulanglah dulu. Biar aku yang pastikan sama Damar.',
    ),
    challenge:
        'Petinya memang kosong. Dengan begini, orang bayar sendiri kalau mau buka kios. Yang berisi sudah dikirim.',
    challengeReply:
        'Itu lapak orang yang cari makan. Suruh anak buahmu angkat petinya, sekarang.',
    defeat:
        'Udah, kuangkat. Arga bawa speakernya ke pos pinggir jalan di Batang Kuis, arah Kualanamu. Nanti sore katanya mulai dipakai.',
    defeatReply:
        'Kau bantu buka semua lapak dulu. Aku ke pos itu sebelum sore.',
    clue:
        'Pedagang mulai buka lapak. Surat kirim menunjukkan pos dekat jalan menuju Kualanamu, dari arah Batang Kuis.',
  ),
  _StageScript(
    arrival:
        'Sore di Batang Kuis, dekat jalan ke Kualanamu. Speaker kiriman Damar sudah berderet dari pos sampai tikungan. Yang diputar keras-keras ternyata bunyi peluit dan rekaman ribut dari tempat-tempat tadi.',
    opening: {
      FighterId.raka:
          'Kedengaran peluit dari Simpang Beo. Ada yang mutar ulang semua bunyi itu dari pos.',
      FighterId.sari:
          'Kabel speakernya bertemu di satu pos. Kumatikan dari sumbernya nanti.',
      FighterId.bima:
          'Orang mau ke bandara sampai berhenti di tikungan. Bikin jalan dulu buat mereka.',
      FighterId.nala:
          'Sampai suara air dari kanal pun diputar. Pantes orang kira ada banjir lagi.',
      FighterId.fatih:
          'Itu posnya di ujung tikungan. Tahan telinga dulu, kita dekati dari samping.',
    },
    first: _BeatDialogue(
      title: 'Suara dari pos',
      text:
          'Orang Arga bilang bayar dulu baru dikecilkan suaranya. Dari sore kami disuruh putar balik terus.',
      reply: 'Simpan uangnya. Aku cari yang megang pengatur volume.',
    ),
    second: _BeatDialogue(
      title: 'Pemancar di dalam pos',
      text:
          'Yang kecil-kecil cuma speaker, Kak. Arga pegang pemancarnya di dalam pos. Kami disuruh jaga kabel di luar.',
      reply:
          'Tinggal kabelnya di situ. Ajak kawanmu menjauh sebelum speakernya dikeraskan lagi.',
    ),
    challenge:
        'Enak, kan, kalau satu jalan bisa kuatur dari satu pos? Bayar aja, nanti kubikin sunyi.',
    challengeReply:
        'Dari simpang sampai sini orang kau paksa bayar. Cukup. Matikan pemancarnya.',
    defeat:
        'Saklar utama di sebelah kursi. Turunkan yang itu, baru semua speaker mati.',
    defeatReply: 'Kumatikan sekarang. Habis ini, pulanglah kita.',
    clue:
        'Pengeras suara mati. Kendaraan yang tadi tertahan mulai jalan lagi. Urusan di pos itu selesai.',
  ),
];

const Map<FighterId, String> _finalReplies = {
  FighterId.raka:
      'Udah mati. Besok pagi baru kucek lagi kabel di bengkel. Malam ini kita pulang aja.',
  FighterId.sari:
      'Saklarnya udah turun. Kucabut kabel masuknya biar tak bisa dihidupkan dari pos lagi.',
  FighterId.bima:
      'Udah sunyi. Ayo bantu orang yang tadi tertahan sampai ke jalan besar.',
  FighterId.nala:
      'Kumatikan sekarang. Habis ini, pulanglah kita. Aku pengin lihat air kanal udah surut apa belum.',
  FighterId.fatih:
      'Matilah speakernya. Yuk, singgah minum di warung sebelum pulang.',
};

StoryScene getStoryScene(int stageIndex, FighterId heroId, StoryBeat beat) {
  final stage = math.max(0, math.min(stages.length - 1, stageIndex));
  final script = _scripts[stage];
  final location = stages[stage];
  final boss = bosses[stage];
  final hero = fighters[heroId]!;
  final finalStage = stage == stages.length - 1;

  StoryLine heroLine(String text) => StoryLine(
        speaker: hero.name,
        text: text,
        portrait: hero.portrait,
        role: StoryRole.hero,
      );

  StoryLine other(String speaker, String text, [String? portrait]) => StoryLine(
        speaker: speaker,
        text: text,
        portrait: portrait,
        role: StoryRole.other,
      );

  StoryLine bossLine(String text, {String? portrait, bool defeated = false}) =>
      StoryLine(
        speaker: boss.name,
        text: text,
        portrait: portrait ?? boss.image,
        defeated: defeated,
        role: StoryRole.boss,
      );

  switch (beat) {
    case StoryBeat.arrival:
      return StoryScene(
        kicker: 'STAGE 0${stage + 1} · ${location.time}',
        title: location.name,
        stageImage: location.image,
        lines: [
          other('Narator', script.arrival),
          heroLine(script.opening[heroId]!),
        ],
      );
    case StoryBeat.afterWave1:
      return StoryScene(
        kicker: 'GELOMBANG 1 SELESAI',
        title: script.first.title,
        stageImage: location.image,
        lines: [
          other('Warga', script.first.text),
          heroLine(script.first.reply),
        ],
      );
    case StoryBeat.afterWave2:
      return StoryScene(
        kicker: 'GELOMBANG 2 SELESAI',
        title: script.second.title,
        stageImage: location.image,
        lines: [
          other(
            'Bocil Usil',
            script.second.text,
            'assets/game/enemies/crews/${location.enemyCrew}/portrait.png',
          ),
          heroLine(script.second.reply),
        ],
      );
    case StoryBeat.bossEntrance:
      return StoryScene(
        kicker: 'GELOMBANG 3 SELESAI',
        title: boss.name,
        subtitle: boss.title,
        stageImage: location.image,
        lines: [
          bossLine(script.challenge),
          heroLine(script.challengeReply),
        ],
      );
    case StoryBeat.bossDefeat:
      return StoryScene(
        kicker: 'BOS 0${stage + 1} TUMBANG',
        title: finalStage ? 'Keributan reda' : 'Jalan dibuka',
        stageImage: location.image,
        lines: [
          bossLine(
            script.defeat,
            portrait: bossDefeatArt(location.enemyCrew).portrait,
            defeated: true,
          ),
          heroLine(finalStage ? _finalReplies[heroId]! : script.defeatReply),
          other('Narator', script.clue),
        ],
      );
  }
}
