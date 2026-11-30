import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:project_tracker/core/app_config.dart';

import '../model/smart_devices.dart';

class ProjectService {

  static Future<bool> addProject(
      Map<String, dynamic> projectData,
      ) async {

    final response = await http.post(
      Uri.parse(AppConfig.createProjects),
      body: {
        "action": "create_project",
        "customer_id":
        projectData["customer_id"].toString(),

        "project_name":
        projectData["project_name"].toString(),

        "project_type_id":
        projectData["project_type_id"].toString(),

        "deadline":
        projectData["deadline"].toString(),

        "description":
        projectData["description"].toString(),

        "items_json":
        jsonEncode(projectData["items_json"]),

        "summary_json":
        jsonEncode(projectData["summary_json"]),
      },

    );

    print("Status Code : ${response.statusCode}");
    print("Response : ${response.body}");

    if (response.statusCode == 200) {

      final responseData =
      jsonDecode(response.body);

      print("Decoded Response:");
      print(responseData);

      if (responseData["success"] == true) {

        print(
          "Session ID : ${responseData["session_id"]}",
        );

        return true;
      }
    }

    return false;
  }

  static Future<List<dynamic>> getCustomers() async {

    final response = await http.get(
      Uri.parse(AppConfig.getCustomers),
    );

    print("Customer API:");
    print(response.body);

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      print("Decoded:");
      print(data);

      return data["data"]["customers"] ?? [];   // ✅ FIX HERE
    }

    return [];
  }
  static Future<List<SmartDevices>> getProducts() async {
    final uri = Uri.parse(AppConfig.getProducts).replace(
      queryParameters: {
        "action": "get_products",
      },
    );

    final response = await http.get(uri);
    print("Products list : ${response.body}");
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      return (json["data"] as List)
          .map((e) => SmartDevices.fromJson(e))
          .toList();
    }

    return [];
  }
}