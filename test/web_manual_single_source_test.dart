// Spec 036 Block D — the web manual (docs/manual/, the App Store Support URL)
// is generated from the same content as the PDFs (tools/docgen). Guards:
//   • the committed pages are exactly what the generator produces (nobody
//     edits them by hand, nobody changes the content without regenerating);
//   • every language page carries the contact line Apple requires, and links
//     to the other two languages.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('committed web manual matches tools/docgen output', () async {
    final result = await Process.run('python3', [
      'tools/docgen/web.py',
      '--check',
    ]);
    expect(
      result.exitCode,
      0,
      reason: 'stale web manual — run python3 tools/docgen/web.py\n'
          '${result.stdout}${result.stderr}',
    );
  });

  const pages = {
    'en': 'docs/manual/index.md',
    'ca': 'docs/manual/ca/index.md',
    'es': 'docs/manual/es/index.md',
  };

  for (final entry in pages.entries) {
    test('${entry.key} page has the contact line and the language links', () {
      final text = File(entry.value).readAsStringSync();
      expect(text, contains('mailto:rafael.pous@gmail.com'));
      for (final label in ['English', 'Català', 'Español']) {
        expect(text, contains(label));
      }
    });
  }
}
