import 'package:project_tracker/model/smart_devices.dart';

class VillaModel {

  int floors;
  int bedroomsPerFloor;
  int plotSize;

  List<SmartDevices> devices;


  List<String> selectedAmenities;
  List<String> amenities;
  VillaModel({
    this.floors = 2,
    this.bedroomsPerFloor = 2,
    this.plotSize = 200,
    required this.devices,
    required this.amenities,
    List<String>? selectedAmenities,
  }) : selectedAmenities = selectedAmenities ?? [];

  int get totalBedrooms => floors * bedroomsPerFloor;

  int get estimatedRooms {
    return totalBedrooms + 4; // Living + Kitchen + Dining + Utility
  }
  double get villaAmount {
    double total = 0;

    for (final device in devices) {
      if (device.selected) {
        total += device.total;
      }
    }

    return total;
  }
}