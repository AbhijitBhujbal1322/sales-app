import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project_tracker/model/smart_devices.dart';
import 'package:project_tracker/model/tower_model.dart';

import '../../core/app_config.dart';
import '../../services/project_service.dart';

class SmartApartmentWizardScreen extends StatefulWidget{
  final int projectTypeId;
    const SmartApartmentWizardScreen({
      super.key,
      required this.projectTypeId,
    });
    @override
  State<SmartApartmentWizardScreen> createState()=>_SmartApartmentWizardScreenState ();
}

class _SmartApartmentWizardScreenState extends State<SmartApartmentWizardScreen> {

  int currentStep=0;
  int towerCount=1;
  List<TowerModel> towers=[];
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

      "items_json": towers.map((tower) {
        return {

          "tower_name": tower.towerName,

          "floors": tower.floors,

          "flats_per_floor":
          tower.flatsPerFloor,

          "bhk_type": tower.bhkType,

          "billable_flats":
          tower.billableFlats,

          "amount": tower.towerAmount,

          "amenities":
          tower.selectedAmenities,

          "devices": tower.devices
              .where((d) => d.selected)
              .map((d) => {

            "id": d.id,

            "name": d.name,

            "quantity":
            d.quantity,

            "price":
            d.price,

            "total":
            d.total,
          })
              .toList(),
        };
      }).toList(),

