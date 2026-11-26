import 'package:flutter_test/flutter_test.dart';

import 'package:serawai_learning_app/app/modules/budaya/data/budaya_content.dart';

void main() {
  group('CultureContent videos', () {
    test('daftar video budaya memiliki ID YouTube unik', () {
      final ids = CultureContent.videos.map((video) => video.videoId).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids, isNotEmpty);
    });

    test('video lama yang bermasalah sudah tidak ditampilkan', () {
      final ids = CultureContent.videos.map((video) => video.videoId).toSet();
      expect(ids.contains('OMbefX1OsmI'), isFalse);
      expect(ids.contains('YXGdPgaApvE'), isFalse);
    });

    test('video pengganti budaya Bengkulu Selatan tersedia dalam daftar', () {
      final ids = CultureContent.videos.map((video) => video.videoId).toSet();
      expect(ids.contains('6ItJIufEC-M'), isTrue);
      expect(ids.contains('7nXYSQLL_Go'), isTrue);
      expect(ids.contains('9NwvKI015NE'), isTrue);
    });
  });
}
