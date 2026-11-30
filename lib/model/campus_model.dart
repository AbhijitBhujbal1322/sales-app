import 'package:project_tracker/model/smart_devices.dart';

class CampusModel {
  final String name;
  final String icon;

  int count;
  List<SmartDevices> devices;
  CampusModel({
    required this.name,
    required this.icon,
    required this.devices,
    this.count = 0,
  });
}

List<CampusModel> defaultCampusAreas() {

    return [
      CampusModel(
        name: "Classrooms",
        icon: "🏫",
        devices: [],
      ),
      CampusModel(
        name: "Computer / Science Labs",
        icon: "🧪",
        devices: [],
      ),
      CampusModel(
        name: "Staff Rooms",
        icon: "👨‍🏫",
        devices: [],
      ),
      CampusModel(
        name: "Admin / Office Block",
        icon: "🏢",
        devices: [],
      ),
      CampusModel(
        name: "Library",
        icon: "📚",
        devices: [],
      ),
      CampusModel(
        name: "Auditorium / Hall",
        icon: "🎭",
        devices: [],
      ),
      CampusModel(
        name: "Cafeteria / Canteen",
        icon: "🍽️",
        devices: [],
      ),
      CampusModel(
        name: "Hostel",
        icon: "🏨",
        devices: [],
      ),
      CampusModel(
        name: "Sports Ground / Court",
        icon: "🏟️",
        devices: [],
      ),
      CampusModel(
        name: "Parking / Entry Gates",
        icon: "🅿️",
        devices: [],
      ),
      CampusModel(
        name: "Security Cabin / NVR",
        icon: "🛡️",
        devices: [],
      ),
      CampusModel(
        name: "Corridors & Stairways",
        icon: "🚶",
        devices: [],
      ),

      // Additional Campus Infrastructure
      CampusModel(
        name: "Central NVR / VMS Room",
        icon: "🖥️",
        devices: [],
      ),
      CampusModel(
        name: "Campus Fibre Network (per block)",
        icon: "🌐",
        devices: [],
      ),
      CampusModel(
        name: "PA / Public Address System",
        icon: "📢",
        devices: [],
      ),
      CampusModel(
        name: "Biometric Attendance Points",
        icon: "🧬",
        devices: [],
      ),
      CampusModel(
        name: "Boom Barriers (Entry/Exit)",
        icon: "🚧",
        devices: [],
      ),
    ];
  }

