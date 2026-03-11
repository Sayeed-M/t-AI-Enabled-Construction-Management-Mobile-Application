import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ProfileAvatar extends StatefulWidget {
  final String? imagePath;
  final bool isEditable;
  final Function(String newPath)? onImageChanged;

  const ProfileAvatar({
    super.key,
    this.imagePath,
    this.isEditable = false,
    this.onImageChanged,
  });

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    if (!widget.isEditable) return;

    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      // Save to local directory
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = path.basename(image.path);
      final savedImage =
          await File(image.path).copy('${appDir.path}/$fileName');

      if (widget.onImageChanged != null) {
        widget.onImageChanged!(savedImage.path);
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = widget.imagePath != null && widget.imagePath!.isNotEmpty;
    final imageFile = hasImage ? File(widget.imagePath!) : null;

    return Stack(
      children: [
        GestureDetector(
          onTap: _pickImage,
          child: CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey[200],
            backgroundImage:
                hasImage && imageFile != null && imageFile.existsSync()
                    ? FileImage(imageFile)
                    : null,
            child: !hasImage ||
                    (hasImage && imageFile != null && !imageFile.existsSync())
                ? Icon(Icons.person, size: 50, color: Colors.grey[400])
                : null,
          ),
        ),
        if (widget.isEditable)
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.camera_alt, size: 18, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}
