import 'dart:math' as math;

import 'animation_helpers.dart';
import 'data.dart';
import 'encounters.dart';
import 'types.dart';

enum StoryBeat {
  arrival,
  afterWave1,
  afterWave2,
  miniBossEntrance,
  bossEntrance,
  bossDefeat,
}

enum StoryRole { hero, boss, other }

class StoryLine {
  final String speaker;
  final String text;
  final String? portrait;
  final bool defeated;
  final bool compactPortrait;
  final StoryRole role;

  const StoryLine({
    required this.speaker,
    required this.text,
    this.portrait,
    this.defeated = false,
    this.compactPortrait = false,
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
    arrival: 'Di Simpang Beo, orang pulang kerja disuruh putar balik. Tiap peluit bunyi, anak buah Bang Peluit tambah rapat menutup jalan dekat tugu.',
    opening: {
      FighterId.raka: 'Tadi pagi masih bisa lewat sini aku. Coba kutengok kenapa palangnya diturunkan.',
      FighterId.sari: 'Peluitnya bunyi tiap ada yang mendekat. Itu aba-aba buat anak buahnya rupanya.',
      FighterId.bima: 'Banyak yang mau pulang udah antre di belakang. Kubuka dulu jalannya.',
      FighterId.nala: 'Kulihat tadi ada ibu bawa belanjaan disuruh mutar. Jauh kali kalau lewat belakang.',
      FighterId.fatih: 'Bah, dari ujung jalan pun kedengaran peluitnya. Apa pula yang dijaganya?',
    },
    first: _BeatDialogue(
      title: 'Jalan ditutup',
      text: 'Mereka bilang simpang ditutup. Tapi tadi satu mobil boks malah disuruh lewat.',
      reply:
          'Cuma mobil itu yang dikasih lewat? Kutanya yang jaga palang depan.',
    ),
    second: _BeatDialogue(
      title: 'Mobil boks di simpang',
      text: 'Ke arah Lau Dendang, Kak. Aku cuma disuruh tiup peluit pas mobilnya lewat. Bang Peluit masih dekat tugu.',
      reply: 'Udah, sana balik ke rumah. Biar aku yang tanya Bang Peluit soal mobil itu.',
    ),
    challenge: 'Mobilnya udah lewat. Aku masih dibayar buat tahan orang di sini. Kau pun putar baliklah.',
    challengeReply:
        'Kau udah lihat antreannya, Bang? Suruh anak buahmu buka jalannya.',
    defeat: 'Angkatlah palangnya. Damar yang bayar aku. Mobilnya ambil jalan tanggul Lau Dendang. Si Rawa nunggu di pintu air.',
    defeatReply: 'Kau bukakan jalan buat warga. Aku nyusul ke pintu air.',
    clue: 'Warga mulai lewat lagi. Bekas ban mobil boks masih kelihatan di belokan ke Lau Dendang.',
  ),
  _StageScript(
    arrival: 'Bekas ban itu sampai ke tanggul Lau Dendang. Jalur di atas tanggul masih kering, tapi pintu air terbuka sampai jembatan warga kebanjiran.',
    opening: {
      FighterId.raka: 'Mobilnya bisa lewat atas tanggul. Orang jalan kaki yang kena susahnya.',
      FighterId.sari: 'Lampu pompa hidup terus. Kalau pintunya dibiarin begini, air bakal naik lagi.',
      FighterId.bima:
          'Kalau air sampai ke teras, barang warga dulu yang mesti diangkat.',
      FighterId.nala: 'Aku biasa lewat jembatan ini. Airnya tak pernah setinggi ini kalau pintunya diatur betul.',
      FighterId.fatih:
          'Suara airnya deras kali. Jangan ada yang nyoba nyebrang dulu.',
    },
    first: _BeatDialogue(
      title: 'Jembatan kebanjiran',
      text: 'Air mulai naik begitu Si Rawa buka pintu air. Kami disuruh nunggu, katanya sebentar. Udah sejam ini.',
      reply: 'Naik ke tanggul dulu, Pak. Aku cari Si Rawa.',
    ),
    second: _BeatDialogue(
      title: 'Kunci pintu air',
      text: 'Kuncinya di Si Rawa. Tadi dia bilang jangan cabut kabel pompa, kabelnya punya Guntur.',
      reply: 'Kabelnya jangan kelen pegang. Bilang ke warga menjauh dulu dari tiang pompa.',
    ),
    challenge: 'Damar janji betulkan tanggul kalau jalur mobilnya kosong. Biar lewat dulu mobil itu, baru kututup airnya.',
    challengeReply:
        'Udah lewat mobilnya, Wa. Air udah masuk rumah orang. Tutup pintunya.',
    defeat: 'Kumatikan pompanya sama kututup pintunya. Kalau mau tanya soal kabel, Guntur jaga panel listrik di Tembung.',
    defeatReply:
        'Tunggu sampai air surut baru orang boleh nyebrang. Aku ke Tembung.',
    clue: 'Air turun dari bibir jembatan. Kabel pompa terbentang dari tanggul sampai ke jalan besar Tembung.',
  ),
  _StageScript(
    arrival: 'Kabel dari pompa Lau Dendang masuk ke panel listrik di Tembung. Hujan mulai turun. Lampu toko padam satu-satu, tapi jalur belakang masih dipakai mobil boks itu.',
    opening: {
      FighterId.raka: 'Panel ini biasa nyuplai lampu sampai dekat bengkelku. Siapa pula yang utak-atik malam ini?',
      FighterId.sari: 'Arusnya dialihkan dari panel. Kalau ada kabel melintang di jalan, jangan diinjak.',
      FighterId.bima: 'Ramai yang masih nunggu di dalam toko. Kasih ruang buat mereka keluar dulu.',
      FighterId.nala:
          'Genangannya sampai ke kaki tiang. Jauh-jauh dari situ, ya.',
      FighterId.fatih: 'Kedengaran mesin mobil di belakang toko. Jalur itu sengaja dibiarin gelap.',
    },
    first: _BeatDialogue(
      title: 'Lampu jalan dipadamkan',
      text: 'Tiap mobil boks mau lewat belakang, orangnya Guntur matikan lampu. Habis lewat, baru dinyalakannya lagi.',
      reply: 'Pantes tiap mobil itu lewat gelap semua. Panelnya di mana, Bang?',
    ),
    second: _BeatDialogue(
      title: 'Panel di ujung jalan',
      text: 'Di ujung sana. Tadi kami disuruh awasi sakelar kecil. Katanya habis ini mobilnya bongkar di Pajak Gambir.',
      reply: 'Jangan pencet apa-apa lagi. Bilang sama yang lain jangan dekat panel.',
    ),
    challenge: 'Cuma numpang gelap sebentar. Damar kasih bagian kalau barangnya sampai dan tak ada yang lihat.',
    challengeReply: 'Masih ramai orang di jalan, Tur. Kau bisa bikin celaka. Hidupkan lampunya.',
    defeat: 'Lampunya sudah hidup. Kalau mau susul mobilnya, mereka bongkar peti speaker di Pajak Gambir besok pagi.',
    defeatReply:
        'Besok pagi aku ke pajak. Panel ini biar orang listrik yang periksa.',
    clue: 'Lampu toko menyala lagi. Menjelang pagi, kabar soal mobil itu sampai ke pedagang Pajak Gambir.',
  ),
  _StageScript(
    arrival: 'Pagi di Pajak Gambir. Mobil boks dari Tembung sudah pergi. Yang tertinggal cuma peti kosong di depan lapak dan Damar yang minta bayaran untuk membukanya.',
    opening: {
      FighterId.raka: 'Ada busa pembungkus speaker di satu peti. Isinya sudah dipindahkan rupanya.',
      FighterId.sari: 'Kabel yang tersisa kabel speaker. Kalau barangnya sudah berangkat, harus ada yang lihat mobilnya.',
      FighterId.bima: 'Lapak langgananku pun dipalangi. Kita angkat petinya dulu, baru cari Damar.',
      FighterId.nala: 'Pedagang sayur dari tadi nunggu di pinggir. Bantu bukakan jalan masuk dulu, ya.',
      FighterId.fatih: 'Petinya kosong tapi dibariskan sampai ke jalan. Memang sengaja disuruh antre di sini orang.',
    },
    first: _BeatDialogue(
      title: 'Lapak dipalang peti',
      text: 'Damar minta uang kalau kami mau buka kios. Padahal petinya dipindah sendiri pun kami sanggup.',
      reply: 'Nggak usah bayar. Nanti kita angkat sama-sama. Kucari dulu siapa yang angkut isinya.',
    ),
    second: _BeatDialogue(
      title: 'Kiriman speaker',
      text: 'Diangkut orangnya Arga. Ada tulisan Batang Kuis di surat kirimnya. Damar masih di belakang pasar.',
      reply: 'Oke, pulanglah dulu. Biar aku yang pastikan sama Damar.',
    ),
    challenge: 'Petinya memang kosong. Dengan begini, orang bayar sendiri kalau mau buka kios. Yang berisi sudah dikirim.',
    challengeReply: 'Itu lapak orang yang cari makan. Suruh anak buahmu angkat petinya, sekarang.',
    defeat: 'Udah, kuangkat. Arga bawa speakernya ke pos pinggir jalan di Batang Kuis, arah Kualanamu. Nanti sore katanya mulai dipakai.',
    defeatReply:
        'Kau bantu buka semua lapak dulu. Aku ke pos itu sebelum sore.',
    clue: 'Pedagang mulai buka lapak. Surat kirim menunjukkan pos dekat jalan menuju Kualanamu, dari arah Batang Kuis.',
  ),
  _StageScript(
    arrival: 'Sore di Batang Kuis, dekat jalan ke Kualanamu. Speaker kiriman Damar sudah berderet dari pos sampai tikungan. Yang diputar keras-keras ternyata bunyi peluit dan rekaman ribut dari tempat-tempat tadi.',
    opening: {
      FighterId.raka: 'Kedengaran peluit dari Simpang Beo. Ada yang mutar ulang semua bunyi itu dari pos.',
      FighterId.sari: 'Kabel speakernya bertemu di satu pos. Kumatikan dari sumbernya nanti.',
      FighterId.bima: 'Orang mau ke bandara sampai berhenti di tikungan. Bikin jalan dulu buat mereka.',
      FighterId.nala: 'Sampai suara air dari kanal pun diputar. Pantes orang kira ada banjir lagi.',
      FighterId.fatih: 'Itu posnya di ujung tikungan. Tahan telinga dulu, kita dekati dari samping.',
    },
    first: _BeatDialogue(
      title: 'Suara dari pos',
      text: 'Orang Arga bilang bayar dulu baru dikecilkan suaranya. Dari sore kami disuruh putar balik terus.',
      reply: 'Simpan uangnya. Aku cari yang megang pengatur volume.',
    ),
    second: _BeatDialogue(
      title: 'Pemancar di dalam pos',
      text: 'Yang di luar itu speaker aja, Kak. Arga yang mutar suaranya dari pos. Kami cuma disuruh jaga kabel.',
      reply: 'Tinggal kabelnya di situ. Ajak kawanmu menjauh sebelum speakernya dikeraskan lagi.',
    ),
    challenge: 'Enak, kan, kalau satu jalan bisa kuatur dari satu pos? Bayar aja, nanti kubikin sunyi.',
    challengeReply: 'Dari simpang sampai sini orang kau paksa bayar. Cukup. Matikan pemancarnya.',
    defeat: 'Sakelar samping kursi itu, turunkan. Ada surat jalan di bawah pemancar. Besok subuh mobil boksnya ke Kopdes Merah Putih.',
    defeatReply: 'Kumatikan sekarang. Suratnya kubawa. Besok kutunggu mobil itu di Kopdes.',
    clue: 'Urusan di pos selesai. Di salinan surat itu tertulis beras untuk Kopdes, tapi ada tanda merah di sebelah jam bongkar.',
  ),
  _StageScript(
    arrival: 'Menjelang subuh, jagoan tiba di Kopdes Merah Putih dengan salinan surat kirim dari pos Arga di Kualanamu. Mobil boks yang sama sudah parkir di samping gerai. Warga mau bongkar beras, tapi orang-orang bercap merah menutup pintu gudang dari luar.',
    opening: {
      FighterId.raka:
          'Itu mobil dari pos Arga, kan? Tengok, penyok di pintunya pun sama.',
      FighterId.sari: 'Jam kirimnya cocok sama catatan dari pos. Tapi siapa yang nambah tanda merah di bawahnya?',
      FighterId.bima: 'Ibu-ibu udah nunggu dari subuh. Kelen mundur dulu, biar kubuka jalan ke gerai.',
      FighterId.nala: 'Di suratnya tertulis bongkar di Kopdes. Kok karung yang di bak malah mau dibawa pergi lagi?',
      FighterId.fatih: 'Bah, sopirnya udah mau nurunkan karung. Siapa pula yang narik pintu gudang dari luar?',
    },
    first: _BeatDialogue(
      title: 'Cap merah di pintu',
      text: 'Capnya baru ditempel tadi. Di buku kami, muatannya masuk. Tapi Raksa bilang tak boleh bongkar sebelum dia yang tanda tangan.',
      reply: 'Simpan buku catatannya, Bu. Jangan kasih siapa pun sampai kita cocokkan isinya.',
    ),
    second: _BeatDialogue(
      title: 'Dua surat buat satu mobil',
      text: 'Aku cuma disuruh antar map. Suratnya dua, tapi nomor mobilnya sama. Yang satu tujuannya ke penggilingan.',
      reply: 'Yang dari sopir masih sama kau? Simpan dulu. Kucari siapa yang kasih surat kedua.',
    ),
    challenge: 'Gudangnya kubuka kalau mobil itu jalan lagi. Kertas dari pos Arga kasih ke aku, tak usah kau bawa ke mana-mana.',
    challengeReply: 'Berasnya udah di depan mata. Kenapa mau kau bawa balik lagi, Sak? Bukakan pintunya.',
    defeat: 'Ini kunci gemboknya. Cap aslinya masih di Penggilingan Padi. Rudi yang pegang, dia tahu kenapa muatannya disuruh balik.',
    defeatReply: 'Koperasi buka seperti biasa. Bu, tolong catat karung yang turun. Aku ke penggilingan nyari Rudi.',
    clue: 'Pintu gudang dibuka dan warga membantu sopir menurunkan beras yang sudah sampai. Salinan dari Kualanamu dibawa ke penggilingan untuk dicocokkan.',
  ),
  _StageScript(
    arrival: 'Di Penggilingan Padi, satu mesin hidup sejak pagi. Karung yang seharusnya dikirim ke Kopdes ditumpuk lagi di dekat timbangan. Petani yang datang tak dikasih lihat catatan beratnya.',
    opening: {
      FighterId.raka: 'Timbangan yang ini nyala, tapi angkanya dihadapkannya ke dinding. Coba kita lihat buku timbangnya.',
      FighterId.sari: 'Nomor setumpuk karung ini nyambung sama surat dari Kopdes. Berarti ini bukan kiriman lain.',
      FighterId.bima: 'Pak, taruh dulu karungnya. Kita timbang sama-sama waktu semua bisa lihat.',
      FighterId.nala: 'Beratnya beda jauh sama yang dicatat ibu tadi. Ada yang salah dari sini rupanya.',
      FighterId.fatih: 'Tadi orangnya Raksa bilang stok habis. Bah, ini karungnya sampai nutup separuh pintu.',
    },
    first: _BeatDialogue(
      title: 'Timbangan diputar',
      text: 'Rudi suruh kami timbang dari belakang. Pas kami minta bukti, katanya kertasnya besok. Berasnya udah mau dia angkut.',
      reply: 'Tandai karung yang punya Bapak. Nanti kita cocokkan dengan buku sebelum ada yang berangkat.',
    ),
    second: _BeatDialogue(
      title: 'Catatan yang disobek',
      text: 'Angkanya disobek dari buku. Kertasnya dikasih ke sopir yang mau ke Bengkel Angkutan.',
      reply: 'Masih ada sisa halamannya? Coba cari. Mau kucocokkan sama surat dari sopir nanti.',
    ),
    challenge: 'Kalau baca buku doang, kau tak tahu ongkos giling berapa. Seno kasih aku tempo bayar asal karungnya kutahan semalam.',
    challengeReply: 'Soal ongkos ya ngomong sama petani. Jangan berat beras mereka pula kau kurangin.',
    defeat: 'Capnya di laci timbangan. Catatan lengkapnya ada sama Jaka di Bengkel Angkutan. Dia yang ganti jalur semua mobil.',
    defeatReply: 'Pak, timbang ulang di depan semua orang. Aku cari Jaka sama catatan sopirnya.',
    clue: 'Warga memutar timbangan menghadap halaman. Di lembar timbang yang tersisa ada nomor armada, sama dengan nomor pada surat dari pos Arga.',
  ),
  _StageScript(
    arrival: 'Siang di Bengkel Angkutan. Mobil boks yang dijadwalkan ke Kopdes berderet di depan tempat servis. Di papan kerja, tujuan lama dicoret dan diganti dengan jadwal berangkat ke tepi sungai.',
    opening: {
      FighterId.raka: 'Aku kenal bedanya antre servis sama antre muat. Mobil yang siap jalan kok dimatikan semua?',
      FighterId.sari: 'Radio mereka satu frekuensi. Kalau dengar tujuan baru, coba catat jam berangkatnya.',
      FighterId.bima: 'Sopirnya ada, mobilnya ada. Yang kurang tinggal orang yang berani bilang siapa suruh nahan.',
      FighterId.nala: 'Yang di papan dicoret semua tujuan ke Kopdes. Coba cari salinan yang belum diubah.',
      FighterId.fatih: 'Tadi kulihat satu mobil keluar tanpa berhenti. Sopir di sini masih nunggu kabar mobil itu.',
    },
    first: _BeatDialogue(
      title: 'Armada ditahan',
      text: 'Mobil kami siap jalan. Jaka yang nyuruh parkir. Kalau berangkat ke Kopdes, katanya besok nggak dikasih solar.',
      reply: 'Kuncinya simpan dulu, Bang. Aku ke dalam, mau tanya Jaka kenapa mobil kalian ditahan.',
    ),
    second: _BeatDialogue(
      title: 'Rute di balik nota',
      text: 'Balik notanya. Ada rute baru ke dermaga. Itu buat sopir yang jalan nanti malam.',
      reply: 'Kufoto dulu, ya. Habis itu balikin notanya ke sopir.',
    ),
    challenge: 'Kalau mobil ini jalan ke koperasi, Seno tagih utang bengkel hari ini juga. Kau mau bantu bayar semua?',
    challengeReply: 'Bengkelmu boleh cari cara bayar. Tapi jangan pakai mobil sopir dan beras warga buat nutup utang.',
    defeat: 'Surat timbang ada di bawah papan servis. Mobil yang berangkat duluan turun di Dermaga Sungai. Nurdin yang terima barangnya.',
    defeatReply: 'Serahkan suratnya ke sopir. Aku susul mobil yang udah jalan. Yang lain, tunggu sampai jalurnya jelas.',
    clue: 'Sopir mencatat jam berangkat dari radio. Jagoan punya waktu sampai senja untuk mengejar muatan sebelum dipindah ke perahu.',
  ),
  _StageScript(
    arrival: 'Di Dermaga Sungai, dua buruh membawa karung dari mobil boks ke perahu menjelang gelap. Kapal yang lebih besar menunggu di seberang. Nurdin menutup papan jalan supaya warga tak bisa mendekati tempat muat.',
    opening: {
      FighterId.raka: 'Ada nomor karung yang sama dengan surat timbang. Kalau perahu itu lepas, susah ngejarnya.',
      FighterId.sari: 'Radionya masih nyala. Dari sini mereka bisa kasih aba-aba ke kapal di seberang.',
      FighterId.bima: 'Bang, berhenti angkat dulu. Berat karung orang lain pun mesti jelas siapa yang terima.',
      FighterId.nala: 'Air lagi naik. Jangan ada yang loncat ke perahu, kita urus yang di papan dulu.',
      FighterId.fatih: 'Mesinnya udah hidup. Kau tetap di darat, Bang, biar kami yang ngomong sama Nurdin.',
    },
    first: _BeatDialogue(
      title: 'Karung pindah ke perahu',
      text: 'Katanya cuma pindah tempat sebentar. Tapi kami tak pernah dikasih alamat asli. Karung paling atas pun cap Kopdes masih jelas.',
      reply: 'Kalau tak ada surat yang benar, berhenti bongkar dulu. Biar kutanya tujuan kapalnya.',
    ),
    second: _BeatDialogue(
      title: 'Tanda dari seberang',
      text: 'Gudang Rantai. Tadi kudengar dari radio. Kalau lampu di seberang nyala dua kali, baru perahu jalan.',
      reply: 'Udah, jangan kasih aba-aba lagi. Kau tunjukkan jalan daratnya sama aku.',
    ),
    challenge: 'Aku dibayar antar sampai seberang. Kalau kelen mau ribut soal beras, ribut sama yang tanda tangan, bukan sama aku.',
    challengeReply: 'Ya kasih lihat yang tanda tangan, Din. Tahan perahunya dulu. Orang nunggu beras itu dari pagi.',
    defeat: 'Yang tanda tangan Seno. Semuanya disuruh masuk Gudang Rantai. Ini lembar penerimaannya, angka karungnya lengkap.',
    defeatReply: 'Perahunya ikat lagi, Din. Tolong jaga karung yang masih di sini. Aku susul sisanya ke gudang.',
    clue: 'Tali perahu diikat kembali. Lembar dari Nurdin memperlihatkan tujuan asli setiap kiriman dan nama orang yang menahan barang.',
  ),
  _StageScript(
    arrival: 'Malam di Gudang Rantai. Di balik pintunya ada tumpukan karung beras dengan cap dari berbagai desa. Seno sudah menyuruh orangnya mengunci halaman. Kalau surat asli sampai ke warga, tak ada lagi alasan untuk menahan kiriman.',
    opening: {
      FighterId.raka: 'Dari simpang sampai dermaga, semua ada tulisannya sekarang. Tinggal kita ambil buku penerimaannya.',
      FighterId.sari: 'Surat Arga, surat timbang, sama daftar kapal cocok semua. Tinggal cocokin isi gudangnya.',
      FighterId.bima: 'Nanti kita keluarkan karung sesuai daftar. Yang punya datang duluan, dia yang lihat pertama.',
      FighterId.nala: 'Banyak orang udah nunggu berasnya sampai malam. Jangan biarin satu mobil lagi keluar sembunyi-sembunyi.',
      FighterId.fatih: 'Tadi orang gudang bilang stok kosong. Dari celah pintu aja kelihatan karungnya sampai ke atas.',
    },
    first: _BeatDialogue(
      title: 'Karung di balik pintu',
      text: 'Seno bilang tunggu harga naik, baru boleh keluar. Di daftar muka ditulis gudangnya kosong, padahal kami yang ngangkat tadi.',
      reply: 'Cari buku penerimaan yang lengkap. Kalau kelen mau keluar, pintu samping masih terbuka.',
    ),
    second: _BeatDialogue(
      title: 'Buku penerimaan',
      text: 'Buku aslinya kutaruh di bawah meja. Alamat tiap kiriman ada di situ. Kunci pintu besar masih sama Seno.',
      reply: 'Kau ajak kawanmu keluar lewat samping, ya. Biar aku yang ngomong sama Seno.',
    ),
    challenge: 'Tunggu dua hari aja. Harga naik, aku bayar semua yang kerja. Kalau beras kubiarin lewat sekarang, untungnya ke mana?',
    challengeReply: 'Yang kerja dari pagi udah berhak dibayar. Orang Kopdes juga udah bayar berasnya. Bukakan pintu sekarang, Sen.',
    defeat: 'Kuncinya di kantong jaket. Buku yang kau pegang itu benar. Suruh sopir masuk, masih sempat mereka antar sebelum pagi.',
    defeatReply: 'Sopir ambil sesuai buku. Warga sama petani ikut hitung. Satu karung pun jangan salah tujuan.',
    clue: 'Mobil pertama kembali ke Kopdes menjelang pagi. Petani mencocokkan beratnya dengan catatan mereka, lalu warga membuka kembali gerai.',
  ),
];

const _miniDialogues = [
  (
    title: 'Penjaga Palang',
    intro: 'Siapa yang nyuruh kau angkat palangku? Tinggal satu mobil lagi. Sabar dikitlah.',
    reply: 'Satu mobilmu itu dari tadi. Yang mau pulang ini udah panjang antreannya.',
    defeat: 'Udah, kuangkat palangnya. Kalau soal boks yang tadi, tanya Bang Peluit. Itu dia di tugu.',
  ),
  (
    title: 'Penjaga Pintu Air',
    intro: 'Jangan mendekat. Kalau aku putar katupnya, jalur bawah langsung tenggelam.',
    reply: 'Airnya udah sampai ke rumah orang, Kak. Mundur dulu, biar kita tutup pintunya.',
    defeat: 'Si Rawa pegang tuas satunya. Panggil dia. Aku tahan yang ini.',
  ),
  (
    title: 'Penjaga Panel',
    intro: 'Kau yang nyuruh anak-anak ninggalin panel? Habis ini siapa yang jaga jalur mobilnya?',
    reply:
        'Biar mobilnya nunggu. Orang di jalan aja udah nggak nampak apa-apa.',
    defeat: 'Kutahan sakelarnya. Kalau mau hidup semua, panggil Guntur. Dia yang matiin dari sana.',
  ),
  (
    title: 'Tukang Timbang Gambir',
    intro: 'Satu peti pun nggak boleh bergeser sebelum Damar datang. Nanti aku pula yang dicari.',
    reply: 'Kau tengok ibu yang di situ. Dari pagi lapaknya belum bisa buka, Bang.',
    defeat: 'Yang sebelah kios sayur bisa kau geser. Yang lain tanya Damar. Itu dia datang.',
  ),
  (
    title: 'Penjaga Frekuensi',
    intro: 'Jangan dekati pos. Dari sini aja bisa kubikin kupingmu berdenging.',
    reply: 'Kecilkan dulu, Bang. Orang di tikungan udah nggak dengar klakson.',
    defeat: 'Frekuensiku udah kumatiin. Arga masih bisa putar semua dari dalam pos.',
  ),
  (
    title: 'Penjaga Berkas',
    intro: 'Bongkar apa? Suratnya belum kucap. Kalau kau suruh sopir buka bak, kubatalkan semua.',
    reply: 'Cak lihat, nomor mobilnya sama di dua surat. Siapa yang nyuruh kau ubah tujuannya?',
    defeat: 'Raksa yang bawa kertas satunya. Kau tanya dia sendiri. Itu dia dari arah gerai.',
  ),
  (
    title: 'Penjaga Timbangan',
    intro: 'Eh, jangan geser timbangan itu. Rudi udah bilang angka di buku yang dipakai.',
    reply: 'Kalau angkanya betul, kenapa kau hadapkan timbangannya ke tembok?',
    defeat: 'Udah kuputar. Soal berat di buku, tanya Rudi. Dia yang tulis tadi pagi.',
  ),
  (
    title: 'Kepala Servis',
    intro: 'Kunci mobilnya taruh lagi. Selama Jaka belum suruh jalan, nggak ada yang keluar dari bengkel.',
    reply: 'Mobilnya udah siap dari tadi, Kak. Sopirnya pun nunggu. Apa lagi yang mau ditahan?',
    defeat: 'Kutahan pintu biar nggak ditutup lagi. Kau temui Jaka. Catatan rutenya sama dia.',
  ),
  (
    title: 'Penjaga Tambatan',
    intro: 'Menjauh dari tali itu. Perahunya masih nunggu aba-aba.',
    reply: 'Itu beras buat Kopdes, Bang. Ikat lagi perahunya. Jangan sampai lepas.',
    defeat: 'Kubelit lagi talinya. Kalau mau tahu siapa yang suruh muat, Nurdin yang terima suratnya.',
  ),
  (
    title: 'Mandor Rak',
    intro:
        'Buku itu taruh di meja lagi. Yang boleh buka pintu besar cuma Seno.',
    reply: 'Yang kutanya cuma ke mana berasnya. Kok sampai pintu pun harus dikunci?',
    defeat: 'Ambil bukunya. Seno masih di lorong rak. Dia sendiri yang pegang kunci.',
  ),
];

const _aftermathTitles = [
  'Jalan dibuka',
  'Jalan dibuka',
  'Jalan dibuka',
  'Jalan dibuka',
  'Surat di bawah pemancar',
  'Gudang Kopdes dibuka',
  'Timbangan dibuka lagi',
  'Mobil siap jalan',
  'Perahu tetap di tepi',
  'Kiriman pulang',
];

StoryScene getStoryScene(int stageIndex, FighterId heroId, StoryBeat beat) {
  final stage = math.max(0, math.min(stages.length - 1, stageIndex));
  final script = _scripts[stage];
  final location = stages[stage];
  final boss = bosses[stage];
  final miniBoss = miniBosses[stage];
  final mini = _miniDialogues[stage];
  final hero = fighters[heroId]!;
  final number = stageNumber(stage);
  final chapter = stage >= firstSeasonStageCount ? 'MUSIM 2 · ' : '';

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
        compactPortrait: stage >= firstSeasonStageCount,
        role: StoryRole.boss,
      );

