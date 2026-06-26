// lib/services/cloudinary_service.dart

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String _cloudName = 'dyi0jkamw'; // from dashboard
  static const String _uploadPreset = 'lost_found_preset'; // preset you created

  static Future<String?> uploadImage(File imageFile) async {
    try {
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = _uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final jsonData = json.decode(String.fromCharCodes(responseData));

      if (response.statusCode == 200) {
        return jsonData['secure_url'];
      } else {
        print('Cloudinary error: ${jsonData['error']['message']}');
        return null;
      }
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }
}
