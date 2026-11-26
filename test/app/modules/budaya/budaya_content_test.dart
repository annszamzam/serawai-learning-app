import 'package:flutter_test/flutter_test.dart';
import 'package:serawai_learning_app/app/modules/budaya/data/budaya_content.dart';

void main() {
  group('CultureContent', () {
    test('memiliki topik budaya dan sumber rujukan', () {
      expect(CultureContent.articles.length, greaterThanOrEqualTo(5));

      for (final article in CultureContent.articles) {
        expect(article.id, isNotEmpty);
        expect(article.titleId, isNotEmpty);
        expect(article.titleSrw, isNotEmpty);
        expect(article.sections, isNotEmpty);
        expect(article.sources, isNotEmpty);
      }
    });

    test('video menggunakan ID YouTube yang valid dan judul tersedia', () {
      expect(CultureContent.videos.length, greaterThanOrEqualTo(3));
      final videoIds = <String>{};

      for (final video in CultureContent.videos) {
        expect(RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(video.videoId), isTrue);
        expect(video.titleId, isNotEmpty);
        expect(video.titleSrw, isNotEmpty);
        expect(videoIds.add(video.videoId), isTrue);
      }
    });
  });
}
