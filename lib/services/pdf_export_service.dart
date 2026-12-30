import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../domain/models/content_models.dart';

class PdfExportService {
  PdfExportService._();

  static Future<File> exportLetter(LetterItem letter) async {
    final doc = pw.Document();
    final bgColor = switch (letter.paperStyle) {
      'rose' => PdfColor.fromHex('#FAF0F2'),
      'parchment' => PdfColor.fromHex('#F3E8D4'),
      'blush' => PdfColor.fromHex('#F4E4E6'),
      _ => PdfColor.fromHex('#FAF5EF'),
    };
    final burgundy = PdfColor.fromHex('#722C42');
    final ink = PdfColor.fromHex('#292329');
    final muted = PdfColor.fromHex('#766A6D');

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Container(
          color: bgColor,
          padding: const pw.EdgeInsets.all(56),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                letter.letterType.toUpperCase(),
                style: pw.TextStyle(color: burgundy, fontSize: 10, letterSpacing: 2),
              ),
              pw.SizedBox(height: 12),
              pw.Text(
                letter.title,
                style: pw.TextStyle(
                  color: ink,
                  fontSize: 26,
                  font: pw.Font.timesBold(),
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Divider(color: PdfColor.fromHex('#E4D6D2')),
              pw.SizedBox(height: 22),
              if (letter.recipient.isNotEmpty) ...[
                pw.Text(
                  'Dear ${letter.recipient},',
                  style: pw.TextStyle(
                    color: burgundy,
                    fontSize: 16,
                    font: pw.Font.timesItalic(),
                  ),
                ),
                pw.SizedBox(height: 16),
              ],
              pw.Expanded(
                child: pw.Text(
                  letter.body,
                  style: pw.TextStyle(
                    color: ink,
                    fontSize: 13.5,
                    lineSpacing: 6,
                    font: pw.Font.times(),
                  ),
                ),
              ),
              if (letter.signature.isNotEmpty) ...[
                pw.SizedBox(height: 24),
                pw.Text(
                  'With warmth,',
                  style: pw.TextStyle(color: muted, fontSize: 12, font: pw.Font.timesItalic()),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  letter.signature,
                  style: pw.TextStyle(color: burgundy, fontSize: 18, font: pw.Font.timesBoldItalic()),
                ),
              ],
              pw.SizedBox(height: 18),
              pw.Text(
                'Created privately with Flirtly',
                style: pw.TextStyle(color: muted, fontSize: 9),
              ),
            ],
          ),
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final safeName = letter.title.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_').toLowerCase();
    final file = File('${dir.path}/flirtly_letter_${safeName}_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  static Future<File> exportDigitalBook({
    required String bookTitle,
    required String authorName,
    required List<WritingDocument> chapters,
  }) async {
    final doc = pw.Document();
    final cream = PdfColor.fromHex('#FAF5EF');
    final burgundy = PdfColor.fromHex('#722C42');
    final deep = PdfColor.fromHex('#512335');
    final ink = PdfColor.fromHex('#292329');

    // Cover Page
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Container(
          color: deep,
          padding: const pw.EdgeInsets.all(48),
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'FLIRTLY ANTHOLOGY',
                style: pw.TextStyle(color: PdfColor.fromHex('#E8C7CC'), fontSize: 9, letterSpacing: 2.5),
              ),
              pw.SizedBox(height: 28),
              pw.Text(
                bookTitle,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(color: cream, fontSize: 30, font: pw.Font.timesBold()),
              ),
              pw.SizedBox(height: 16),
              pw.Container(width: 48, height: 1, color: PdfColor.fromHex('#E8C7CC')),
              pw.SizedBox(height: 16),
              pw.Text(
                authorName.isEmpty ? 'Personal Collection' : authorName,
                style: pw.TextStyle(color: PdfColor.fromHex('#E8C7CC'), fontSize: 14, font: pw.Font.timesItalic()),
              ),
            ],
          ),
        ),
      ),
    );

    // Chapter Pages
    for (var i = 0; i < chapters.length; i++) {
      final ch = chapters[i];
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a5,
          margin: const pw.EdgeInsets.all(36),
          build: (context) => [
            pw.Text(
              'CHAPTER ${i + 1} · ${ch.docType.toUpperCase()}',
              style: pw.TextStyle(color: burgundy, fontSize: 8.5, letterSpacing: 1.8),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              ch.title,
              style: pw.TextStyle(color: ink, fontSize: 20, font: pw.Font.timesBold()),
            ),
            pw.SizedBox(height: 10),
            pw.Divider(color: PdfColor.fromHex('#E4D6D2')),
            pw.SizedBox(height: 12),
            pw.Paragraph(
              text: ch.body,
              style: pw.TextStyle(
                color: ink,
                fontSize: 11.5,
                lineSpacing: 4.5,
                font: pw.Font.times(),
              ),
            ),
          ],
        ),
      );
    }

    final dir = await getTemporaryDirectory();
    final safeName = bookTitle.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_').toLowerCase();
    final file = File('${dir.path}/flirtly_book_${safeName}_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await doc.save());
    return file;
  }
}
