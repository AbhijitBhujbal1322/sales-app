import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project_tracker/model/smart_devices.dart';
import 'package:project_tracker/model/tower_model.dart';

import '../../core/app_config.dart';
import '../../model/villa_model.dart';
import '../../services/project_service.dart';

class  SmartVillaWizardScreen extends StatefulWidget{
  final int projectTypeId;
  const  SmartVillaWizardScreen({
    super.key,
    required this.projectTypeId,
  });
  @override
  _SmartVillaWizardScreenState createState()=>_SmartVillaWizardScreenState ();
}

class _SmartVillaWizardScreenState extends State< SmartVillaWizardScreen> {

  int currentStep=0;
  VillaModel villa = VillaModel(
    devices: [],
    amenities: [],
  );

  final TextEditingController projectNameController =
  TextEditingController();

  final TextEditingController descriptionController =
  TextEditingController();

  final TextEditingController deadlineController =
  TextEditingController();

  List<dynamic> customers = [];
  int? sessionId;
  int? selectedCustomerId;


  List<String> amenitiesList = [
    "Gym",
    "Club House",
    "Swimming Pool",
    "Parking",
    "Security",
  ];

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    fetchDevices();
  }

  Future<void> fetchCustomers() async {

    customers =await ProjectService.getCustomers();
    print("Customer fetch details :$customers");
    setState(() {});
  }



  List<SmartDevices> allDevices = [];
  Future<void> fetchDevices() async {

    allDevices =
    await ProjectService.getProducts();

    setState(() {});
  }



  Future<void> saveProject() async {

    final projectData = {

      "customer_id": selectedCustomerId,

      "project_name": projectNameController.text,

      "project_type_id": widget.projectTypeId,

      "deadline": deadlineController.text,

      "description": descriptionController.text,

      "items_json": {
        "floors": villa.floors,
        "bedrooms_per_floor": villa.bedroomsPerFloor,
        "plot_size": villa.plotSize,
        "estimated_rooms": villa.estimatedRooms,
        "amenities": villa.selectedAmenities,
        "devices": villa.devices
            .where((d) => d.selected)
            .map((d) => {
          "id": d.id,
          "name": d.name,
          "quantity": d.quantity,
          "price": d.price,
          "total": d.total,
        })
            .toList(),
      },

      "summary_json": {
        "material_cost": materialCost,
        "installation_cost": installationCost,
        "gst_amount": gstAmount,
        "grand_total": grandTotal,
      },
    };

    print("Sending Data:");
    print(projectData);

    bool success = await ProjectService.addProject(projectData);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Project Created Successfully"),
        ),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Project Creation Failed"),
        ),
      );
    }
  }

  void generateVilla() {
    final int floors = villa.floors;
    final int bedroomsPerFloor = villa.bedroomsPerFloor;
    final int plotSize = villa.plotSize;
    final List<String> selectedAmenities =
    List.from(villa.selectedAmenities);

    villa = VillaModel(
      floors: floors,
      bedroomsPerFloor: bedroomsPerFloor,
      plotSize: plotSize,
      selectedAmenities: selectedAmenities,
      devices: allDevices.map((device) {
        return SmartDevices(
          id: device.id,
          category: device.category,
          subCategory: device.subCategory,
          brand: device.brand,
          name: device.name,
          modelNo: device.modelNo,
          price: device.price,
          unit: device.unit,
          imageUrl: device.imageUrl,
          specifications: Map<String, dynamic>.from(
            device.specifications,
          ),
          quantity: 1,
        );
      }).toList(),
      amenities: List.from(amenitiesList),
    );
  }

  void _onNext() {
    if (currentStep == 0) {
      generateVilla();
    }

    if (currentStep < 3) {
      setState(() {
        currentStep++;
      });
    }
  }
  double get totalQuotationAmount => villa.villaAmount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Smart Villa Configurator",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Expanded(
              child: _buildBody(),
            ),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  if (currentStep == 3) {
                    saveProject();   // 🔥 final step action
                  } else {
                    _onNext();       // 🔁 normal flow
                  }
                },
                child: Text(
                  currentStep == 3 ? "Save Project" : "Continue",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildBody() {
    switch (currentStep) {
      case 0:
        return _villaConfigurationStep();

      case 1:
        return _villaDevicesStep();

      case 2:
        return _quotationStep();

      case 3:
        return _saveProjectStep();

      default:
        return const SizedBox();
    }
  }
  Widget _villaConfigurationStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Configure Smart Villa",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            "Set the villa layout, premium rooms and choose smart devices per area.\n"
                "All quantities auto-calculate based on floor count and room selection.",
          ),

          const SizedBox(height: 30),

          const Text(
            "No. of Floors *",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: () {
                  if (villa.floors > 1) {
                    setState(() {
                      villa.floors--;
                    });
                  }
                },
              ),
              Text(
                villa.floors.toString(),
                style: const TextStyle(fontSize: 20),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  setState(() {
                    villa.floors++;
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            "Bedrooms / Floor *",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: () {
                  if (villa.bedroomsPerFloor > 1) {
                    setState(() {
                      villa.bedroomsPerFloor--;
                    });
                  }
                },
              ),
              Text(
                villa.bedroomsPerFloor.toString(),
                style: const TextStyle(fontSize: 20),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  setState(() {
                    villa.bedroomsPerFloor++;
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 20),

          TextFormField(
            initialValue: villa.plotSize.toString(),
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Plot Size (sq. yd.)",
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                villa.plotSize = int.tryParse(value) ?? 0;
              });
            },
          ),

          const SizedBox(height: 20),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Est. Rooms (auto)",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  villa.estimatedRooms.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // ✅ ADDED SECTION (Premium Spaces & Amenities)
          const Text(
            "Premium Spaces & Amenities",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: villa.amenities.map((amenity) {
              final isSelected = villa.selectedAmenities.contains(amenity);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      villa.selectedAmenities.remove(amenity);
                    } else {
                      villa.selectedAmenities.add(amenity);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.green : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Text(
                    amenity,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
  Widget _amenityChip(String text) {
    final isSelected = villa.selectedAmenities.contains(text);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            villa.selectedAmenities.remove(text);
          } else {
            villa.selectedAmenities.add(text);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green : Colors.green.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.green),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _villaDevicesStep() {
    return SingleChildScrollView(
      child: Column(
        children: [

          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Smart Devices",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          ...villa.devices.map((device) {

            return Card(
              child: Column(
                children: [

                  ListTile(
                    leading: Image.network(
                      "https://securisglobal.com/tracking/sales/${device.imageUrl}",
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),

                    title: Text(device.name),

                    subtitle: Text(
                      "${device.brand} | ${device.modelNo}",
                    ),

                    trailing: Checkbox(
                      value: device.selected,
                      onChanged: (value) {
                        setState(() {
                          device.selected = value ?? false;
                        });
                      },
                    ),

                    onTap: () {
                      print("Tapped ${device.name}");
                      _showDeviceDetails(device);
                    },
                  ),

                  if (device.selected)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            if (device.quantity > 1) {
                              setState(() {
                                device.quantity--;
                              });
                            }
                          },
                        ),

                        Text(device.quantity.toString()),

                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            setState(() {
                              device.quantity++;
                            });
                          },
                        ),
                      ],
                    ),
                ],
              ),
            );
          }).toList(),

          const SizedBox(height: 20),

          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Amenities",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          ...villa.amenities.map((amenity) {

            return CheckboxListTile(
              title: Text(amenity),
              value: villa.selectedAmenities.contains(amenity),

              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    if (!villa.selectedAmenities.contains(amenity)) {
                      villa.selectedAmenities.add(amenity);
                    }
                  } else {
                    villa.selectedAmenities.remove(amenity);
                  }
                });
              },
            );

          }).toList(),
        ],
      ),
    );
  }

  double get materialCost => villa.villaAmount;

  double get installationCost =>
      materialCost * 0.15;

  double get gstAmount =>
      (materialCost + installationCost) * 0.18;

  double get grandTotal =>
      materialCost +
          installationCost +
          gstAmount;

  Widget _quotationStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          const Text(
            "Project Quotation Summary",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [

              Expanded(
                child: _summaryCard(
                  "Material Cost",
                  "₹${materialCost.toStringAsFixed(0)}",
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _summaryCard(
                  "Installation (15%)",
                  "₹${installationCost.toStringAsFixed(0)}",
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [

              Expanded(
                child: _summaryCard(
                  "GST (18%)",
                  "₹${gstAmount.toStringAsFixed(0)}",
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Container(
                  padding:
                  const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [

                      const Text(
                        "GRAND TOTAL",
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "₹${grandTotal.toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Card(
            child: Column(
              children: [

                Container(
                  padding:
                  const EdgeInsets.all(12),
                  color: Colors.grey.shade200,
                  child: const Row(
                    children: [

                      Expanded(
                        flex: 3,
                        child: Text(
                          "Description",
                          style: TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "Qty",
                          textAlign:
                          TextAlign.center,
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "Unit ₹",
                          textAlign:
                          TextAlign.center,
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "Total ₹",
                          textAlign:
                          TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),

                ...villa.devices
                    .where((device) => device.selected)
                    .map((device) {
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(device.name),
                        ),
                        Expanded(
                          child: Text(
                            device.quantity.toString(),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            "₹${device.price.toStringAsFixed(0)}",
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            "₹${device.total.toStringAsFixed(0)}",
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),

                if (villa.selectedAmenities.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Amenities",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        Text(villa.selectedAmenities.join(", ")),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
      String title,
      String value,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius:
        BorderRadius.circular(12),
      ),
      child: Column(
        children: [

          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight:
              FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  Widget _saveProjectStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          const Text(
            "Project Details",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          TextFormField(
            controller: projectNameController,
            decoration: const InputDecoration(
              labelText: "Project Name",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          DropdownButtonFormField<int>(
            value: selectedCustomerId,
            decoration: const InputDecoration(
              labelText: "Customer",
              border: OutlineInputBorder(),
            ),
            items: customers.map((customer) {

              return DropdownMenuItem<int>(
                value: customer['id'],
                child: Text(
                  customer['company_name'] ??
                      customer['name'],
                ),
              );

            }).toList(),
            onChanged: (value) {

              setState(() {
                selectedCustomerId = value;
              });

            },
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: deadlineController,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: "Expected Deadline",
              border: OutlineInputBorder(),
              suffixIcon:
              Icon(Icons.calendar_month),
            ),
            onTap: () async {

              final date =
              await showDatePicker(
                context: context,
                firstDate: DateTime.now(),
                lastDate: DateTime(2035),
              );

              if (date != null) {
                deadlineController.text =
                "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
              }
            },
          ),

          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding:
            const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius:
              BorderRadius.circular(10),
              border: Border.all(
                color: Colors.green,
              ),
            ),
            child: Text(
              "Grand Total : ₹${grandTotal.toStringAsFixed(0)}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight:
                FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller:
            descriptionController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText:
              "Description / Notes",
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeviceDetails(SmartDevices device) {

    print("========== DEVICE DETAILS ==========");
    print("ID            : ${device.id}");
    print("Name          : ${device.name}");
    print("Brand         : ${device.brand}");
    print("Model         : ${device.modelNo}");
    print("Category      : ${device.category}");
    print("Price         : ${device.price}");
    print("Image URL     : ${device.imageUrl}");
    print("Specifications: ${device.specifications}");
    print("Spec Type     : ${device.specifications.runtimeType}");
    print("====================================");

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(device.name),

          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [

                Text("Brand : ${device.brand}"),

                const SizedBox(height: 10),

                if (device.imageUrl.isNotEmpty)
                  // Image.network(
                  //   "https://securisglobal.com/tracking/sales/${device.imageUrl}",
                  //   height: 180,
                  //   width: double.infinity,
                  //   fit: BoxFit.contain,
                  //
                  //   loadingBuilder: (
                  //       context,
                  //       child,
                  //       loadingProgress,
                  //       ) {
                  //     if (loadingProgress == null) {
                  //       print("✅ Image Loaded Successfully");
                  //       return child;
                  //     }
                  //
                  //     return const SizedBox(
                  //       height: 180,
                  //       child: Center(
                  //         child: CircularProgressIndicator(),
                  //       ),
                  //     );
                  //   },
                  //
                  //   errorBuilder: (context, error, stackTrace) {
                  //     print("❌ Image Error : $error");
                  //     print(stackTrace);
                  //
                  //     return const SizedBox(
                  //       height: 180,
                  //       child: Center(
                  //         child: Icon(
                  //           Icons.image_not_supported,
                  //           size: 80,
                  //         ),
                  //       ),
                  //     );
                  //   },
                  // )
                // else
                //   const SizedBox(
                //     height: 180,
                //     child: Center(
                //       child: Icon(
                //         Icons.image_not_supported,
                //         size: 80,
                //       ),
                //     ),
                //   ),

                const SizedBox(height: 15),

                Text("Model : ${device.modelNo}"),

                Text("Category : ${device.category}"),

                Text("Price : ₹${device.price}"),

                const SizedBox(height: 20),

                const Text(
                  "Specifications",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 10),

                if (device.specifications.isEmpty)
                  const Text("No Specifications Available")
                else
                  ...device.specifications.entries.map(
                        (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text("${entry.key} : ${entry.value}"),
                    ),
                  ),
              ],
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    projectNameController.dispose();
    descriptionController.dispose();
    deadlineController.dispose();
    super.dispose();
  }
}