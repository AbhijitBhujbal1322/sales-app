import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:project_tracker/core/app_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/profile_model.dart';
import '../model/smart_devices.dart';

class ProfileService {

  static Future<ProfileModel?> getProfile() async {
    try {

      final prefs =
      await SharedPreferences.getInstance();

      int userId =
          prefs.getInt("user_id") ?? 0;

      print("Saved User ID = $userId");

      final response = await http.post(
        Uri.parse(AppConfig.getprofile),
        body: {
          "action": "get_profile",
          "user_id": userId.toString(),
        },
      );

      print("Response Body = ${response.body}");

      if (response.statusCode == 200) {
        final data =
        jsonDecode(response.body);

        return ProfileModel.fromJson(data);
      }

      return null;

    } catch (e) {
      print(e);
      return null;
    }
  }

  static Future<bool> updateProfile({
    required String name,
    required String phone,
    String? designation,
    File? imageFile,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int userId = prefs.getInt("user_id") ?? 0;

      var request = http.MultipartRequest(
        "POST",
        Uri.parse(AppConfig.getprofile),
      );

      // ⚠️ FIX ACTION (VERY IMPORTANT)
      request.fields["action"] = "update_info"; // <-- CHANGE THIS (confirm with backend)
      request.fields["user_id"] = userId.toString();
      request.fields["name"] = name;
      request.fields["phone"] = phone;

      // ADD THIS (missing in your code)
      request.fields["designation"] = designation ?? "";

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            "image", // ⚠️ confirm backend key
            imageFile.path,
          ),
        );
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      print("STATUS: ${response.statusCode}");
      print("BODY: $responseBody");

      // ❗ IMPORTANT: don't trust only statusCode
      return response.statusCode == 200 &&
          responseBody.contains("success");
    } catch (e) {
      print("ERROR: $e");
      return false;
    }
  }
}