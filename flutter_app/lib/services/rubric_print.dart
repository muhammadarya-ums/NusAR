import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/catalog.dart';

/// Membuat & mencetak Lembar Observasi (pengganti `window.print()` versi web).
class RubricPrinter {
  RubricPrinter._();

  static const _navy = PdfColor.fromInt(0xFF123D75);
  static const _head = PdfColor.fromInt(0xFF2C3E50);

  /// PDF A4 berisi rangkuman & tabel rubrik kosong untuk diisi guru.
  static Future<Uint8List> buildPdf() async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Baloo2-600.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Baloo2-800.ttf'));
    final doc = pw.Document(
      title: 'Lembar Observasi NusAR',
      author: 'NusAR',
      theme: pw.ThemeData.withFont(base: regular, bold: bold, italic: regular, boldItalic: bold),
    );
    final body = pw.TextStyle(fontSize: 11, lineSpacing: 3);
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(56),
        build: (context) => [
          pw.Text('E-Modul NusAR', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
          pw.SizedBox(height: 4),
          pw.Text('I. Rangkuman', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _navy)),
          pw.SizedBox(height: 8),
          pw.Paragraph(
            style: body,
            textAlign: pw.TextAlign.justify,
            text:
                'E-Modul NusAR menghadirkan tiga unit pembelajaran dalam satu aplikasi berbasis AR. Unit 1 (Numerasi Dasar) dan Unit 2 (Ruang & Waktu) mengajak siswa menjelajahi konsep matematika dasar melalui konteks budaya Surabaya seperti Kampung Nelayan Kenjeran, Batik Semanggi, Kampung Peneleh, dan Tugu Pahlawan. Unit 3 (Mitigasi Bencana) mengajak siswa memahami langkah evakuasi, identifikasi jalur aman, dan tindakan preventif terhadap potensi bencana nyata di kawasan pesisir Kenjeran (gempa bumi, tsunami, banjir rob, dan kebakaran).',
          ),
          pw.Paragraph(
            style: body,
            textAlign: pw.TextAlign.justify,
            text:
                'Ketiga unit dirancang dengan metode yang sama: pembelajaran bertahap (deep learning) dalam 3 level berjenjang, visualisasi konkret dan multisensori (AR), serta adaptasi penuh terhadap karakteristik belajar siswa tunagrahita — instruksi sederhana, pengulangan tanpa batas, dan umpan balik yang selalu membesarkan hati.',
          ),
          pw.SizedBox(height: 12),
          pw.Text('J. Lembar Observasi / Rubrik Pendampingan', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _navy)),
          pw.SizedBox(height: 8),
          pw.Text(
            '(Digunakan oleh guru/pendamping untuk mencatat perkembangan siswa di setiap level — menggantikan Lembar Kerja Siswa konvensional, karena siswa tunagrahita dinilai melalui observasi performa, bukan soal tertulis)',
            style: body.copyWith(fontSize: 10),
          ),
          pw.SizedBox(height: 10),
          pw.Text('Nama siswa: ______________________________     Tanggal: ________________', style: body),
          pw.SizedBox(height: 10),
          pw.Text('Skala Penilaian:  0 = Belum bisa   1 = Bantuan penuh   2 = Bantuan sebagian   3 = Mandiri', style: body.copyWith(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: const ['Unit', 'Level', 'Indikator yang Diamati', 'Skor (0-3)', 'Catatan'],
            data: [
              for (final level in levels)
                for (final indicator in level.rubric) ['${level.unit}', '${level.number}', indicator, '', ''],
            ],
            headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10),
            headerDecoration: const pw.BoxDecoration(color: _head),
            cellStyle: const pw.TextStyle(fontSize: 10),
            cellHeight: 30,
            columnWidths: const {
              0: pw.FixedColumnWidth(34),
              1: pw.FixedColumnWidth(36),
              2: pw.FlexColumnWidth(),
              3: pw.FixedColumnWidth(58),
              4: pw.FixedColumnWidth(110),
            },
            cellAlignments: const {0: pw.Alignment.center, 1: pw.Alignment.center, 2: pw.Alignment.centerLeft, 3: pw.Alignment.center},
            border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.6),
          ),
        ],
      ),
    );
    return doc.save();
  }

  /// Buka dialog cetak sistem (Android, iPhone/iPad, Mac); bila tak
  /// tersedia, bagikan PDF-nya.
  /// Mengembalikan false bila keduanya tidak didukung perangkat.
  static Future<bool> printRubric() async {
    try {
      final bytes = await buildPdf();
      final info = await Printing.info();
      if (info.canPrint) {
        await Printing.layoutPdf(name: 'Lembar Observasi NusAR', onLayout: (_) async => bytes);
        return true;
      }
      if (info.canShare) {
        return await Printing.sharePdf(bytes: bytes, filename: 'lembar-observasi-nusar.pdf');
      }
      return false;
    } catch (e, s) {
      debugPrint('Gagal mencetak rubrik: $e\n$s');
      return false;
    }
  }
}
