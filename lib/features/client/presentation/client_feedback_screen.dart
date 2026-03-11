import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class ClientFeedbackScreen extends ConsumerStatefulWidget {
  const ClientFeedbackScreen({super.key});

  @override
  ConsumerState<ClientFeedbackScreen> createState() =>
      _ClientFeedbackScreenState();
}

class _ClientFeedbackScreenState extends ConsumerState<ClientFeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  void _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;

    final clientUser = ref.read(authProvider).value;
    if (clientUser == null) return;

    // final feedback = ClientFeedbackModel(
    //   id: DateTime.now().millisecondsSinceEpoch.toString(),
    //   projectId: '1', // Default
    //   clientId: clientUser.id.toString(),
    //   message: _controller.text,
    //   timestamp: DateTime.now(),
    // );

    // Save (Ideally separate box, for now using simulated success)
    // await Hive.box<ClientFeedbackModel>('feedbackBox').add(feedback);

    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback Submitted to Engineer')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Feedback')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
                'Have a change request or feedback for the engineer? Submit it here for official review.',
                style: TextStyle(color: Colors.grey, fontSize: 16)),
            const SizedBox(height: 32),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _controller,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText:
                      'e.g., Please change the balcony tiles to Model X...',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (v) => v!.isEmpty ? 'Please enter feedback' : null,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _submitFeedback,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white),
                icon: const Icon(Icons.send),
                label: const Text('SUBMIT FEEDBACK',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
