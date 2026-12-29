import 'package:badgemagic/others/converters.dart';
import 'package:badgemagic/others/japanese_glyphs.dart';
import 'package:badgemagic/providers/font_provider.dart';
import 'package:badgemagic/providers/service_locator.dart';
import 'package:badgemagic/view/widgets/badge_text_input_field.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(setupLocator);

  test(
      'Message to hex function should be able to generate the hex with skipping invalid characters',
      () async {
    Converters converters = Converters();
    const String message = "Hii!";
    List<String> result = await converters.messageTohex(message, false);
    List<String> expected = [
      "00c6c6c6c6fec6c6c6c600",
      "00636300e763636363f700",
      "00183c3c3c181800189800"
    ];
    expect(result, expected);
  });

  test('Japanese text survives the input filter alongside emoji', () {
    const message = '「こんにちは、世界！」バッジ・コーヒー。';
    expect(
        '${message}😀'
            .replaceAll(BadgeTextInputField.unsupportedEmojiPattern, ' '),
        '$message ');
  });

  test('Japanese glyphs fit the 8 by 11 badge format', () {
    final bitmap = RegExp(r'^[0-9a-f]{22}$');
    for (final entry in japaneseGlyphs.entries) {
      expect(BadgeTextInputField.unsupportedEmojiPattern.hasMatch(entry.key),
          isFalse, reason: entry.key);
      expect(entry.value, matches(bitmap), reason: entry.key);
      if (entry.key != '　') {
        expect(entry.value, isNot('0000000000000000000000'), reason: entry.key);
      }
    }
  });

  test('Kana and kanji produce distinct LED pixels with any font', () async {
    final converters = Converters();
    final fonts = getIt<FontProvider>();
    addTearDown(() => fonts.changeFont(null));
    for (final font in [null, 'Test font']) {
      fonts.changeFont(font);
      expect(await converters.messageTohex('あ', false),
          ['0000207c203c6ab2640000']);
      expect(await converters.messageTohex('ア', false),
          ['0000fc0428302020400000']);
      expect(await converters.messageTohex('日', false),
          ['0000fc8484fc8484fc0000']);
    }
  });

  test('Japanese and Latin text preserve animation frame breaks', () async {
    final converters = Converters();
    final frames = await converters.messageTohex('Aあ|バッジ', false);
    expect(frames, hasLength(12));
    expect(frames.take(2), await converters.messageTohex('Aあ', false));
    expect(frames.skip(6).take(3), await converters.messageTohex('バッジ', false));
  });

  test('Converts a simple 2x2 bitmap to LED hex', () {
    List<List<int>> image = [
      [1, 0],
      [0, 1]
    ];

    List<String> result = Converters.convertBitmapToLEDHex(image, true);

    expect(result, ["1008"]);
  });
}
