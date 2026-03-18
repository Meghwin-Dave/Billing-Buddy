import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/invoice_data.dart';
import '../models/settings.dart';
import 'currency_formatter.dart';

class PdfGenerator {
  static Future<Uint8List> generate(InvoiceData data, Settings settings, PdfPageFormat format) async {
    final doc = pw.Document();
    final robotoBold = await PdfGoogleFonts.robotoBold();
    final robotoRegular = await PdfGoogleFonts.robotoRegular();

    final accentColor = PdfColor.fromHex('#FF0000');
    final baseTextStyle = pw.TextStyle(font: robotoRegular, fontSize: 9, color: PdfColors.black);
    final boldStyle = pw.TextStyle(font: robotoBold, fontSize: 9, color: PdfColors.black);

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: format,
          margin: const pw.EdgeInsets.all(24),
        ),
        build: (context) => [
          _buildHeader(data, settings, baseTextStyle, boldStyle, accentColor),
          pw.SizedBox(height: 12),
          _buildPartyAndInvoiceRow(data, settings, baseTextStyle, boldStyle, accentColor),
          pw.SizedBox(height: 16),
          _buildItemsTable(data, settings, baseTextStyle, boldStyle, accentColor, robotoBold),
          pw.SizedBox(height: 8),
          _buildTotalsAndFooter(data, settings, baseTextStyle, boldStyle, accentColor, robotoBold),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildHeader(InvoiceData data, Settings settings, pw.TextStyle baseStyle, pw.TextStyle boldStyle, PdfColor accentColor) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text("Company's GSTIN:- ${settings.companyGstin}", style: boldStyle.copyWith(color: accentColor)),
            if (settings.companyContact.isNotEmpty)
              pw.Text('MO:${settings.companyContact}', style: boldStyle.copyWith(color: accentColor)),
          ],
        ),
        pw.SizedBox(height: 16),
        pw.Center(
          child: pw.Text(
            settings.companyName.toUpperCase(),
            style: boldStyle.copyWith(fontSize: 24, color: accentColor),
            textAlign: pw.TextAlign.center,
          ),
        ),
        if (settings.companyTagline.isNotEmpty)
          pw.Center(
            child: pw.Text(
              settings.companyTagline,
              style: boldStyle.copyWith(fontSize: 12, color: accentColor),
              textAlign: pw.TextAlign.center,
            ),
          ),
        pw.SizedBox(height: 4),
        pw.Center(
          child: pw.Text(
            '${settings.addressLine1}, ${settings.addressLine2}, ${settings.cityPin}',
            style: baseStyle.copyWith(fontSize: 11, color: accentColor),
            textAlign: pw.TextAlign.center,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildPartyAndInvoiceRow(InvoiceData data, Settings settings, pw.TextStyle baseStyle, pw.TextStyle boldStyle, PdfColor accentColor) {
    return pw.Row(
      crossAxisAlignment: pw.Header.builder != null ? pw.CrossAxisAlignment.stretch : pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 3,
          child: pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: accentColor),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.RichText(
                  text: pw.TextSpan(
                    children: [
                      pw.TextSpan(text: 'M/S : ', style: boldStyle.copyWith(color: accentColor, fontSize: 11)),
                      pw.TextSpan(text: data.partyName.toUpperCase(), style: boldStyle.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                pw.Container(height: 1, color: accentColor, margin: const pw.EdgeInsets.symmetric(vertical: 2)),
                pw.Text(data.partyAddressLine1, style: baseStyle.copyWith(fontSize: 10)),
                pw.Container(height: 1, color: accentColor, margin: const pw.EdgeInsets.symmetric(vertical: 2)),
                pw.Text(data.partyAddressLine2, style: baseStyle.copyWith(fontSize: 10)),
                pw.Container(height: 1, color: accentColor, margin: const pw.EdgeInsets.symmetric(vertical: 2)),
                pw.RichText(
                  text: pw.TextSpan(
                    children: [
                      pw.TextSpan(text: "Party's GSTIN : ", style: baseStyle.copyWith(color: accentColor, fontSize: 10)),
                      pw.TextSpan(text: data.partyGstin, style: baseStyle.copyWith(fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          flex: 2,
          child: pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: accentColor),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Column(
              children: [
                _buildDetailsRow('Invoice No', data.invoiceNo, boldStyle, baseStyle, accentColor),
                _buildDetailsRow('Date', data.invoiceDate, boldStyle, baseStyle, accentColor),
                _buildDetailsRow('Challan No', data.challanNo.isEmpty ? '-' : data.challanNo, boldStyle, baseStyle, accentColor),
                _buildDetailsRow('Challan Date', data.challanDate.isEmpty ? '-' : data.challanDate, boldStyle, baseStyle, accentColor),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildDetailsRow(String label, String value, pw.TextStyle boldStyle, pw.TextStyle baseStyle, PdfColor accentColor) {
    return pw.Column(
      children: [
        pw.Row(
          children: [
            pw.Text('$label : ', style: boldStyle.copyWith(color: accentColor, fontSize: 10)),
            pw.Text(value, style: baseStyle.copyWith(fontSize: 10)),
          ],
        ),
        pw.Container(height: 1, color: accentColor, margin: const pw.EdgeInsets.only(top: 2, bottom: 4)),
      ],
    );
  }

  static pw.Widget _buildItemsTable(InvoiceData data, Settings settings, pw.TextStyle baseStyle, pw.TextStyle boldStyle, PdfColor accentColor, pw.Font boldFont) {
    final headers = settings.enabledColumns;
    final Map<int, pw.TableColumnWidth> columnWidths = {};
    for (int i = 0; i < headers.length; i++) {
      columnWidths[i] = pw.FlexColumnWidth(settings.columnWidths[headers[i]] ?? 1.0);
    }

    final rows = <pw.TableRow>[];
    final borderSide = pw.BorderSide(color: accentColor, width: 1);

    // Header Row
    rows.add(
      pw.TableRow(
        decoration: pw.BoxDecoration(border: pw.Border(bottom: borderSide)),
        children: headers.map((h) => pw.Container(
          height: 30,
          padding: const pw.EdgeInsets.all(4),
          alignment: pw.Alignment.center,
          child: pw.Text(h, style: boldStyle.copyWith(color: accentColor, fontSize: 10), textAlign: pw.TextAlign.center),
        )).toList(),
      ),
    );

    // Data Rows
    for (int i = 0; i < data.items.length; i++) {
      final item = data.items[i];
      rows.add(
        pw.TableRow(
          children: headers.map((h) {
            String text = '';
            pw.Alignment alignment = pw.Alignment.centerLeft;
            
            switch (h) {
              case 'No': text = '${i + 1}'; alignment = pw.Alignment.center; break;
              case 'Description of Goods': text = item.description; break;
              case 'HSN Code': text = item.hsn; alignment = pw.Alignment.center; break;
              case 'QTY.': text = item.quantity; alignment = pw.Alignment.center; break;
              case 'Rate': text = CurrencyFormatter.format(item.rate); alignment = pw.Alignment.centerRight; break;
              case 'Taxable Value': text = CurrencyFormatter.format(item.taxableValue); alignment = pw.Alignment.centerRight; break;
              case 'C.GST Amount': text = CurrencyFormatter.format(item.cgstAmount); alignment = pw.Alignment.centerRight; break;
              case 'S.GST Amount': text = CurrencyFormatter.format(item.sgstAmount); alignment = pw.Alignment.centerRight; break;
            }

            return pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              alignment: alignment,
              child: pw.Text(text, style: baseStyle.copyWith(fontSize: 10)),
            );
          }).toList(),
        ),
      );
    }

    // Empty space to fill the table (total 10 rows or min height)
    final minDataRows = 10;
    if (data.items.length < minDataRows) {
       for (int i = 0; i < minDataRows - data.items.length; i++) {
         rows.add(pw.TableRow(children: headers.map((e) => pw.SizedBox(height: 20)).toList()));
       }
    }

    // Total Row
    rows.add(
      pw.TableRow(
        decoration: pw.BoxDecoration(border: pw.Border(top: borderSide)),
        children: headers.map((h) {
          String text = '';
          pw.Alignment alignment = pw.Alignment.centerRight;
          pw.TextStyle style = boldStyle.copyWith(fontSize: 10);

          if (h == 'Description of Goods') {
            text = 'TOTAL';
            alignment = pw.Alignment.centerLeft;
            style = boldStyle.copyWith(color: accentColor, fontSize: 10);
          } else if (h == 'Taxable Value') {
            text = CurrencyFormatter.format(data.totalTaxableValue);
          } else if (h == 'C.GST Amount') {
            return pw.Container(
              padding: const pw.EdgeInsets.all(4),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('(9%)', style: boldStyle.copyWith(color: accentColor, fontSize: 8)),
                  pw.Text(CurrencyFormatter.format(data.totalCgstAmount), style: boldStyle),
                ],
              ),
            );
          } else if (h == 'S.GST Amount') {
            return pw.Container(
              padding: const pw.EdgeInsets.all(4),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('(9%)', style: boldStyle.copyWith(color: accentColor, fontSize: 8)),
                  pw.Text(CurrencyFormatter.format(data.totalSgstAmount), style: boldStyle),
                ],
              ),
            );
          }

          return pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            alignment: alignment,
            child: pw.Text(text, style: style),
          );
        }).toList(),
      ),
    );

    return pw.Table(
      columnWidths: columnWidths,
      border: pw.TableBorder(
        left: borderSide,
        right: borderSide,
        top: borderSide,
        bottom: borderSide,
        verticalInside: borderSide,
      ),
      children: rows,
    );
  }

  static pw.Widget _buildTotalsAndFooter(InvoiceData data, Settings settings, pw.TextStyle baseStyle, pw.TextStyle boldStyle, PdfColor accentColor, pw.Font boldFont) {
    return pw.Column(
      children: [
        pw.IntrinsicHeight(
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
               pw.Expanded(
                flex: 13,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(border: pw.Border(left: pw.BorderSide(color: accentColor), right: pw.BorderSide(color: accentColor))),
                  alignment: pw.Alignment.bottomLeft,
                  child: pw.RichText(
                    text: pw.TextSpan(
                      children: [
                        pw.TextSpan(text: 'Rupees in Words : ', style: boldStyle.copyWith(color: accentColor, fontSize: 10)),
                        pw.TextSpan(text: data.amountInWords, style: baseStyle.copyWith(fontSize: 10)),
                      ],
                    ),
                  ),
                ),
              ),
              pw.Expanded(
                flex: 5,
                child: pw.Column(
                  children: [
                    _buildSummaryRow('Amount Before Tax', data.amountBeforeTax, boldStyle, accentColor),
                    _buildSummaryRow('Loading', data.loadingAmount, boldStyle, accentColor),
                    _buildSummaryRow('Total CGST 9%', data.totalCgstAmount, boldStyle, accentColor),
                    _buildSummaryRow('Total SGST 9%', data.totalSgstAmount, boldStyle, accentColor),
                    _buildSummaryRow('Round off', data.roundOff, boldStyle, accentColor),
                    _buildSummaryRow('G.TOTAL', data.grandTotal, boldStyle, accentColor, isGrandTotal: true),
                  ],
                ),
              ),
            ],
          ),
        ),
        pw.Container(height: 1, color: accentColor),
        pw.Row(
          children: [
            pw.Expanded(
              flex: 3,
              child: pw.Container(
                decoration: pw.BoxDecoration(border: pw.Border(left: pw.BorderSide(color: accentColor), right: pw.BorderSide(color: accentColor))),
                padding: const pw.EdgeInsets.all(12),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('${settings.bankName.toUpperCase()}(BRANCH-${settings.bankBranch.toUpperCase()})', style: boldStyle.copyWith(color: accentColor, fontSize: 11)),
                    pw.Text('A/C NO. : ${settings.accountNumber}', style: boldStyle.copyWith(color: accentColor, fontSize: 11)),
                    pw.Text('IFSC: ${settings.ifsc}', style: boldStyle.copyWith(color: accentColor, fontSize: 11)),
                  ],
                ),
              ),
            ),
            pw.Expanded(
              flex: 2,
              child: pw.Padding(
                padding: const pw.EdgeInsets.all(12),
                child: pw.Column(
                  children: [
                    pw.Text('For. ${settings.companyName.toUpperCase()}', style: boldStyle.copyWith(color: accentColor, fontSize: 10)),
                    pw.SizedBox(height: 50),
                    if (data.signatureImage != null)
                     pw.Image(pw.MemoryImage(data.signatureImage!), height: 50)
                    else
                      pw.SizedBox(height: 50),
                    pw.Text('Authorised Signatory', style: boldStyle.copyWith(color: accentColor, fontSize: 10)),
                  ],
                ),
              ),
            ),
          ],
        ),
        pw.Container(height: 1, color: accentColor),
      ],
    );
  }

  static pw.Widget _buildSummaryRow(String label, double value, pw.TextStyle boldStyle, PdfColor accentColor, {bool isGrandTotal = false}) {
    return pw.Container(
      decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: accentColor))),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Padding(
              padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: pw.Text(label, style: boldStyle.copyWith(color: accentColor, fontSize: 9)),
            ),
          ),
          pw.Container(width: 1, height: 24, color: accentColor),
          pw.Container(
            width: 80,
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            alignment: pw.Alignment.centerRight,
            child: pw.Text(CurrencyFormatter.format(value), style: boldStyle.copyWith(fontSize: 10)),
          ),
        ],
      ),
    );
  }
}
