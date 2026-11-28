import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// A4 应急恢复卡。
///
/// 为了在无中文字体资源的情况下保持可打印性，卡片字段使用英文标签；
/// 主密码提示栏刻意留空，供用户手写（绝不把提示打印成明文）。
final class EmergencyCardPdf {
  const EmergencyCardPdf._();

  static Future<Uint8List> build({
    required String vaultLabel,
    required String createdAt,
    required String recoveryPayload,
    required int passportCount,
    required int accountCount,
  }) async {
    final pw.Document document = pw.Document();
    final pw.Barcode qr = pw.Barcode.qrCode();

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Container(
                padding: const pw.EdgeInsets.all(18),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFFF4F8FB),
                  borderRadius: pw.BorderRadius.circular(14),
                  border: pw.Border.all(
                    color: const PdfColor.fromInt(0xFFBAE6FD),
                    width: 0.8,
                  ),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: <pw.Widget>[
                          pw.Text(
                            'ATLAS RECOVERY CARD',
                            style: pw.TextStyle(
                              fontSize: 22,
                              fontWeight: pw.FontWeight.bold,
                              color: const PdfColor.fromInt(0xFF0F172A),
                            ),
                          ),
                          pw.SizedBox(height: 6),
                          pw.Text(
                            'Offline encrypted vault · Keep this sheet physically secured',
                            style: const pw.TextStyle(
                              fontSize: 10,
                              color: PdfColor.fromInt(0xFF475569),
                            ),
                          ),
                          pw.SizedBox(height: 16),
                          _row('Vault', vaultLabel),
                          _row('Created', createdAt),
                          _row('Passports', '$passportCount'),
                          _row('Accounts', '$accountCount'),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 18),
                    pw.Container(
                      width: 120,
                      height: 120,
                      padding: const pw.EdgeInsets.all(6),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(8),
                        border: pw.Border.all(
                          color: const PdfColor.fromInt(0xFFE2E8F0),
                        ),
                      ),
                      child: pw.BarcodeWidget(
                        barcode: qr,
                        data: recoveryPayload,
                        drawText: false,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 22),
              pw.Text(
                'MASTER PASSWORD HINT (WRITE BY HAND)',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: const PdfColor.fromInt(0xFF475569),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Container(height: 22, decoration: _line()),
              pw.SizedBox(height: 6),
              pw.Container(height: 22, decoration: _line()),
              pw.SizedBox(height: 22),
              pw.Text(
                'RECOVERY STEPS',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: const PdfColor.fromInt(0xFF475569),
                ),
              ),
              pw.SizedBox(height: 8),
              _step(
                '1',
                'Install Atlas on the new device and choose "Create vault".',
              ),
              _step(
                '2',
                'Import your .atlas backup file (Settings → Restore).',
              ),
              _step(
                '3',
                'Unlock with the master password; never share this sheet.',
              ),
              _step(
                '4',
                'If the device is lost, revoke accounts listed in the migration checklist.',
              ),
              pw.Spacer(),
              pw.Divider(
                color: const PdfColor.fromInt(0xFFE2E8F0),
                thickness: 0.6,
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'The QR code contains a recovery reference (salt + vault label), not your master key. '
                'Atlas never stores or prints your master password.',
                style: const pw.TextStyle(
                  fontSize: 8.5,
                  color: PdfColor.fromInt(0xFF64748B),
                ),
              ),
            ],
          );
        },
      ),
    );

    return document.save();
  }

  static pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: <pw.Widget>[
          pw.SizedBox(
            width: 70,
            child: pw.Text(
              label,
              style: const pw.TextStyle(
                fontSize: 10,
                color: PdfColor.fromInt(0xFF64748B),
              ),
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
              color: const PdfColor.fromInt(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _step(String index, String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: <pw.Widget>[
          pw.Container(
            width: 16,
            height: 16,
            alignment: pw.Alignment.center,
            decoration: pw.BoxDecoration(
              color: const PdfColor.fromInt(0xFF0EA5E9),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Text(
              index,
              style: pw.TextStyle(
                fontSize: 9,
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Text(
              text,
              style: const pw.TextStyle(
                fontSize: 9.5,
                color: PdfColor.fromInt(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.BoxDecoration _line() => const pw.BoxDecoration(
    border: pw.Border(
      bottom: pw.BorderSide(color: PdfColor.fromInt(0xFFCBD5E1), width: 0.7),
    ),
  );
}
