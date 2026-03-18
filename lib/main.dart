import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'models/invoice_data.dart';
import 'models/invoice_item.dart';
import 'models/settings.dart';
import 'services/settings_service.dart';
import 'utils/pdf_generator.dart';
import 'utils/number_to_words.dart';
import 'utils/currency_formatter.dart';
import 'screens/settings_screen.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService.init();
  runApp(const InvoiceApp());
}

class InvoiceApp extends StatelessWidget {
  const InvoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Invoice Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const InvoiceScreen(),
    );
  }
}

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen({super.key});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late Settings _settings;

  final _partyNameController = TextEditingController();
  final _partyAddressLine1Controller = TextEditingController();
  final _partyAddressLine2Controller = TextEditingController();
  final _partyGstinController = TextEditingController();

  final _invoiceNoController = TextEditingController();
  final _invoiceDateController = TextEditingController(
    text: DateFormat('dd/MM/yyyy').format(DateTime.now()),
  );
  final _challanNoController = TextEditingController();
  final _challanDateController = TextEditingController();

  final _loadingController = TextEditingController(text: '0');
  final _roundOffController = TextEditingController(text: '0');
  
  // Totals (read-only)
  final _totalTaxableValueController = TextEditingController();
  final _amountBeforeTaxController = TextEditingController();
  final _totalCgstAmountController = TextEditingController();
  final _totalSgstAmountController = TextEditingController();
  final _grandTotalController = TextEditingController();
  final _amountInWordsController = TextEditingController();

  final List<InvoiceItemController> _items = [InvoiceItemController()];

  @override
  void initState() {
    super.initState();
    _settings = SettingsService.getSettings();
    _updateTotals();
  }

  void _updateTotals() {
    double totalTaxable = 0;
    double totalCgst = 0;
    double totalSgst = 0;

    for (var item in _items) {
      final qty = double.tryParse(item.quantity.text) ?? 0;
      final rate = double.tryParse(item.rate.text) ?? 0;
      final taxable = qty * rate;
      
      // Update item taxable value
      item.taxableValue.text = taxable.toStringAsFixed(2);
      
      final cgst = taxable * 0.09; // Assuming 9% as per requirement
      final sgst = taxable * 0.09;
      
      item.cgstAmount.text = cgst.toStringAsFixed(2);
      item.sgstAmount.text = sgst.toStringAsFixed(2);
      item.cgstPercent.text = "9";
      item.sgstPercent.text = "9";

      totalTaxable += taxable;
      totalCgst += cgst;
      totalSgst += sgst;
    }

    final loading = double.tryParse(_loadingController.text) ?? 0;
    final roundOff = double.tryParse(_roundOffController.text) ?? 0;

    final amountBeforeTax = totalTaxable + loading;
    final grandTotal = amountBeforeTax + totalCgst + totalSgst + roundOff;

    setState(() {
      _totalTaxableValueController.text = CurrencyFormatter.format(totalTaxable);
      _amountBeforeTaxController.text = CurrencyFormatter.format(amountBeforeTax);
      _totalCgstAmountController.text = CurrencyFormatter.format(totalCgst);
      _totalSgstAmountController.text = CurrencyFormatter.format(totalSgst);
      _grandTotalController.text = CurrencyFormatter.format(grandTotal);
      _amountInWordsController.text = NumberToWords.convert(grandTotal);
    });
  }

  void _addItem() {
    setState(() {
      _items.add(InvoiceItemController());
      _updateTotals();
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items.removeAt(index);
        _updateTotals();
      });
    }
  }

  Future<void> _generatePdf() async {
    if (!_formKey.currentState!.validate()) return;

    final invoiceData = InvoiceData(
      companyName: _settings.companyName,
      companyTagline: _settings.companyTagline,
      companyGstin: _settings.companyGstin,
      companyContact: _settings.companyContact,
      addressLine1: _settings.addressLine1,
      addressLine2: _settings.addressLine2,
      cityPin: _settings.cityPin,
      partyName: _partyNameController.text,
      partyAddressLine1: _partyAddressLine1Controller.text,
      partyAddressLine2: _partyAddressLine2Controller.text,
      partyGstin: _partyGstinController.text,
      invoiceNo: _invoiceNoController.text,
      invoiceDate: _invoiceDateController.text,
      challanNo: _challanNoController.text,
      challanDate: _challanDateController.text,
      items: _items.map((i) => i.toModel()).toList(),
      totalTaxableValue: double.tryParse(_totalTaxableValueController.text.replaceAll(',', '')) ?? 0,
      amountBeforeTax: double.tryParse(_amountBeforeTaxController.text.replaceAll(',', '')) ?? 0,
      loadingAmount: double.tryParse(_loadingController.text) ?? 0,
      totalCgstPercent: 9.0,
      totalSgstPercent: 9.0,
      totalCgstAmount: double.tryParse(_totalCgstAmountController.text.replaceAll(',', '')) ?? 0,
      totalSgstAmount: double.tryParse(_totalSgstAmountController.text.replaceAll(',', '')) ?? 0,
      roundOff: double.tryParse(_roundOffController.text) ?? 0,
      grandTotal: double.tryParse(_grandTotalController.text.replaceAll(',', '')) ?? 0,
      amountInWords: _amountInWordsController.text,
      bankName: _settings.bankName,
      bankBranch: _settings.bankBranch,
      accountNumber: _settings.accountNumber,
      ifsc: _settings.ifsc,
      authorisedSignatory: _settings.authorisedSignatory,
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Invoice Preview')),
          body: PdfPreview(
            build: (format) => PdfGenerator.generate(invoiceData, _settings, format),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text('Invoice Pro', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
            ),
            child: IconButton(
              icon: Icon(Icons.settings_outlined, color: Theme.of(context).colorScheme.primary),
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
                setState(() {
                  _settings = SettingsService.getSettings();
                });
              },
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Billed To'),
              _buildPartySection().animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
              const SizedBox(height: 24),
              _buildSectionTitle('Invoice Metadata'),
              _buildInvoiceDetailsSection().animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.1),
              const SizedBox(height: 24),
              _buildSectionTitle('Items & Services'),
              _buildItemsSection().animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1),
              const SizedBox(height: 24),
              _buildSectionTitle('Tax Summary & Total'),
              _buildTotalsSection().animate().fadeIn(duration: 400.ms, delay: 300.ms).slideY(begin: 0.1),
              const SizedBox(height: 40),
              _buildGenerateButton().animate().fadeIn(duration: 400.ms, delay: 400.ms).scale(begin: const Offset(0.9, 0.9)),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: Colors.slate.shade500,
        ),
      ),
    );
  }

  Widget _buildGenerateButton() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: _generatePdf,
        icon: const Icon(Icons.picture_as_pdf_rounded),
        label: const Text('Generate Professional Invoice'),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 60),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _buildPartySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _textField(_partyNameController, 'Client Name', Icons.person_outline),
            Row(
              children: [
                Expanded(child: _textField(_partyGstinController, 'GST Number', Icons.assignment_ind_outlined)),
              ],
            ),
            _textField(_partyAddressLine1Controller, 'Address Lane 1', Icons.location_on_outlined),
            _textField(_partyAddressLine2Controller, 'Address Lane 2', null),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _textField(_invoiceNoController, 'Invoice #', Icons.tag_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _textField(_invoiceDateController, 'Bill Date', Icons.calendar_today_outlined)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _textField(_challanNoController, 'Challan #', Icons.receipt_long_outlined)),
                const SizedBox(width: 12),
                Expanded(child: _textField(_challanDateController, 'Challan Date', Icons.date_range_outlined)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection() {
    return Column(
      children: [
        ..._items.asMap().entries.map((entry) {
          int idx = entry.key;
          InvoiceItemController item = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'ITEM ${idx + 1}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.slate),
                        onPressed: () => _removeItem(idx),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _textField(item.description, 'Description (e.g. 5mm tough.Glass)', Icons.inventory_2_outlined),
                  Row(
                    children: [
                      Expanded(child: _textField(item.hsn, 'HSN Code', null)),
                      const SizedBox(width: 12),
                      Expanded(child: _textField(item.quantity, 'Quantity', null, keyboardType: TextInputType.number, onChanged: (_) => _updateTotals())),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: _textField(item.rate, 'Rate', Icons.currency_rupee_rounded, keyboardType: TextInputType.number, onChanged: (_) => _updateTotals())),
                      const SizedBox(width: 12),
                      Expanded(child: _textField(item.taxableValue, 'Subtotal', null, readOnly: true)),
                    ],
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.05);
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _addItem,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Another Line Item'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            side: BorderSide(color: Colors.slate.shade300),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalsSection() {
    return Card(
      color: Colors.slate.shade900,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _totalsField(_loadingController, 'Loading Charges', onChanged: (_) => _updateTotals()),
            _totalsField(_roundOffController, 'Round Off Adjustment', onChanged: (_) => _updateTotals()),
            const Divider(color: Colors.white12, height: 32),
            _totalsReadOnlyField('Total Before Tax', _amountBeforeTaxController),
            _totalsReadOnlyField('Total CGST (9%)', _totalCgstAmountController),
            _totalsReadOnlyField('Total SGST (9%)', _totalSgstAmountController),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Grand Total', style: TextStyle(color: Colors.white70, fontSize: 16)),
                      Text(
                        '₹ ${_grandTotalController.text}',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _amountInWordsController.text,
                    style: const TextStyle(color: Colors.white54, fontSize: 12, fontStyle: FontStyle.italic),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _textField(TextEditingController controller, String label, IconData? icon, {bool readOnly = false, TextInputType? keyboardType, void Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: keyboardType,
        onChanged: onChanged,
        style: GoogleFonts.outfit(fontSize: 15),
        decoration: InputDecoration(
          prefixIcon: icon != null ? Icon(icon, size: 20) : null,
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _totalsField(TextEditingController controller, String label, {void Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white70))),
          SizedBox(
            width: 120,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white10,
                isDense: true,
                contentPadding: EdgeInsets.all(10),
                border: InputBorder.none,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalsReadOnlyField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(controller.text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class InvoiceItemController {
  final description = TextEditingController();
  final hsn = TextEditingController();
  final quantity = TextEditingController();
  final rate = TextEditingController();
  final taxableValue = TextEditingController();
  final cgstPercent = TextEditingController();
  final sgstPercent = TextEditingController();
  final cgstAmount = TextEditingController();
  final sgstAmount = TextEditingController();

  InvoiceItem toModel() {
    return InvoiceItem(
      description: description.text,
      hsn: hsn.text,
      quantity: quantity.text,
      rate: double.tryParse(rate.text) ?? 0,
      taxableValue: double.tryParse(taxableValue.text) ?? 0,
      cgstPercent: double.tryParse(cgstPercent.text) ?? 0,
      sgstPercent: double.tryParse(sgstPercent.text) ?? 0,
      cgstAmount: double.tryParse(cgstAmount.text) ?? 0,
      sgstAmount: double.tryParse(sgstAmount.text) ?? 0,
    );
  }
}
