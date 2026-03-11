import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../company/domain/company_model.dart';

class CompanySetupScreen extends StatefulWidget {
  const CompanySetupScreen({super.key});

  @override
  State<CompanySetupScreen> createState() => _CompanySetupScreenState();
}

class _CompanySetupScreenState extends State<CompanySetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _companyAddressController = TextEditingController();
  final _companyPhoneController = TextEditingController();
  final _companyEmailController = TextEditingController();
  final _taxIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCompanyData();
  }

  void _loadCompanyData() async {
    final box = await Hive.openBox<CompanyModel>('companyBox');
    final company = box.get('main_company');

    if (company != null) {
      if (mounted) {
        setState(() {
          _companyNameController.text = company.name;
          _companyAddressController.text = company.address;
          _companyPhoneController.text = company.phone;
          _companyEmailController.text = company.email;
          _taxIdController.text = company.gstNumber;
        });
      }
    }
  }

  void _saveCompanyData() async {
    if (_formKey.currentState!.validate()) {
      final box = await Hive.openBox<CompanyModel>('companyBox');

      final newCompany = CompanyModel(
        id: 'main_company',
        name: _companyNameController.text.trim(),
        address: _companyAddressController.text.trim(),
        ownerName: 'Admin', // Could handle dynamically
        email: _companyEmailController.text.trim(),
        phone: _companyPhoneController.text.trim(),
        gstNumber: _taxIdController.text.trim(),
        isSetupCompleted: true,
      );

      await box.put('main_company', newCompany);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Company settings saved successfully')),
        );
        // Navigate to dashboard after save
        Navigator.pushReplacementNamed(context, '/adminDashboard');
      }
    }
  }

  void _skipSetup() {
    Navigator.pushReplacementNamed(context, '/adminDashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Setup'),
        backgroundColor: Colors.blue,
        actions: [
          TextButton(
            onPressed: _skipSetup,
            child: const Text('Skip', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Company Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _companyNameController,
              decoration: const InputDecoration(
                labelText: 'Company Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _companyAddressController,
              decoration: const InputDecoration(
                labelText: 'Company Address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              maxLines: 3,
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _companyPhoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _companyEmailController,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value?.isEmpty ?? true) return 'Required';
                if (!value!.contains('@')) return 'Invalid email';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _taxIdController,
              decoration: const InputDecoration(
                labelText: 'Tax ID / GST Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.receipt_long),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saveCompanyData,
              icon: const Icon(Icons.save),
              label: const Text('Save & Continue'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _companyAddressController.dispose();
    _companyPhoneController.dispose();
    _companyEmailController.dispose();
    _taxIdController.dispose();
    super.dispose();
  }
}
