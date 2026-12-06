import 'package:flutter_test/flutter_test.dart';
import 'package:magic_pinecone_course_demo/features/course_selection/data/course_repository.dart';
import 'package:magic_pinecone_course_demo/features/course_selection/data/course_share_url.dart';

void main() {
  test('buildCourseShareUrl uses GitHub Pages project path with share code', () {
    final shareUrl = buildCourseShareUrl(
      baseUri: Uri.parse(
        'https://magic-pinecone.github.io/magic-pinecone-lite/',
      ),
      code: 'Z21EeqHRw',
    );

    expect(
      shareUrl.toString(),
      'https://magic-pinecone.github.io/magic-pinecone-lite?s=115-2&c=Z21EeqHRw#',
    );
  });

  test('buildCourseShareUrl falls back to production URL on localhost', () {
    final shareUrl = buildCourseShareUrl(
      baseUri: Uri.parse('http://localhost:5173/'),
      code: 'Z21EeqHRw',
    );

    expect(
      shareUrl.toString(),
      'https://magic-pinecone.github.io/magic-pinecone-lite?s=115-2&c=Z21EeqHRw#',
    );
  });

  test('removeCourseShareCode clears only the shared course parameter', () {
    final cleanUrl = removeCourseShareCode(
      Uri.parse(
        'https://magic-pinecone.github.io/magic-pinecone-lite?s=115-2&c=Z21EeqHRw&tab=course#',
      ),
    );

    expect(
      cleanUrl.toString(),
      'https://magic-pinecone.github.io/magic-pinecone-lite?tab=course#',
    );
  });

  test(
    'removeCourseShareCode clears the query when c is the only parameter',
    () {
      final cleanUrl = removeCourseShareCode(
        Uri.parse(
          'https://magic-pinecone.github.io/magic-pinecone-lite?c=Z21EeqHRw#',
        ),
      );

      expect(
        cleanUrl.toString(),
        'https://magic-pinecone.github.io/magic-pinecone-lite#',
      );
    },
  );

  group('courseShareCodeFromUri', () {
    Uri link(String query) => Uri.parse(
      'https://magic-pinecone.github.io/magic-pinecone-lite?$query',
    );

    test('accepts a code from the current semester', () {
      final uri = link('s=$courseDataSemester&c=Z21EeqHRw');
      expect(courseShareCodeFromUri(uri), 'Z21EeqHRw');
      expect(hasOtherSemesterShareCode(uri), isFalse);
    });

    test('rejects a code from another semester', () {
      final uri = link('s=115-1&c=Z21EeqHRw');
      expect(courseShareCodeFromUri(uri), isNull);
      expect(hasOtherSemesterShareCode(uri), isTrue);
    });

    test('rejects a legacy code without a semester', () {
      final uri = link('c=Z21EeqHRw');
      expect(courseShareCodeFromUri(uri), isNull);
      expect(hasOtherSemesterShareCode(uri), isTrue);
    });

    test('ignores links without a code', () {
      final uri = link('s=$courseDataSemester&c=%20');
      expect(courseShareCodeFromUri(uri), isNull);
      expect(hasOtherSemesterShareCode(uri), isFalse);
    });

    test('round-trips a link built by buildCourseShareUrl', () {
      final uri = buildCourseShareUrl(baseUri: link(''), code: 'Z21EeqHRw');
      expect(courseShareCodeFromUri(uri), 'Z21EeqHRw');
    });
  });
}
