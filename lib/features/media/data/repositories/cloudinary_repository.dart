import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_constants.dart';

final cloudinaryRepositoryProvider = Provider((ref) => CloudinaryRepository());

class CloudinaryRepository {
  Future<String> uploadImage(
    XFile file,
    String folder,
    Function(double progress) onProgress,
  ) async {
    try {
      final uri = Uri.parse(
        '${AppConstants.cloudinaryBaseUrl}/${AppConstants.cloudinaryCloudName}/image/upload',
      );

      final request = http.MultipartRequest('POST', uri);

      // Add fields
      request.fields['upload_preset'] = AppConstants.cloudinaryUploadPreset;
      request.fields['folder'] = folder;
      request.fields['resource_type'] = 'image';

      // Read file bytes (works on both web and mobile)
      final bytes = await file.readAsBytes();
      final multipartFile = http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: file.name,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(multipartFile);

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return jsonResponse['secure_url'] as String;
      } else {
        throw Exception('Failed to upload image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  Future<String> uploadAvatar(XFile file, String uid) async {
    try {
      final folder = AppConstants.avatarFolder(uid);
      final url = await uploadImage(
        file,
        folder,
        (progress) {}, // Progress callback not used for avatar
      );
      return url;
    } catch (e) {
      rethrow;
    }
  }

  Future<String> uploadChatImage(
    XFile file,
    String uid,
    Function(double progress) onProgress,
  ) async {
    try {
      final folder = AppConstants.imageFolder(uid);
      return await uploadImage(file, folder, onProgress);
    } catch (e) {
      rethrow;
    }
  }

  Future<String> uploadChatFile(
    XFile file,
    String uid,
    Function(double progress) onProgress,
  ) async {
    try {
      final folder = AppConstants.filesFolder(uid);
      return await uploadRawFile(file, folder, onProgress);
    } catch (e) {
      rethrow;
    }
  }

  Future<String> uploadRawFile(
    XFile file,
    String folder,
    Function(double progress) onProgress,
  ) async {
    try {
      final uri = Uri.parse(
        '${AppConstants.cloudinaryBaseUrl}/${AppConstants.cloudinaryCloudName}/raw/upload',
      );

      final request = http.MultipartRequest('POST', uri);

      // Add fields - use main preset for now (works for both images and raw)
      request.fields['upload_preset'] = AppConstants.cloudinaryUploadPreset;
      request.fields['folder'] = folder;
      request.fields['resource_type'] = 'raw';

      // Read file bytes (works on both web and mobile)
      final bytes = await file.readAsBytes();
      final multipartFile = http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: file.name,
      );
      request.files.add(multipartFile);

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return jsonResponse['secure_url'] as String;
      } else {
        throw Exception('Failed to upload file: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error uploading file: $e');
    }
  }
}
