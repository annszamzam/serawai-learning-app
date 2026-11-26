import 'package:flutter/material.dart';

class CultureSection {
  const CultureSection({
    required this.headingId,
    required this.headingSrw,
    required this.bodyId,
    required this.bodySrw,
  });

  final String headingId;
  final String headingSrw;
  final String bodyId;
  final String bodySrw;
}

class CultureSource {
  const CultureSource({
    required this.title,
    required this.url,
    this.detail = '',
  });

  final String title;
  final String url;
  final String detail;
}

class CultureArticle {
  const CultureArticle({
    required this.id,
    required this.icon,
    required this.titleId,
    required this.titleSrw,
    required this.summaryId,
    required this.summarySrw,
    required this.sections,
    required this.sources,
  });

  final String id;
  final IconData icon;
  final String titleId;
  final String titleSrw;
  final String summaryId;
  final String summarySrw;
  final List<CultureSection> sections;
  final List<CultureSource> sources;

  String title(bool isSerawai) => isSerawai ? titleSrw : titleId;
  String summary(bool isSerawai) => isSerawai ? summarySrw : summaryId;
}

class CultureVideo {
  const CultureVideo({
    required this.id,
    required this.videoId,
    required this.titleId,
    required this.titleSrw,
    required this.descriptionId,
    required this.descriptionSrw,
    required this.sourceLabel,
    this.sourceUrl,
    this.contextNoteId = '',
    this.contextNoteSrw = '',
    this.isRecordedLive = false,
  });

  final String id;
  final String videoId;
  final String titleId;
  final String titleSrw;
  final String descriptionId;
  final String descriptionSrw;
  final String sourceLabel;
  final String? sourceUrl;
  final String contextNoteId;
  final String contextNoteSrw;
  final bool isRecordedLive;

  String get youtubeUrl => 'https://www.youtube.com/watch?v=$videoId';
  String get thumbnailUrl => 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

  String title(bool isSerawai) => isSerawai ? titleSrw : titleId;
  String description(bool isSerawai) =>
      isSerawai ? descriptionSrw : descriptionId;
  String contextNote(bool isSerawai) =>
      isSerawai ? contextNoteSrw : contextNoteId;
}

class CultureContent {
  CultureContent._();

  static const CultureSource perdaSource = CultureSource(
    title: 'Peraturan Daerah Kabupaten Bengkulu Selatan Nomor 6 Tahun 2024 tentang Adat Istiadat',
    url: 'https://dikbud-kab-bs.com/tenanteaf4e3db-f7df-41fc-a040-1cc117207cfd/documents/01JY2YRMJVPQQY7M8651Y8203E.pdf',
    detail: 'Bagian Bedindang, upacara adat, dan kearifan lokal.',
  );

  static const CultureSource hasanadiSource = CultureSource(
    title: 'Hasanadi (2018), Seni Dendang Bengkulu Selatan',
    url: 'https://repositori.kemendikdasmen.go.id/14554/1/4.%20Hasanadi.pdf',
    detail: 'Jurnal Penelitian Sejarah dan Budaya, Vol. 4 No. 2.',
  );

  static const CultureSource conservationSource = CultureSource(
    title: 'Sari & Fitriani (2025), Konservasi Budaya Seni Dendang Masyarakat Serawai',
    url: 'https://doi.org/10.24036/csjar.v7i2.211',
    detail: 'Culture & Society: Journal of Anthropological Research, 7(2), 70–83.',
  );