      "summary_json": {
        "material_cost": materialCost,
        "installation_cost": installationCost,
        "gst_amount": gstAmount,
        "grand_total": grandTotal,
      },
    };

    print("Sending Data:");
    print(projectData);

    bool success =
    await ProjectService.addProject(projectData);

    if (success) {

      if (success) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Project Created Successfully"),
          ),
        );

        // Return success to previous screen
        Navigator.pop(context, true);
      }

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Project Creation Failed"),
        ),
      );

    }
  }

  void generateTowers() {
    towers.clear();

    for (int i = 0; i < towerCount; i++) {
      towers.add(
        TowerModel(
          towerName: "Tower ${String.fromCharCode(65 + i)}",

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
          selectedAmenities: [],
        ),
      );
    }
  }

  void _onNext() {
    if (currentStep == 0) {
      generateTowers();
    }

    if (currentStep < 3) {
      setState(() {
        currentStep++;
      });
    }
  }
  double get totalQuotationAmount {
    double total = 0;

    for (final tower in towers) {
      total += tower.towerAmount;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Smart Apartment Configurator",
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
        return _towerCountStep();

      case 1:
        return _towerConfigurationStep();

      case 2:
        return _quotationStep();

      case 3:
        return _saveProjectStep();

      default:
        return const SizedBox();
    }
  }
  Widget _towerCountStep() {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [

        const Text(
          "Number Of  towers?",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        Row(
          children: [

            IconButton(
              onPressed: () {

                if (towerCount > 1) {
                  setState(() {
                    towerCount--;
                  });
                }
              },
              icon: const Icon(Icons.remove),
            ),

            Text(
              towerCount.toString(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            IconButton(
              onPressed: () {
                setState(() {
                  towerCount++;
                });
              },
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  Widget _towerConfigurationStep() {
    return ListView.builder(
      itemCount: towers.length,
      itemBuilder: (context, index) {
        final tower = towers[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Text(tower.towerName),
            subtitle: Text(
              "${tower.floors} floors • "
                  "${tower.flatsPerFloor} flats/floor • "
                  "${tower.bhkType}",
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      initialValue: tower.towerName,
                      decoration: const InputDecoration(
                        labelText: "Tower Name",
                      ),
                      onChanged: (value) {
                        tower.towerName = value;
                        setState(() {});
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: tower.floors.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Floors",
                      ),
                      onChanged: (value) {
                        tower.floors = int.tryParse(value) ?? 0;
                        Text("Billable Flats : ${tower.billableFlats}");
                        setState(() {});
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: tower.flatsPerFloor.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Flats / Floor",
                      ),
                      onChanged: (value) {
                        tower.flatsPerFloor = int.tryParse(value) ?? 0;
                        Text("Billable Flats : ${tower.billableFlats}");
                        setState(() {});
                      },
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      value: tower.bhkType,
                      items: const [
                        DropdownMenuItem(
                          value: "1 BHK",
                          child: Text("1 BHK"),
                        ),
                        DropdownMenuItem(
                          value: "2 BHK",
                          child: Text("2 BHK"),
                        ),
                        DropdownMenuItem(
                          value: "3 BHK",
                          child: Text("3 BHK"),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          tower.bhkType = value!;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        "Billable Flats : ${tower.billableFlats}",
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Smart Devices"),
                    ),

                    ...tower.devices.map((device) {

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          vertical: 5,
                        ),

                        child: Column(
                          children: [

                            ListTile(
                              leading: Image.network(
                                "https://securisglobal.com/tracking/sales/${device.imageUrl}",
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.image);
                                },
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
                                _showDeviceDetails(device);
                              },
                            ),

                            if (device.selected)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 10,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [

                                    IconButton(
                                      onPressed: () {
                                        if (device.quantity > 1) {
                                          setState(() {
                                            device.quantity--;
                                          });
                                        }
                                      },
                                      icon: const Icon(Icons.remove),
                                    ),

                                    Text(
                                      device.quantity.toString(),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          device.quantity++;
                                        });
                                      },
                                      icon: const Icon(Icons.add),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),

                    const SizedBox(height: 20),
                    const Text("Amenities"),

                    ...tower.amenities.map((amenity) {

                      bool selected =
                      tower.selectedAmenities.contains(
                        amenity,
                      );

                      return CheckboxListTile(
                        title: Text(amenity),

                        value: selected,

                        onChanged: (value) {

                          setState(() {

                            if (value == true) {
                              if (!tower.selectedAmenities.contains(amenity)) {
                                tower.selectedAmenities.add(amenity);
                              }
                            } else {
                              tower.selectedAmenities.remove(amenity);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  double get materialCost {
    double total = 0;

    for (final tower in towers) {
      total += tower.towerAmount;
    }

    return total;
  }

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

                ...towers.map(
                      (tower) {

                    return Column(
                      children: [

                        Container(
                          width:
                          double.infinity,
                          padding:
                          const EdgeInsets.all(
                              12),
                          color:
                          Colors.grey.shade100,
                          child: Text(
                            tower.towerName,
                            style:
                            const TextStyle(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),
                        if (tower.selectedAmenities.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [

                                const Text(
                                  "Amenities",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  tower.selectedAmenities.join(", "),
                                ),
                              ],
                            ),
                          ),

                        ...tower.devices
                            .where(
                              (d) =>
                          d.selected,
                        )
                            .map(
                              (device) {

                            return Padding(
                              padding:
                              const EdgeInsets
                                  .all(12),
                              child: Row(
                                children: [

                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      device.name,
                                    ),
                                  ),

                                  Expanded(
                                    child: Text(
                                      device.quantity
                                          .toString(),
                                      textAlign:
                                      TextAlign
                                          .center,
                                    ),
                                  ),

                                  Expanded(
                                    child: Text(
                                      "₹${device.price.toStringAsFixed(0)}",
                                      textAlign:
                                      TextAlign
                                          .center,
                                    ),
                                  ),

                                  Expanded(
                                    child: Text(
                                      "₹${device.total.toStringAsFixed(0)}",
                                      textAlign:
                                      TextAlign
                                          .end,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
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

  void _showDeviceDetails(
      SmartDevices device,
      ) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(device.name),

          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [

                Text("Brand : ${device.brand}"),

                Text(
                  "Model : ${device.modelNo}",
                ),

                Text(
                  "Category : ${device.category}",
                ),

                Text(
                  "Price : ₹${device.price}",
                ),

                const SizedBox(height: 15),

                const Text(
                  "Specifications",
                  style: TextStyle(
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                ...device.specifications.entries.map(
                      (entry) {
                    return Padding(
                      padding:
                      const EdgeInsets.only(
                        bottom: 4,
                      ),
                      child: Text(
                        "${entry.key} : ${entry.value}",
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}