  StoryLine miniLine(String text, {bool defeated = false}) => StoryLine(
    speaker: miniBoss.name,
    text: text,
    portrait:
        'assets/game/enemies/minibosses/${location.enemyCrew}/${defeated ? 'grounded' : 'portrait'}.png',
    defeated: defeated,
    compactPortrait: true,
    role: StoryRole.boss,
  );

  switch (beat) {
    case StoryBeat.arrival:
      return StoryScene(
        kicker: '${chapter}STAGE $number · ${location.time}',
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
            location.runnerName,
            script.second.text,
            'assets/game/enemies/crews/${location.enemyCrew}/portrait.png',
          ),
          heroLine(script.second.reply),
        ],
      );
    case StoryBeat.miniBossEntrance:
      return StoryScene(
        kicker: 'MINI-BOS · GELOMBANG 4',
        title: miniBoss.name,
        subtitle: mini.title,
        stageImage: location.image,
        lines: [miniLine(mini.intro), heroLine(mini.reply)],
      );
    case StoryBeat.bossEntrance:
      return StoryScene(
        kicker: 'BOS UTAMA · GELOMBANG 5',
        title: boss.name,
        subtitle: boss.title,
        stageImage: location.image,
        lines: [
          miniLine(mini.defeat, defeated: true),
          bossLine(script.challenge),
          heroLine(script.challengeReply),
        ],
      );
    case StoryBeat.bossDefeat:
      return StoryScene(
        kicker: 'BOS $number TUMBANG',
        title: _aftermathTitles[stage],
        stageImage: location.image,
        lines: [
          bossLine(
            script.defeat,
            portrait: bossDefeatArt(location.enemyCrew).portrait,
            defeated: true,
          ),
          heroLine(script.defeatReply),
          other('Narator', script.clue),
        ],
      );
  }
}
