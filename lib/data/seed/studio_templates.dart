import 'package:flutter/material.dart';

class StudioTemplate {
  final String id;
  final String name;
  final String theme; // Editorial, Soft Rose, Classic, Minimal, Bold, Poetry, Nocturne, Botanical, Warm Cream, Vintage
  final Color bgColor;
  final Color? gradientEnd;
  final Color textColor;
  final Color accentColor;
  final String fontFamily;
  final double fontSize;
  final TextAlign textAlign;
  final bool italic;
  final bool hasBorder;
  final bool hasQuoteMarks;
  final double letterSpacing;
  final double lineHeight;
  final double padding;

  const StudioTemplate({
    required this.id,
    required this.name,
    required this.theme,
    required this.bgColor,
    this.gradientEnd,
    required this.textColor,
    required this.accentColor,
    this.fontFamily = 'serif',
    this.fontSize = 24,
    this.textAlign = TextAlign.center,
    this.italic = false,
    this.hasBorder = false,
    this.hasQuoteMarks = true,
    this.letterSpacing = 0.2,
    this.lineHeight = 1.48,
    this.padding = 34,
  });
}

/// Generates 105 visually distinct, legally usable Flirtly Quote Studio templates
/// across 10 curated literary themes.
final List<StudioTemplate> kStudioTemplates = _buildTemplates();

