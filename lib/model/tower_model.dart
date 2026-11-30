import 'package:project_tracker/model/smart_devices.dart';

class TowerModel {
  String towerName;

  int floors;
  int flatsPerFloor;

  String bhkType;

  List<SmartDevices> devices;

  List<String> amenities;

  // Selected amenities
  List<String> selectedAmenities;

  TowerModel({
    required this.towerName,

    this.floors = 10,
    this.flatsPerFloor = 4,

    this.bhkType = "2 BHK",

    required this.devices,

    required this.amenities,

    List<String>? selectedAmenities,
  }) : selectedAmenities = selectedAmenities ?? [];

  int get billableFlats =>
      floors * flatsPerFloor;

  double get towerAmount {
    double total = 0;

    for (final device in devices) {
      if (device.selected) {
        total += device.total;
      }
    }

    return total;
  }
}