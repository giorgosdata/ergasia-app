import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class CvPdfService {
  static Future<void> exportAndShare(Map<String, dynamic> userData) async {
    final pdf = pw.Document();

    String s(dynamic v) => (v ?? '').toString().trim();

    final nickname = s(userData['nickname']);
    final job = s(userData['job']);
    final bio = s(userData['bio'] ?? userData['about'] ?? userData['description'] ?? '');
    final city = s(userData['city']);
    final email = s(userData['email']);
    final cv = (userData['cv'] as Map<String, dynamic>?) ?? {};
    final phone = s(cv['phone']);
    final linkedin = s(cv['linkedin']);
    final skills = userData['skills'] is List
        ? List<String>.from((userData['skills'] as List).cast<String>())
        : (cv['skills'] is List
            ? List<String>.from((cv['skills'] as List).cast<String>())
            : <String>[]);
    final experience = userData['experience'] is List
        ? List<Map<String, dynamic>>.from(
            ((userData['experience']) as List)
                .whereType<Map>()
                .map((m) => Map<String, dynamic>.from(m))
                .toList())
        : (cv['experience'] is List
            ? List<Map<String, dynamic>>.from(
                ((cv['experience']) as List)
                    .whereType<Map>()
                    .map((m) => Map<String, dynamic>.from(m))
                    .toList())
            : <Map<String, dynamic>>[]);

    const orange = PdfColor.fromInt(0xFFC8524A);
    const darkText = PdfColor.fromInt(0xFF1C1917);
    const subText = PdfColor.fromInt(0xFF78716C);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: orange,
                  borderRadius: pw.BorderRadius.circular(12),
                ),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            nickname.isNotEmpty ? nickname : 'ergasia.gr User',
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontSize: 24,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          if (job.isNotEmpty)
                            pw.Text(
                              job,
                              style: const pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Contact info
              if (email.isNotEmpty ||
                  city.isNotEmpty ||
                  phone.isNotEmpty ||
                  linkedin.isNotEmpty)
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'ΕΠΙΚΟΙΝΩΝΙΑ',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: subText,
                        letterSpacing: 1.5,
                      ),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Container(height: 2, color: orange),
                    pw.SizedBox(height: 8),
                    pw.Wrap(
                      spacing: 20,
                      runSpacing: 4,
                      children: [
                        if (email.isNotEmpty)
                          pw.Text('E: $email',
                              style: const pw.TextStyle(fontSize: 11)),
                        if (city.isNotEmpty)
                          pw.Text('Πολη: $city',
                              style: const pw.TextStyle(fontSize: 11)),
                        if (phone.isNotEmpty)
                          pw.Text('Τηλ: $phone',
                              style: const pw.TextStyle(fontSize: 11)),
                        if (linkedin.isNotEmpty)
                          pw.Text('LinkedIn: $linkedin',
                              style: const pw.TextStyle(fontSize: 11)),
                      ],
                    ),
                    pw.SizedBox(height: 16),
                  ],
                ),

              // Bio
              if (bio.isNotEmpty) ...[
                pw.Text(
                  'ΠΕΡΙ ΕΜΟΥ',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: subText,
                    letterSpacing: 1.5,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Container(height: 2, color: orange),
                pw.SizedBox(height: 8),
                pw.Text(bio,
                    style: const pw.TextStyle(fontSize: 12, color: darkText)),
                pw.SizedBox(height: 16),
              ],

              // Skills
              if (skills.isNotEmpty) ...[
                pw.Text(
                  'ΔΕΞΙΟΤΗΤΕΣ',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: subText,
                    letterSpacing: 1.5,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Container(height: 2, color: orange),
                pw.SizedBox(height: 8),
                pw.Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: skills
                      .map((skill) => pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: pw.BoxDecoration(
                              color: const PdfColor.fromInt(0xFFFDECEA),
                              borderRadius: pw.BorderRadius.circular(20),
                              border: pw.Border.all(color: orange, width: 1),
                            ),
                            child: pw.Text(skill,
                                style: const pw.TextStyle(
                                    fontSize: 11, color: darkText)),
                          ))
                      .toList(),
                ),
                pw.SizedBox(height: 16),
              ],

              // Experience
              if (experience.isNotEmpty) ...[
                pw.Text(
                  'ΕΜΠΕΙΡΙΑ',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: subText,
                    letterSpacing: 1.5,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Container(height: 2, color: orange),
                pw.SizedBox(height: 8),
                ...experience.map((exp) {
                  final title = s(exp['title']);
                  final company = s(exp['company']);
                  final from = s(exp['from']);
                  final to = s(exp['to']);
                  final isCurrent = exp['isCurrent'] == true;
                  final period = from.isNotEmpty
                      ? '$from – ${isCurrent ? 'Σήμερα' : (to.isNotEmpty ? to : '')}'
                      : s(exp['period'] ?? exp['duration'] ?? '');
                  final desc = s(exp['description'] ?? exp['desc'] ?? '');
                  return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            title,
                            style: pw.TextStyle(
                              fontSize: 13,
                              fontWeight: pw.FontWeight.bold,
                              color: darkText,
                            ),
                          ),
                          if (period.isNotEmpty)
                            pw.Text(period,
                                style: const pw.TextStyle(
                                    fontSize: 10, color: subText)),
                        ],
                      ),
                      if (company.isNotEmpty)
                        pw.Text(company,
                            style:
                                const pw.TextStyle(fontSize: 11, color: subText)),
                      if (desc.isNotEmpty) ...[
                        pw.SizedBox(height: 4),
                        pw.Text(desc,
                            style: const pw.TextStyle(
                                fontSize: 11, color: darkText)),
                      ],
                      pw.SizedBox(height: 10),
                    ],
                  );
                }),
              ],

              // Footer
              pw.Spacer(),
              pw.Center(
                child: pw.Text(
                  'Δημιουργήθηκε από το ergasia.gr',
                  style: const pw.TextStyle(fontSize: 9, color: subText),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename:
          '${nickname.isNotEmpty ? nickname.replaceAll(' ', '_') : 'CV'}_ergasia.gr.pdf',
    );
  }
}