List<StudioTemplate> _buildTemplates() {
  const palettes = <(String, Color, Color?, Color, Color)>[
    // Editorial (12)
    ('Editorial Cream', Color(0xFFFAF5EF), null, Color(0xFF292329), Color(0xFF722C42)),
    ('Editorial Ivory', Color(0xFFF6F0E4), null, Color(0xFF31242B), Color(0xFF512335)),
    ('Editorial Burgundy', Color(0xFF722C42), null, Color(0xFFFAF5EF), Color(0xFFE8C7CC)),
    ('Editorial Wine', Color(0xFF512335), null, Color(0xFFFAF5EF), Color(0xFFD99AA8)),
    ('Editorial Blush', Color(0xFFF4E4E6), null, Color(0xFF3B1E2A), Color(0xFF722C42)),
    ('Editorial Linen', Color(0xFFEFE8DC), null, Color(0xFF2B2428), Color(0xFF8C4A5E)),
    ('Editorial Ink', Color(0xFF241D21), null, Color(0xFFF7F1E8), Color(0xFFE8C7CC)),
    ('Editorial Sand', Color(0xFFE9DFD1), null, Color(0xFF292329), Color(0xFF512335)),
    ('Editorial Stone', Color(0xFFE6E1DC), null, Color(0xFF292329), Color(0xFF722C42)),
    ('Editorial Dusk', Color(0xFF3A242E), null, Color(0xFFFAF5EF), Color(0xFFE8C7CC)),
    ('Editorial Pearl', Color(0xFFFFFFFF), null, Color(0xFF292329), Color(0xFF722C42)),
    ('Editorial Velvet', Color(0xFF632639), Color(0xFF3D1724), Color(0xFFFAF5EF), Color(0xFFE8C7CC)),
  ];

  const themeGroups = <(String, List<(String, Color, Color?, Color, Color)>, String, bool, bool)>[
    ('Editorial', palettes, 'serif', false, true),
    (
      'Soft Rose',
      [
        ('Rose Mist', Color(0xFFF8EBEF), null, Color(0xFF4A2130), Color(0xFF8E475D)),
        ('Petal Blush', Color(0xFFF2DDE2), null, Color(0xFF3E1C28), Color(0xFF722C42)),
        ('Dusty Rose', Color(0xFFE8C7CC), null, Color(0xFF3A1B26), Color(0xFF512335)),
        ('Peony Silk', Color(0xFFFAF0F2), Color(0xFFEDD6DC), Color(0xFF421F2D), Color(0xFF722C42)),
        ('Mauve Whisper', Color(0xFFE5D2D8), null, Color(0xFF311F26), Color(0xFF6E3548)),
        ('Rosewood', Color(0xFF8A4B5C), null, Color(0xFFFAF5EF), Color(0xFFF2DDE2)),
        ('Ballet Paper', Color(0xFFFBF4F5), null, Color(0xFF512335), Color(0xFFC48B9B)),
        ('Berry Blush', Color(0xFF7E3A4E), Color(0xFF512335), Color(0xFFFAF5EF), Color(0xFFE8C7CC)),
        ('Antique Rose', Color(0xFFDAB7BF), null, Color(0xFF2D1921), Color(0xFF512335)),
        ('Soft Camellia', Color(0xFFF5E6E8), null, Color(0xFF2E2226), Color(0xFF7A384C)),
        ('Rose Cloud', Color(0xFFFCF7F8), null, Color(0xFF3B1E2A), Color(0xFFB57A89)),
      ],
      'serif',
      true,
      true,
    ),
    (
      'Classic',
      [
        ('Folio Cream', Color(0xFFF7F2E9), null, Color(0xFF221D1A), Color(0xFF722C42)),
        ('Oxford Paper', Color(0xFFFAF8F4), null, Color(0xFF1F1C1E), Color(0xFF5A1832)),
        ('Parchment', Color(0xFFEEE3CF), null, Color(0xFF2E241C), Color(0xFF6D2E3F)),
        ('Library Green', Color(0xFF21342C), null, Color(0xFFF4EFE4), Color(0xFFCBB68E)),
        ('Midnight Study', Color(0xFF1B2432), null, Color(0xFFF5F1E9), Color(0xFFD4B59E)),
        ('Plum Folio', Color(0xFF361E2B), null, Color(0xFFF6EFE8), Color(0xFFD99AA8)),
        ('Warm Sepia', Color(0xFFE8DAC6), null, Color(0xFF33271D), Color(0xFF6E3548)),
        ('Ivory Letter', Color(0xFFFCF9F2), null, Color(0xFF2A2226), Color(0xFF722C42)),
        ('Espresso Ink', Color(0xFF2B211E), null, Color(0xFFF7F1E8), Color(0xFFD8B7A6)),
        ('Slate Classic', Color(0xFF32363C), null, Color(0xFFF7F3EE), Color(0xFFE0C3C8)),
        ('Claret Book', Color(0xFF5A1832), null, Color(0xFFFAF5EF), Color(0xFFE6C9CE)),
      ],
      'serif',
      false,
      true,
    ),
    (
      'Minimal',
      [
        ('Pure White', Color(0xFFFFFFFF), null, Color(0xFF292329), Color(0xFF722C42)),
        ('Warm Alabaster', Color(0xFFFAF5EF), null, Color(0xFF292329), Color(0xFF766A6D)),
        ('Soft Fog', Color(0xFFF2F0EE), null, Color(0xFF232023), Color(0xFF722C42)),
        ('Chalk Rose', Color(0xFFF6EFEF), null, Color(0xFF31282B), Color(0xFF8C5363)),
        ('Porcelain', Color(0xFFF8F6F2), null, Color(0xFF292329), Color(0xFF512335)),
        ('Charcoal Mono', Color(0xFF1E1C1E), null, Color(0xFFF7F4F0), Color(0xFFB5A4AA)),
        ('Ink & Paper', Color(0xFFFCFBF9), null, Color(0xFF1C181A), Color(0xFF722C42)),
        ('Quiet Grey', Color(0xFFEBE8E6), null, Color(0xFF2A2628), Color(0xFF5A1832)),
        ('Muted Sand', Color(0xFFF0E8DE), null, Color(0xFF2D2522), Color(0xFF766A6D)),
        ('Whisper Cream', Color(0xFFFDFBF7), null, Color(0xFF322A2E), Color(0xFF9C6676)),
      ],
      'sans-serif',
      false,
      false,
    ),
    (
      'Bold',
      [
        ('Burgundy Poster', Color(0xFF722C42), null, Color(0xFFFFFFFF), Color(0xFFE8C7CC)),
        ('Deep Wine', Color(0xFF421527), null, Color(0xFFFAF5EF), Color(0xFFD99AA8)),
        ('Obsidian', Color(0xFF141114), null, Color(0xFFFFFFFF), Color(0xFFE8C7CC)),
        ('Crimson Note', Color(0xFF6B1E2E), null, Color(0xFFFAF5EF), Color(0xFFF0CCD2)),
        ('Aubergine', Color(0xFF3B2138), null, Color(0xFFF7F1E8), Color(0xFFE6BFD0)),
        ('Cocoa Bold', Color(0xFF3B2822), null, Color(0xFFFAF5EF), Color(0xFFE0BFA8)),
        ('Forest Bold', Color(0xFF1E352B), null, Color(0xFFFAF5EF), Color(0xFFD4C19C)),
        ('Navy Print', Color(0xFF182438), null, Color(0xFFFAF5EF), Color(0xFFE8C7CC)),
        ('Plum Velvet', Color(0xFF512335), Color(0xFF29111B), Color(0xFFFFFFFF), Color(0xFFE8C7CC)),
        ('Noir Rose', Color(0xFF1D1519), Color(0xFF472030), Color(0xFFFAF5EF), Color(0xFFE8C7CC)),
      ],
      'sans-serif',
      false,
      false,
    ),
    (
      'Poetry',
      [
        ('Verse Cream', Color(0xFFFAF4EB), null, Color(0xFF2D2228), Color(0xFF722C42)),
        ('Sonnet Rose', Color(0xFFF6E7EA), null, Color(0xFF3A1D28), Color(0xFF8C465C)),
        ('Stanza Linen', Color(0xFFF3ECE0), null, Color(0xFF2B2420), Color(0xFF6A2E41)),
        ('Elegy Slate', Color(0xFF262329), null, Color(0xFFF4ECEE), Color(0xFFD99AA8)),
        ('Lyric Ivory', Color(0xFFFCF8F2), null, Color(0xFF312529), Color(0xFF512335)),
        ('Ballad Dusk', Color(0xFF462734), Color(0xFF2B1821), Color(0xFFFAF5EF), Color(0xFFE8C7CC)),
        ('Ode Parchment', Color(0xFFEFE4D4), null, Color(0xFF2E221D), Color(0xFF722C42)),
        ('Haiku White', Color(0xFFFFFFFF), null, Color(0xFF292329), Color(0xFF766A6D)),
        ('Nocturne Verse', Color(0xFF1D1722), null, Color(0xFFF4EEF4), Color(0xFFD7A8B6)),
        ('Romantic Mist', Color(0xFFF1E3E4), Color(0xFFFAF5EF), Color(0xFF381E28), Color(0xFF722C42)),
      ],
      'serif',
      true,
      true,
    ),
    (
      'Nocturne',
      [
        ('Starlight Wine', Color(0xFF24131B), Color(0xFF472031), Color(0xFFF7F1E8), Color(0xFFE8C7CC)),
        ('Evening Velvet', Color(0xFF1A1417), null, Color(0xFFF4ECEE), Color(0xFFD9A3AE)),
        ('Candlelight', Color(0xFF2D1E19), Color(0xFF1A110E), Color(0xFFF7EFE6), Color(0xFFD8B093)),
        ('Midnight Fig', Color(0xFF291727), null, Color(0xFFF5EEF4), Color(0xFFE0B4C3)),
        ('Shadow Pine', Color(0xFF14211D), null, Color(0xFFF2F0E9), Color(0xFFCBBBA0)),
        ('Moonlit Ink', Color(0xFF171B26), null, Color(0xFFF3F1F0), Color(0xFFD9C0C6)),
        ('Deep Garnet', Color(0xFF3B1420), null, Color(0xFFFAF2F3), Color(0xFFE8C7CC)),
        ('Dusk Heather', Color(0xFF332630), null, Color(0xFFF7F1F3), Color(0xFFE1BCC8)),
        ('Black Tea', Color(0xFF261E1B), null, Color(0xFFF5EFE6), Color(0xFFD4B59E)),
        ('Velvet Plum', Color(0xFF311624), Color(0xFF190C13), Color(0xFFFAF5EF), Color(0xFFE8C7CC)),
      ],
      'serif',
      true,
      true,
    ),
    (
      'Botanical',
      [
        ('Sage Paper', Color(0xFFEAF0E8), null, Color(0xFF263128), Color(0xFF566E58)),
        ('Eucalyptus', Color(0xFFDFE8E2), null, Color(0xFF23302A), Color(0xFF4A695B)),
        ('Olive Cream', Color(0xFFF0EEE2), null, Color(0xFF2C2B20), Color(0xFF6B6A44)),
        ('Dried Rose', Color(0xFFEEDFD9), null, Color(0xFF3A2422), Color(0xFF7D454B)),
        ('Meadow Mist', Color(0xFFF2F4EC), null, Color(0xFF283024), Color(0xFF657859)),
        ('Moss Library', Color(0xFF2D3A30), null, Color(0xFFF4F1E8), Color(0xFFC5C9B2)),
        ('Fern Ivory', Color(0xFFF8F6EE), null, Color(0xFF253027), Color(0xFF4C6B53)),
        ('Clay & Leaf', Color(0xFFEAE0D6), null, Color(0xFF332620), Color(0xFF7A5144)),
        ('Petal Sage', Color(0xFFE8ECE6), Color(0xFFF4E4E6), Color(0xFF2C282B), Color(0xFF722C42)),
        ('Willow Linen', Color(0xFFE9E7DD), null, Color(0xFF2B2C24), Color(0xFF5B634E)),
      ],
      'serif',
      false,
      false,
    ),
    (
      'Warm Cream',
      [
        ('Honey Cream', Color(0xFFFAF2E3), null, Color(0xFF33261C), Color(0xFF7A4E32)),
        ('Oat Milk', Color(0xFFF5EFE6), null, Color(0xFF292329), Color(0xFF722C42)),
        ('Vanilla Folio', Color(0xFFFCF7EE), null, Color(0xFF312722), Color(0xFF6E3548)),
        ('Almond Paper', Color(0xFFEFE4D6), null, Color(0xFF2E241E), Color(0xFF722C42)),
        ('Latte Foam', Color(0xFFEAE0D3), null, Color(0xFF2B211C), Color(0xFF6B3E44)),
        ('Apricot Soft', Color(0xFFF9EAE0), null, Color(0xFF3A2420), Color(0xFF8C4A4B)),
        ('Biscuit', Color(0xFFEADBC8), null, Color(0xFF32251C), Color(0xFF5E2F3B)),
        ('Buttercream', Color(0xFFFAF6EB), null, Color(0xFF2D2520), Color(0xFF722C42)),
        ('Peach Linen', Color(0xFFF6E7DF), null, Color(0xFF382422), Color(0xFF7A3B48)),
        ('Warm Silk', Color(0xFFF7F0E8), Color(0xFFEFE2D5), Color(0xFF2B2226), Color(0xFF722C42)),
      ],
      'serif',
      false,
      true,
    ),
    (
      'Vintage',
      [
        ('Antique Letter', Color(0xFFEADEC9), null, Color(0xFF2E2219), Color(0xFF6B2D39)),
        ('Wax Seal', Color(0xFFF3E9DA), null, Color(0xFF332024), Color(0xFF722C42)),
        ('Pressed Flower', Color(0xFFECE2DA), null, Color(0xFF312426), Color(0xFF7E4352)),
        ('Old Postcard', Color(0xFFE7DAC5), null, Color(0xFF2C231D), Color(0xFF5C3A2E)),
        ('Tea Stain', Color(0xFFE2D3BD), null, Color(0xFF2D2218), Color(0xFF63293A)),
        ('Sepia Rose', Color(0xFFE7D6D4), null, Color(0xFF352126), Color(0xFF722C42)),
        ('Heirloom', Color(0xFFF1E7D8), null, Color(0xFF2B2120), Color(0xFF512335)),
        ('Faded Ink', Color(0xFFE8E2D8), null, Color(0xFF3B3538), Color(0xFF766A6D)),
        ('Typewriter', Color(0xFFF4EFE4), null, Color(0xFF221E1B), Color(0xFF5A1832)),
        ('Archive Cream', Color(0xFFEEE6D8), null, Color(0xFF2E2622), Color(0xFF722C42)),
        ('Crimson Seal', Color(0xFF4E1D2B), null, Color(0xFFF2E6D6), Color(0xFFD9A3AE)),
      ],
      'serif',
      false,
      true,
    ),
  ];

  final result = <StudioTemplate>[];
  var index = 1;
  for (final group in themeGroups) {
    final theme = group.$1;
    final items = group.$2;
    final font = group.$3;
    final italic = group.$4;
    final quotes = group.$5;
    for (var i = 0; i < items.length; i++) {
      final p = items[i];
      result.add(StudioTemplate(
        id: 'tpl-${index.toString().padLeft(3, '0')}',
        name: p.$1,
        theme: theme,
        bgColor: p.$2,
        gradientEnd: p.$3,
        textColor: p.$4,
        accentColor: p.$5,
        fontFamily: i % 5 == 4 ? 'monospace' : font,
        fontSize: i % 3 == 0 ? 24 : (i % 3 == 1 ? 22 : 26),
        textAlign: i % 4 == 2 ? TextAlign.left : TextAlign.center,
        italic: italic || i % 3 == 1,
        hasBorder: i % 2 == 0,
        hasQuoteMarks: quotes && i % 3 != 2,
        letterSpacing: font == 'sans-serif' ? 0.3 : 0.15,
        lineHeight: 1.48,
        padding: i % 2 == 0 ? 36 : 30,
      ));
      index++;
    }
  }
  return result;
}
