import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../domain/report_model.dart';
import '../data/report_repository.dart';

// State to hold form data temporarily
class ReportFormState {
  final List<String> imagePaths;
  final double? latitude;
  final double? longitude;
  final bool isLoading;
  final String? error;

  ReportFormState({
    this.imagePaths = const [],
    this.latitude,
    this.longitude,
    this.isLoading = false,
    this.error,
  });

  ReportFormState copyWith({
    List<String>? imagePaths,
    double? latitude,
    double? longitude,
    bool? isLoading,
    String? error,
  }) {
    return ReportFormState(
      imagePaths: imagePaths ?? this.imagePaths,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final reportFormControllerProvider =
    StateNotifierProvider.autoDispose<ReportFormController, ReportFormState>(
        (ref) {
  return ReportFormController(ReportRepository());
});

class ReportFormController extends StateNotifier<ReportFormState> {
  final ReportRepository _repository;
  final ImagePicker _picker = ImagePicker();

  ReportFormController(this._repository) : super(ReportFormState());

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        state = state.copyWith(isLoading: true);

        final savedPath = await _repository.saveImage(File(image.path));

        if (savedPath != null) {
          state = state.copyWith(
            imagePaths: [...state.imagePaths, savedPath],
            isLoading: false,
          );
        } else {
          state =
              state.copyWith(isLoading: false, error: 'Failed to save image');
        }
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> captureLocation() async {
    state = state.copyWith(isLoading: true);
    try {
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state = state.copyWith(
              isLoading: false, error: 'Location permissions are denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(
            isLoading: false,
            error: 'Location permissions are permanently denied');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      state = state.copyWith(
        latitude: position.latitude,
        longitude: position.longitude,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> saveReport(String description, int projectId) async {
    if (description.isEmpty) {
      state = state.copyWith(error: 'Description is required');
      return false;
    }
    if (state.latitude == null || state.longitude == null) {
      state = state.copyWith(error: 'GPS Location is required');
      return false;
    }

    state = state.copyWith(isLoading: true);

    try {
      final newId = DateTime.now().millisecondsSinceEpoch;
      final report = ReportModel(
        id: newId,
        projectId: projectId,
        description: description,
        imagePaths: state.imagePaths,
        latitude: state.latitude!,
        longitude: state.longitude!,
        createdAt: DateTime.now(),
        engineerId: 'user_1', // Placeholder or pass as argument
      );

      await _repository.addReport(report);

      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}
