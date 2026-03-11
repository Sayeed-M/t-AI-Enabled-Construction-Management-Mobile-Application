import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'report_controller.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';

class ReportCreateScreen extends ConsumerStatefulWidget {
  const ReportCreateScreen({super.key});

  @override
  ConsumerState<ReportCreateScreen> createState() => _ReportCreateScreenState();
}

class _ReportCreateScreenState extends ConsumerState<ReportCreateScreen> {
  final TextEditingController _descController = TextEditingController();

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                ref
                    .read(reportFormControllerProvider.notifier)
                    .pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                ref
                    .read(reportFormControllerProvider.notifier)
                    .pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(reportFormControllerProvider);
    final theme = Theme.of(context);

    // Error Listener
    if (formState.error != null) {
      // Use microtask to avoid build collision
      // Use addPostFrameCallback to avoid build collision
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(formState.error!), backgroundColor: Colors.red),
          );
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Site Report'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              label: 'Description',
              controller: _descController,
              maxLines: 4,
            ),
            const SizedBox(height: 24),

            // Location Section
            Text('Location',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: formState.latitude != null
                        ? Text(
                            'Lat: ${formState.latitude!.toStringAsFixed(4)}, Lng: ${formState.longitude!.toStringAsFixed(4)}')
                        : const Text('No location captured'),
                  ),
                  TextButton.icon(
                    onPressed: formState.isLoading
                        ? null
                        : () {
                            ref
                                .read(reportFormControllerProvider.notifier)
                                .captureLocation();
                          },
                    icon: const Icon(Icons.my_location),
                    label: const Text('Capture Code'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Photos Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Site Photos',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: formState.isLoading ? null : _showImageSourceSheet,
                  icon: const Icon(Icons.add_a_photo),
                  label: const Text('Add Photo'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (formState.imagePaths.isEmpty)
              Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Colors.grey.shade300, style: BorderStyle.solid),
                ),
                child: const Center(child: Text('No photos added')),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: formState.imagePaths.length,
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(formState.imagePaths[index]),
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),

            const SizedBox(height: 32),

            CustomButton(
              text: 'Save Report',
              isLoading: formState.isLoading,
              onPressed: () async {
                // Hardcoded Project ID 1 for now, in real app this would come from route arguments
                final success = await ref
                    .read(reportFormControllerProvider.notifier)
                    .saveReport(_descController.text, 1);

                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report saved successfully!')),
                  );
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
