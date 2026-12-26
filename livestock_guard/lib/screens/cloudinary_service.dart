import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class CloudinaryService {
  CloudinaryService._();

  static const String _cloudName = 'njlhar5p';
  static const String _uploadPreset = 'livestock_animals';

  /// Uploads image bytes to Cloudinary and returns the image URL.
  static Future<String> uploadImage(Uint8List bytes) async {
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse(
              'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
            ),
          )
          ..fields['upload_preset'] = _uploadPreset
          ..files.add(
            http.MultipartFile.fromBytes('file', bytes, filename: 'animal.jpg'),
          );

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode != 200) {
      throw Exception('Image upload failed: ${response.body}');
    }

    return jsonDecode(response.body)['secure_url'] as String;
  }
}
