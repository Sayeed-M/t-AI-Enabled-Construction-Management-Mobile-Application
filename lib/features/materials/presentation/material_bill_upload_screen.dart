import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../finance/domain/finance_request_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class MaterialBillUploadScreen extends ConsumerStatefulWidget {
  const MaterialBillUploadScreen({super.key});

  @override
  ConsumerState<MaterialBillUploadScreen> createState() =>
      _MaterialBillUploadScreenState();
}

class _MaterialBillUploadScreenState
    extends ConsumerState<MaterialBillUploadScreen> {
  String? _selectedFileName;
  bool _isUploading = false;
  final _amountController = TextEditingController();
  final _vendorController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _vendorController.dispose();
    super.dispose();
  }

  void _pickFile() async {
    // Mock file picking
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _selectedFileName = 'bill_${DateTime.now().millisecondsSinceEpoch}.pdf';
    });
  }

  void _uploadBill() async {
    if (_selectedFileName == null ||
        _amountController.text.isEmpty ||
        _vendorController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please fill all fields and select a file')));
      return;
    }

    setState(() => _isUploading = true);

    // Simulate upload delay
    await Future.delayed(const Duration(seconds: 1));

    try {
      final userAsync = ref.read(authProvider);
      final currentUser = userAsync.value;

      if (currentUser == null) throw Exception("User not logged in");

      final box = Hive.box<FinanceRequestModel>('financeRequestsBox');
      final newRequest = FinanceRequestModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Bill: ${_vendorController.text}',
        amount: double.tryParse(_amountController.text) ?? 0.0,
        requesterId: currentUser.id.toString(),
        requesterName: currentUser.name,
        reason: 'Material Bill Upload (File: $_selectedFileName)',
        status: 'pending',
        requestedAt: DateTime.now(),
      );

      await box.put(newRequest.id, newRequest);

      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bill Uploaded & Request Sent!')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error uploading bill: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Material Bill')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Upload Vendor Bill/Invoice',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: _vendorController,
              decoration: const InputDecoration(
                labelText: 'Vendor Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.store),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Total Amount (₹)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.currency_rupee),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Icon(Icons.upload_file,
                      size: 48, color: Colors.blue.shade300),
                  const SizedBox(height: 8),
                  Text(_selectedFileName ?? 'No file selected'),
                  TextButton(
                      onPressed: _pickFile,
                      child: _selectedFileName == null
                          ? const Text('Select Bill Image/PDF')
                          : const Text('Change File'))
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _isUploading ? null : _uploadBill,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: _isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Submit Bill'),
            )
          ],
        ),
      ),
    );
  }
}
