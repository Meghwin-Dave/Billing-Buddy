import 'dart:typed_data';
import 'invoice_item.dart';

class InvoiceData {
  final String companyName;
  final String companyTagline;
  final String companyGstin;
  final String companyContact;
  final String addressLine1;
  final String addressLine2;
  final String cityPin;
  final String partyName;
  final String partyAddressLine1;
  final String partyAddressLine2;
  final String partyGstin;
  final String invoiceNo;
  final String invoiceDate;
  final String challanNo;
  final String challanDate;
  final List<InvoiceItem> items;
  final double totalTaxableValue;
  final double amountBeforeTax;
  final double loadingAmount;
  final double totalCgstPercent;
  final double totalSgstPercent;
  final double totalCgstAmount;
  final double totalSgstAmount;
  final double roundOff;
  final double grandTotal;
  final String amountInWords;
  final String bankName;
  final String bankBranch;
  final String accountNumber;
  final String ifsc;
  final String authorisedSignatory;
  final Uint8List? signatureImage;

  const InvoiceData({
    required this.companyName,
    required this.companyTagline,
    required this.companyGstin,
    required this.companyContact,
    required this.addressLine1,
    required this.addressLine2,
    required this.cityPin,
    required this.partyName,
    required this.partyAddressLine1,
    required this.partyAddressLine2,
    required this.partyGstin,
    required this.invoiceNo,
    required this.invoiceDate,
    required this.challanNo,
    required this.challanDate,
    required this.items,
    required this.totalTaxableValue,
    required this.amountBeforeTax,
    required this.loadingAmount,
    required this.totalCgstPercent,
    required this.totalSgstPercent,
    required this.totalCgstAmount,
    required this.totalSgstAmount,
    required this.roundOff,
    required this.grandTotal,
    required this.amountInWords,
    required this.bankName,
    required this.bankBranch,
    required this.accountNumber,
    required this.ifsc,
    required this.authorisedSignatory,
    this.signatureImage,
  });

  Map<String, dynamic> toMap() {
    return {
      'companyName': companyName,
      'companyTagline': companyTagline,
      'companyGstin': companyGstin,
      'companyContact': companyContact,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'cityPin': cityPin,
      'partyName': partyName,
      'partyAddressLine1': partyAddressLine1,
      'partyAddressLine2': partyAddressLine2,
      'partyGstin': partyGstin,
      'invoiceNo': invoiceNo,
      'invoiceDate': invoiceDate,
      'challanNo': challanNo,
      'challanDate': challanDate,
      'items': items.map((item) => item.toMap()).toList(),
      'totalTaxableValue': totalTaxableValue,
      'amountBeforeTax': amountBeforeTax,
      'loadingAmount': loadingAmount,
      'totalCgstPercent': totalCgstPercent,
      'totalSgstPercent': totalSgstPercent,
      'totalCgstAmount': totalCgstAmount,
      'totalSgstAmount': totalSgstAmount,
      'roundOff': roundOff,
      'grandTotal': grandTotal,
      'amountInWords': amountInWords,
      'bankName': bankName,
      'bankBranch': bankBranch,
      'accountNumber': accountNumber,
      'ifsc': ifsc,
      'authorisedSignatory': authorisedSignatory,
      'signatureImage': signatureImage,
    };
  }

  factory InvoiceData.fromMap(Map<String, dynamic> map) {
    double toDouble(dynamic val) => (val as num?)?.toDouble() ?? 0.0;

    return InvoiceData(
      companyName: map['companyName'] ?? '',
      companyTagline: map['companyTagline'] ?? '',
      companyGstin: map['companyGstin'] ?? '',
      companyContact: map['companyContact'] ?? '',
      addressLine1: map['addressLine1'] ?? '',
      addressLine2: map['addressLine2'] ?? '',
      cityPin: map['cityPin'] ?? '',
      partyName: map['partyName'] ?? '',
      partyAddressLine1: map['partyAddressLine1'] ?? '',
      partyAddressLine2: map['partyAddressLine2'] ?? '',
      partyGstin: map['partyGstin'] ?? '',
      invoiceNo: map['invoiceNo'] ?? '',
      invoiceDate: map['invoiceDate'] ?? '',
      challanNo: map['challanNo'] ?? '',
      challanDate: map['challanDate'] ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((i) => InvoiceItem.fromMap(i as Map<String, dynamic>))
              .toList() ??
          [],
      totalTaxableValue: toDouble(map['totalTaxableValue']),
      amountBeforeTax: toDouble(map['amountBeforeTax']),
      loadingAmount: toDouble(map['loadingAmount']),
      totalCgstPercent: toDouble(map['totalCgstPercent']),
      totalSgstPercent: toDouble(map['totalSgstPercent']),
      totalCgstAmount: toDouble(map['totalCgstAmount']),
      totalSgstAmount: toDouble(map['totalSgstAmount']),
      roundOff: toDouble(map['roundOff']),
      grandTotal: toDouble(map['grandTotal']),
      amountInWords: map['amountInWords'] ?? '',
      bankName: map['bankName'] ?? '',
      bankBranch: map['bankBranch'] ?? '',
      accountNumber: map['accountNumber'] ?? '',
      ifsc: map['ifsc'] ?? '',
      authorisedSignatory: map['authorisedSignatory'] ?? '',
      signatureImage: map['signatureImage'] as Uint8List?,
    );
  }
}