  static const List<CultureArticle> articles = [
    CultureArticle(
      id: 'pantun',
      icon: Icons.auto_stories_rounded,
      titleId: 'Pantun Serawai',
      titleSrw: 'Pantun Serawai',
      summaryId: 'Sastra lisan untuk menyampaikan perasaan, nasihat, dan hiburan.',
      summarySrw: 'Sasatra lisan batan nyampaika ati, nasihat, ngan hiburan.',
      sections: [
        CultureSection(
          headingId: 'Pantun sebagai sastra lisan',
          headingSrw: 'Pantun sebagai sasatra lisan',
          bodyId: 'Dalam catatan penelitian Seni Dendang Bengkulu Selatan, pantun berhubungan dengan ungkapan perasaan dan kata hati yang disusun dalam kalimat berirama. Tuturan berirama itu kemudian menjadi bagian dari seni dendang dan diwariskan melalui pertunjukan serta penuturan.',
          bodySrw: 'Dalam catatan penelitian Seni Dendang Bengkulu Selatan, pantun berhubungan ngan ungkapan ati yang disusun dalam kato berirama. Tuturan berirama itu jadi bagian dari seni dendang dan diwariska liwat pertunjukan serta tuturan.',
        ),
        CultureSection(
          headingId: 'Tema dan isi pantun',
          headingSrw: 'Tema ngan isi pantun',
          bodyId: 'Pantun yang muncul dalam ragam seni dendang dapat berisi nasihat, jenaka, percintaan, etika pergaulan, dan pesan agama. Tema mengikuti konteks acara, penutur, dan suasana pertunjukan.',
          bodySrw: 'Pantun dalam ragam seni dendang pacak berisi nasihat, jenaka, percintaan, etika pergaulan, ngan pesan agama. Temau mengikuti acara, orang yang bedendang, ngan suasana pertunjukan.',
        ),
        CultureSection(
          headingId: 'Pantun bersahut',
          headingSrw: 'Pantun besahut',
          bodyId: 'Dalam bedendang, pantun dapat dilantunkan secara bergantian. Satu pendendang menyampaikan pantun, lalu pendendang atau penari lain menjawabnya. Pola bersahut membuat pertunjukan terasa seperti percakapan yang hidup.',
          bodySrw: 'Dalam bedendang, pantun pacak didendangka begantian. Satu pendendang nyampaika pantun, lalu pendendang atau penari lain nyaut. Carau besahut ni mbuat pertunjukan terasa macam percakapan yang hidup.',
        ),
      ],
      sources: [hasanadiSource, perdaSource],
    ),
    CultureArticle(
      id: 'bedindang',
      icon: Icons.groups_rounded,
      titleId: 'Seni Bedindang',
      titleSrw: 'Seni Bedindang',
      summaryId: 'Perpaduan pantun bersahut, musik tradisional, dan tarian.',
      summarySrw: 'Perpaduan pantun besahut, musik tradisional, ngan tari.',
      sections: [
        CultureSection(
          headingId: 'Apa itu Bedindang?',
          headingSrw: 'Apo itu Bedindang?',
          bodyId: 'Bedindang atau seni dendang merupakan seni pertunjukan tradisional masyarakat Serawai. Peraturan Daerah Kabupaten Bengkulu Selatan Nomor 6 Tahun 2024 menjelaskannya sebagai seni yang memadukan ungkapan perasaan, pantun berbalas atau bersahut, dan gerak tari dengan iringan musik seperti biola dan rebana.',
          bodySrw: 'Bedindang atau seni dendang ialah kesenian tradisional masyarakat Serawai. Bedindang ngumpulka ungkapan ati, pantun besahut, ngan gerak tari yang diiringi musik macam biola ngan rebana.',
        ),
        CultureSection(
          headingId: 'Kapan ditampilkan?',
          headingSrw: 'Kapan ditampilka?',
          bodyId: 'Catatan budaya Bengkulu Selatan menyebut bedindang hadir dalam bimbang atau perayaan pernikahan adat. Penelitian Hasanadi juga mencatat pertunjukan pada kegiatan syukuran, memotong rambut anak, sunah rasul, mendiami rumah baru, dan resepsi pernikahan.',
          bodySrw: 'Catatan budaya Bengkulu Selatan nyebut bedindang ditampilka dalam bimbang atau perayaan pernikahan adat. Penelitian Hasanadi juo mencatat pertunjukan pada acara syukuran, cukur rambut anak, sunah rasul, masuk rumah baru, ngan resepsi pernikahan.',
        ),
        CultureSection(
          headingId: 'Dua bentuk pertunjukan',
          headingSrw: 'Duo bentuk pertunjukan',
          bodyId: 'Peraturan Daerah mencatat dua bentuk: Bedendang Nunggu Buak Masak dan Bedendang Mutus Tari. Bentuk pertama memiliki rangkaian lebih singkat, sedangkan Mutus Tari berlanjut sampai rangkaian tari penutup seperti tari kain panjang dan tari rendai. Rincian pelaksanaan dapat mengikuti kebiasaan kelompok atau wilayah setempat.',
          bodySrw: 'Peraturan Daerah nyatat duo bentuk: Bedendang Nunggu Buak Masak ngan Bedendang Mutus Tari. Bentuk pertamau rangkaiannyo lebih singkat, sedangkan Mutus Tari diteruska sampai tari penutup macam tari kain panjang ngan tari rendai. Rincian pelaksanaan pacak mengikuti kebiasaan kelompok atau daerah masing-masing.',
        ),
      ],
      sources: [perdaSource, hasanadiSource],
    ),
    CultureArticle(
      id: 'ragam',
      icon: Icons.theater_comedy_rounded,
      titleId: 'Ragam Dendang dan Tari',
      titleSrw: 'Ragam Dendang ngan Tari',
      summaryId: 'Kenali beberapa nama dendang dan tarian yang tercatat dalam tradisi.',
      summarySrw: 'Kenali beberapa namau dendang ngan tari yang tercatat dalam tradisi.',
      sections: [
        CultureSection(
          headingId: 'Nama ragam dendang',
          headingSrw: 'Namau ragam dendang',
          bodyId: 'Dokumen adat dan penelitian mencatat beberapa nama dalam rangkaian seni dendang, antara lain dendang belidang, lagu dua, kuyang mandi, ketapang, teraja, mambang, rampai, mati dibunuh, dan talibun. Nama serta susunannya tidak harus sama pada setiap kelompok atau pertunjukan.',
          bodySrw: 'Dokumen adat ngan penelitian nyatat beberapa namau dalam rangkaian seni dendang, di antaranyo dendang belidang, lagu duo, kuyang mandi, ketapang, teraja, mambang, rampai, mati dibunuh, ngan talibun. Namau ngan susunannyo pacak bedau pada tiap kelompok atau pertunjukan.',
        ),
        CultureSection(
          headingId: 'Contoh tarian',
          headingSrw: 'Contoh tari',
          bodyId: 'Tarian yang disebut dalam catatan budaya meliputi tari lemas, tari sapu tangan, tari piring, tari mabuak, tari mak inang, tari payung atau pulau pinang, tari berempat, tari redok, tari kain panjang, dan tari rendai. Beberapa tarian dilakukan sambil berbalas pantun.',
          bodySrw: 'Tari yang disebut dalam catatan budaya di antaranyo tari lemas, tari sapu tangan, tari piring, tari mabuak, tari mak inang, tari payung atau pulau pinang, tari berempat, tari redok, tari kain panjang, ngan tari rendai. Beberapa tari dilakuka sambil besahut pantun.',
        ),
        CultureSection(
          headingId: 'Catatan penting',
          headingSrw: 'Catatan penting',
          bodyId: 'Daftar ini merupakan contoh nama yang ditemukan dalam sumber tertulis, bukan urutan wajib untuk semua pertunjukan. Praktik dan penyebutan dapat berbeda menurut kampung, sanggar, dan kesepakatan adat.',
          bodySrw: 'Daftar ni contoh namau yang ditemuka dalam sumber tertulis, bukan urutan wajib untuk seluruh pertunjukan. Carau pelaksanaan ngan penyebutan pacak bedau menurut dusun, sanggar, ngan kesepakatan adat.',
        ),
      ],
      sources: [perdaSource, hasanadiSource],
    ),
    CultureArticle(
      id: 'musik',
      icon: Icons.music_note_rounded,
      titleId: 'Alat Musik dan Perlengkapan',
      titleSrw: 'Alat Musik ngan Perlengkapan',
      summaryId: 'Alat pengiring dan perlengkapan yang membantu jalannya pertunjukan.',
      summarySrw: 'Alat pengiring ngan perlengkapan batan ngiringi pertunjukan.',
      sections: [
        CultureSection(
          headingId: 'Alat musik pengiring',
          headingSrw: 'Alat musik pengiring',
          bodyId: 'Sumber adat Bengkulu Selatan menyebut rebana, gendang panjang, biola, dan serunai sebagai alat yang digunakan dalam seni dendang. Penelitian Hasanadi juga menjelaskan bahwa rebana, biola, dan serunai mengiringi pendendang serta penari.',
          bodySrw: 'Sumber adat Bengkulu Selatan nyebut rebana, gendang panjang, biola, ngan serunai sebagai alat yang dipakai dalam seni dendang. Rebana, biola, ngan serunai ngiringi pendendang serta penari.',
        ),
        CultureSection(
          headingId: 'Perlengkapan tari',
          headingSrw: 'Perlengkapan tari',
          bodyId: 'Perlengkapan yang tercatat antara lain kain panjang, sapu tangan, piring, cincin, selendang, dan payung. Benda-benda tersebut bukan semuanya alat musik; sebagian dipakai penari sebagai bagian dari gerak dan tampilan tari.',
          bodySrw: 'Perlengkapan yang tercatat di antaranyo kain panjang, sapu tangan, piring, cincin, selendang, ngan payung. Benda-benda ni bukan semuanyo alat musik; sebagian dipakai penari dalam gerak ngan tampilan tari.',
        ),
      ],
      sources: [perdaSource, hasanadiSource],
    ),
    CultureArticle(
      id: 'nilai',
      icon: Icons.favorite_rounded,
      titleId: 'Nilai Budaya dan Pelestarian',
      titleSrw: 'Nilai Budaya ngan Pelestarian',
      summaryId: 'Nilai seni, pendidikan, kebersamaan, dan upaya menjaga warisan.',
      summarySrw: 'Nilai seni, pendidikan, kebersamaan, ngan usaha njago warisan.',
      sections: [
        CultureSection(
          headingId: 'Nilai yang diwariskan',
          headingSrw: 'Nilai yang diwariska',
          bodyId: 'Penelitian Hasanadi menguraikan nilai seni, pendidikan, pengorbanan, serta agama dan kepercayaan dalam seni dendang. Teks pantun, gerak tari, tata busana, dan interaksi dengan khalayak menjadi bagian dari penyampaian nilai tersebut.',
          bodySrw: 'Penelitian Hasanadi nguraika nilai seni, pendidikan, pengorbanan, serta agama ngan kepercayaan dalam seni dendang. Isi pantun, gerak tari, pakaian, ngan hubungan ngan penonton jadi bagian dari nyampaika nilai itu.',
        ),
        CultureSection(
          headingId: 'Upaya pelestarian',
          headingSrw: 'Usaha pelestarian',
          bodyId: 'Penelitian Sari dan Fitriani tentang Sanggar Tiga Serangkai di Desa Suka Bandung mencatat beberapa upaya: mengenalkan seni dendang kepada generasi penerus, melatih generasi muda, mengadakan pertunjukan atau lomba, mempromosikan melalui media sosial, dan menyesuaikan durasi pertunjukan tanpa menghilangkan maknanya.',
          bodySrw: 'Penelitian Sari ngan Fitriani tentang Sanggar Tiga Serangkai di Desa Suka Bandung nyatat beberapa usaha: ngenalka seni dendang ke generasi penerus, ngelatih anak mudo, ngadaka pertunjukan atau lomba, ngenalka liwat media sosial, ngan nyesuaika lamonyo pertunjukan tanpa ngilangka maknau.',
        ),
        CultureSection(
          headingId: 'Peran generasi muda',
          headingSrw: 'Peran generasi mudo',
          bodyId: 'Belajar pantun, menonton dokumentasi, bertanya kepada seniman atau tokoh adat, dan ikut kegiatan sanggar merupakan cara untuk ikut menjaga tradisi. Penjelasan dalam aplikasi ini menjadi pengantar belajar, bukan pengganti pengetahuan dan arahan pemangku adat setempat.',
          bodySrw: 'Melajaghi pantun, nonton dokumentasi, betanyo ke seniman atau tokoh adat, ngan ikut kegiatan sanggar jadi carau batan njago tradisi. Penjelasan dalam aplikasi ni pengantar belajagh, bukan pengganti pengetahuan ngan arahan pemangku adat setempat.',
        ),
      ],
      sources: [conservationSource, hasanadiSource, perdaSource],
    ),
    CultureArticle(
      id: 'istilah',
      icon: Icons.menu_book_rounded,
      titleId: 'Istilah dalam Tradisi',
      titleSrw: 'Istilah dalam Tradisi',
      summaryId: 'Beberapa istilah adat yang muncul dalam catatan Bedindang.',
      summarySrw: 'Beberapa istilah adat yang muncul dalam catatan Bedindang.',
      sections: [
        CultureSection(
          headingId: 'Belabar',
          headingSrw: 'Belabar',
          bodyId: 'Belabar adalah tempat berlangsungnya bimbang makan sepagi dan acara bedindang dalam pesta pernikahan adat.',
          bodySrw: 'Belabar ialah tempat dilaksanakannyo bimbang makan sepagi ngan acara bedindang dalam pesta pernikahan adat.',
        ),
        CultureSection(
          headingId: 'Jenang dan juadah',
          headingSrw: 'Jenang ngan juadah',
          bodyId: 'Dalam catatan Peraturan Daerah, jenang adalah orang yang menyajikan juadah. Juadah merupakan hidangan yang disajikan kepada anggota majelis bedindang ketika beristirahat.',
          bodySrw: 'Dalam catatan Peraturan Daerah, jenang ialah orang yang nyajika juadah. Juadah ialah hidangan batan anggota majelis bedindang waktu istirahat.',
        ),
        CultureSection(
          headingId: 'Nunggu Buak Masak dan Mutus Tari',
          headingSrw: 'Nunggu Buak Masak ngan Mutus Tari',
          bodyId: 'Keduanya merupakan bentuk bedindang yang dicatat dalam adat Bengkulu Selatan. Nunggu Buak Masak memiliki rangkaian lebih singkat, sedangkan Mutus Tari berlangsung sampai rangkaian tari penutup. Rincian tradisi dapat berbeda menurut pelaksanaan setempat.',
          bodySrw: 'Keduonyo bentuk bedindang yang tercatat dalam adat Bengkulu Selatan. Nunggu Buak Masak rangkaiannyo lebih singkat, sedangkan Mutus Tari diteruska sampai tari penutup. Rincian tradisi pacak bedau menurut pelaksanaan setempat.',
        ),
      ],
      sources: [perdaSource],
    ),
  ];

