import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Settings _settings;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _settings = SettingsService.getSettings();
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      await SettingsService.saveSettings(_settings);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Settings updated successfully'),
            backgroundColor: AppTheme.secondaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('Configuration', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.done_all_rounded, size: 20),
            label: const Text('Save'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.primaryColor),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildHeaderTile('Company Profile', Icons.business_rounded, 'Business identity details'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildTextField('Official Company Name', _settings.companyName, (val) => _settings.companyName = val),
                    _buildTextField('Business Tagline', _settings.companyTagline, (val) => _settings.companyTagline = val),
                    _buildTextField('GST Registration Number', _settings.companyGstin, (val) => _settings.companyGstin = val),
                    _buildTextField('Contact Hotline', _settings.companyContact, (val) => _settings.companyContact = val),
                    _buildTextField('Address Line 1', _settings.addressLine1, (val) => _settings.addressLine1 = val),
                    _buildTextField('Address Line 2', _settings.addressLine2, (val) => _settings.addressLine2 = val),
                    _buildTextField('City & Postal Code', _settings.cityPin, (val) => _settings.cityPin = val),
                  ],
                ),
              ),
            ).animate().scale(delay: 100.ms, duration: 400.ms, curve: Curves.easeOutBack),
            
            const SizedBox(height: 32),
            _buildHeaderTile('Settlement Details', Icons.account_balance_rounded, 'Banking and payments'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildTextField('Financial Institution', _settings.bankName, (val) => _settings.bankName = val),
                    _buildTextField('Branch Location', _settings.bankBranch, (val) => _settings.bankBranch = val),
                    _buildTextField('Account Identifier', _settings.accountNumber, (val) => _settings.accountNumber = val),
                    _buildTextField('IFSC / SWIFT Code', _settings.ifsc, (val) => _settings.ifsc = val),
                    _buildTextField('Primary Signatory', _settings.authorisedSignatory, (val) => _settings.authorisedSignatory = val),
                  ],
                ),
              ),
            ).animate().scale(delay: 200.ms, duration: 400.ms, curve: Curves.easeOutBack),
            
            const SizedBox(height: 32),
            _buildHeaderTile('Invoice Customization', Icons.dashboard_customize_rounded, 'Table and column layout'),
            _buildColumnCustomization().animate().scale(delay: 300.ms, duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderTile(String title, IconData icon, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 22),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(subtitle, style: GoogleFonts.outfit(fontSize: 13, color: Colors.slate.shade500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String initialValue, void Function(String) onSaved) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        initialValue: initialValue,
        style: GoogleFonts.outfit(fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.slate.shade400, fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          filled: true,
          fillColor: Colors.slate.shade50,
        ),
        onSaved: (val) => onSaved(val ?? ''),
      ),
    );
  }

  Widget _buildColumnCustomization() {
    final allColumns = [
      'No',
      'Description of Goods',
      'HSN Code',
      'QTY.',
      'Rate',
      'Taxable Value',
      'C.GST Amount',
      'S.GST Amount',
    ];

    return Column(
      children: allColumns.map((col) {
        final isEnabled = _settings.enabledColumns.contains(col);
        final width = _settings.columnWidths[col] ?? 1.0;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(col, style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 15)),
                  subtitle: Text(isEnabled ? 'Shown in PDF' : 'Hidden from PDF', style: TextStyle(fontSize: 12, color: isEnabled ? AppTheme.secondaryColor : Colors.slate)),
                  value: isEnabled,
                  activeColor: AppTheme.primaryColor,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        if (!_settings.enabledColumns.contains(col)) {
                          _settings.enabledColumns.add(col);
                        }
                      } else {
                        if (_settings.enabledColumns.length > 1) {
                          _settings.enabledColumns.remove(col);
                        }
                      }
                    });
                  },
                ),
                if (isEnabled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Row(
                      children: [
                        Text('Weight:', style: TextStyle(fontSize: 12, color: Colors.slate.shade600)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Slider(
                            value: width,
                            min: 0.5,
                            max: 10.0,
                            divisions: 19,
                            activeColor: AppTheme.primaryColor,
                            label: width.toStringAsFixed(1),
                            onChanged: (val) {
                              setState(() {
                                final newWidths = Map<String, double>.from(_settings.columnWidths);
                                newWidths[col] = val;
                                _settings.columnWidths = newWidths;
                              });
                            },
                          ),
                        ),
                        Text(width.toStringAsFixed(1), style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
