import 'package:hive/hive.dart';

part 'settings.g.dart';

@HiveType(typeId: 0)
class Settings extends HiveObject {
  @HiveField(0)
  String companyName;

  @HiveField(1)
  String companyTagline;

  @HiveField(2)
  String companyGstin;

  @HiveField(3)
  String companyContact;

  @HiveField(4)
  String addressLine1;

  @HiveField(5)
  String addressLine2;

  @HiveField(6)
  String cityPin;

  @HiveField(7)
  String bankName;

  @HiveField(8)
  String bankBranch;

  @HiveField(9)
  String accountNumber;

  @HiveField(10)
  String ifsc;

  @HiveField(11)
  String authorisedSignatory;

  @HiveField(12)
  List<String> enabledColumns;

  @HiveField(13)
  Map<String, double> columnWidths;

  Settings({
    this.companyName = '',
    this.companyTagline = '',
    this.companyGstin = '',
    this.companyContact = '',
    this.addressLine1 = '',
    this.addressLine2 = '',
    this.cityPin = '',
    this.bankName = '',
    this.bankBranch = '',
    this.accountNumber = '',
    this.ifsc = '',
    this.authorisedSignatory = '',
    this.enabledColumns = const [
      'No',
      'Description of Goods',
      'HSN Code',
      'QTY.',
      'Rate',
      'Taxable Value',
      'C.GST Amount',
      'S.GST Amount',
    ],
    this.columnWidths = const {
      'No': 1.2,
      'Description of Goods': 4.0,
      'HSN Code': 2.0,
      'QTY.': 2.1,
      'Rate': 2.0,
      'Taxable Value': 1.8,
      'C.GST Amount': 2.8,
      'S.GST Amount': 2.2,
    },
  });

  factory Settings.defaultSettings() {
    return Settings(
      companyName: 'NITESHBHAI RAMANLAL MISTRY',
      companyTagline: 'All types of Aluminium Door, Window, Partition, ACP, Glass Trading & Labour works',
      companyGstin: '24AFUPM0687A1ZE',
      companyContact: '9723002486',
      addressLine1: 'K-503 Divyajivan lifestyle',
      addressLine2: 'Opp.DipakSchool, Nikol',
      cityPin: 'Ahmedabad 382350, Gujrat',
      bankName: 'Bank of Baroda',
      bankBranch: 'ASARWA, AHMEDABAD',
      accountNumber: '03210100005464',
      ifsc: 'BARB0ASARWA',
      authorisedSignatory: 'NITESHBHAI MISTRY',
    );
  }
}