  static const List<CultureVideo> videos = [
    CultureVideo(
      id: 'sanggar-tiga-serangkai',
      videoId: 'MPPJ_WRQyks',
      titleId: 'Dokumentasi Seni Dendang Serawai – Sanggar Tiga Serangkai',
      titleSrw: 'Dokumentasi Seni Dendang Serawai – Sanggar Tiga Serangkai',
      descriptionId: 'Dokumentasi Seni Dendang Serawai yang dirujuk dalam penelitian konservasi budaya Sanggar Tiga Serangkai di Desa Suka Bandung, Bengkulu Selatan.',
      descriptionSrw: 'Dokumentasi Seni Dendang Serawai yang dirujuk dalam penelitian konservasi budaya Sanggar Tiga Serangkai di Desa Suka Bandung, Bengkulu Selatan.',
      sourceLabel: 'Sari & Fitriani (2025)',
      sourceUrl: 'https://culture.ppj.unp.ac.id/index.php/csjar/article/view/211',
    ),
    CultureVideo(
      id: 'tari-andun-gema-serunai',
      videoId: '6ItJIufEC-M',
      titleId: 'Tari Andun Bengkulu Selatan – Sanggar Tari Gema Serunai',
      titleSrw: 'Tari Andun Bengkulu Selatan – Sanggar Tari Gema Serunai',
      descriptionId: 'Pertunjukan Tari Andun oleh Sanggar Tari Gema Serunai. Tari Andun merupakan salah satu tari tradisional yang hidup dalam masyarakat Serawai Bengkulu Selatan.',
      descriptionSrw: 'Pertunjukan Tari Andun oleh Sanggar Tari Gema Serunai. Tari Andun ialah salah satu tari tradisional yang hidup dalam masyarakat Serawai Bengkulu Selatan.',
      sourceLabel: 'Sanggar Tari Gema Serunai',
    ),
    CultureVideo(
      id: 'tari-persembahan-gema-serunai',
      videoId: '7nXYSQLL_Go',
      titleId: 'Tari Persembahan – Sanggar Seni Gema Serunai Manna',
      titleSrw: 'Tari Persembahan – Sanggar Seni Gema Serunai Manna',
      descriptionId: 'Dokumentasi Tari Persembahan dari Sanggar Seni Gema Serunai Manna, Bengkulu Selatan, dalam program fasilitasi pelestarian nilai budaya.',
      descriptionSrw: 'Dokumentasi Tari Persembahan dari Sanggar Seni Gema Serunai Manna, Bengkulu Selatan, dalam program fasilitasi pelestarian nilai budaya.',
      sourceLabel: 'Balai Pelestarian Nilai Budaya / bpkebudayaansumbar',
      contextNoteId: 'Video berasal dari kanal pelestarian budaya dan menampilkan sanggar dari Kabupaten Bengkulu Selatan.',
      contextNoteSrw: 'Video berasal dari kanal pelestarian budaya dan menampilka sanggar dari Kabupaten Bengkulu Selatan.',
    ),
    CultureVideo(
      id: 'tari-lenggang-serawai',
      videoId: '9NwvKI015NE',
      titleId: 'Tari Lenggang Serawai | Bengkulu Selatan',
      titleSrw: 'Tari Lenggang Serawai | Bengkulu Selatan',
      descriptionId: 'Dokumentasi Tari Lenggang Serawai dari Bengkulu Selatan yang digunakan sebagai materi pengenalan seni pertunjukan Serawai.',
      descriptionSrw: 'Dokumentasi Tari Lenggang Serawai dari Bengkulu Selatan batan bahan ngenal seni pertunjukan Serawai.',
      sourceLabel: 'ELL Story Line',
    ),
    CultureVideo(
      id: 'mengenal-tari-andun',
      videoId: 'ecpZ3xnBCZs',
      titleId: 'Mengenal Tari Andun – Budaya Tradisional Bengkulu Selatan',
      titleSrw: 'Mengenal Tari Andun – Budaya Tradisional Bengkulu Selatan',
      descriptionId: 'Video edukasi yang menjelaskan Tari Andun sebagai budaya tradisional Bengkulu Selatan yang berkembang pada masyarakat Serawai.',
      descriptionSrw: 'Video edukasi yang njelaska Tari Andun sebagai budaya tradisional Bengkulu Selatan yang berkembang pada masyarakat Serawai.',
      sourceLabel: 'Materi edukasi Universitas Bengkulu',
    ),
  ];
}
