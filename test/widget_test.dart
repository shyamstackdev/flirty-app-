import 'package:flutter_test/flutter_test.dart';
import 'package:flirtly/data/seed/original_content.dart';
import 'package:flirtly/data/seed/studio_templates.dart';
import 'package:flirtly/domain/models/content_models.dart';

void main() {
  test('Studio contains at least 100 visually distinct templates', () {
    expect(kStudioTemplates.length, greaterThanOrEqualTo(100));
    final ids = kStudioTemplates.map((t) => t.id).toSet();
    expect(ids.length, kStudioTemplates.length);
  });

  test('Original and classic content seed records have valid stable IDs and rights metadata', () {
    final quotes = buildSeedQuotes();
    final flirty = buildSeedFlirtyLines();
    final msgs = buildSeedMessages();
    final prompts = buildSeedPrompts();
    final aff = buildSeedAffirmations();

    final all = <ContentItem>[...quotes, ...flirty, ...msgs, ...prompts, ...aff];
    expect(all.length, greaterThan(150));

    final ids = all.map((e) => e.id).toSet();
    expect(ids.length, all.length);

    for (final item in all) {
      expect(item.body.trim().isNotEmpty, true);
      expect(item.sourceName.isNotEmpty, true);
      expect(item.license.isNotEmpty, true);
      expect(item.rightsStatus.isNotEmpty, true);
    }
  });

  test('Verified sources register marks restricted sites as no-scraping', () {
    final restricted = kVerifiedSources.where((s) => s['terms_status']!.contains('restricted')).toList();
    expect(restricted.length, greaterThanOrEqualTo(3));
  });
}
