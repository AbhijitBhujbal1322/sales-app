import 'package:flutter/material.dart';
import '../../model/campus_infrastructure.dart';
import '../../model/campus_model.dart';
import '../../model/smart_devices.dart';
import '../../services/project_service.dart';

class SmartCampusWizardScreen extends StatefulWidget{
  final int projectTypeId;
  const SmartCampusWizardScreen({
    super.key,
    required this.projectTypeId,
  });
  @override
  State<SmartCampusWizardScreen> createState()=>_SmartCampusWizardScreenState ();
}

class _SmartCampusWizardScreenState extends State<SmartCampusWizardScreen> {

  int currentStep=0;
  final TextEditingController projectNameController =
  TextEditingController();

  final TextEditingController descriptionController =
  TextEditingController();

  final TextEditingController deadlineController =
  TextEditingController();

  List<dynamic> customers = [];
  int? sessionId;
  int? selectedCustomerId;

  List<CampusModel> campusAreas = [];

  List<CampusInfrastructure> infrastructures =
  defaultInfrastructure();


  @override
  void initState() {
    super.initState();


    campusAreas = defaultCampusAreas();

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
    allDevices = await ProjectService.getProducts();

    for (final area in campusAreas) {
      area.devices = allDevices.map((device) {
        return SmartDevices(
          id: device.id,
          name: device.name,
          brand: device.brand,
          category: device.category,
          subCategory: device.subCategory,
          modelNo: device.modelNo,
          price: device.price,
          unit: device.unit,
          specifications: device.specifications,
          imageUrl: device.imageUrl,
          quantity: 0,
        );
      }).toList();
    }

    setState(() {});
  }
  Future<void> saveProject() async {

    final projectData = {

      "customer_id": selectedCustomerId,

      "project_name": projectNameController.text,

      "project_type_id": widget.projectTypeId,

      "deadline": deadlineController.text,

      "description": descriptionController.text,

      "items_json": [
        ...campusAreas.expand((area) =>
            area.devices
                .where((device) => device.quantity > 0)
                .map((device) {
              return {
                "name": device.name,
                "quantity": device.quantity,
                "unit_price": device.price,
                "amount": device.price * device.quantity,
              };
            })),

        ...infrastructures
            .where((item) => item.quantity > 0)
            .map((item) {
          return {
            "name": item.name,
            "quantity": item.quantity,
            "unit_price": item.unitPrice,
            "amount": item.total,
          };
        }),
      ],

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


  void _onNext() {
    if (currentStep < 3) {
      setState(() {
        currentStep++;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Smart Campus Configurator",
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
        return _campusConfigurationStep();

      case 1:
        return _infrastructureStep();

      case 2:
        return _quotationStep();

      case 3:
        return _saveProjectStep();

      default:
        return const SizedBox();
    }
  }


  Widget _campusConfigurationStep() {
    return ListView.builder(
      itemCount: campusAreas.length,
      itemBuilder: (context, index) {
        final area = campusAreas[index];

        return Card(
          margin: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  area.icon,
                  style: const TextStyle(fontSize: 30),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        area.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        "No. of ${area.name}",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () {
                        if (area.count > 0) {
                          setState(() {
                            area.count--;
                          });
                        }
                      },
                    ),

                    Container(
                      width: 40,
                      alignment: Alignment.center,
                      child: Text(
                        area.count.toString(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.add_circle),
                      onPressed: () {
                        setState(() {
                          area.count++;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infrastructureStep() {
    return ListView(
      children: [

        const Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            "Campus Areas",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        ...campusAreas
            .where((area) => area.count > 0)
            .expand((area) => [

          Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            child: ListTile(
              leading: Text(
                area.icon,
                style: const TextStyle(fontSize: 28),
              ),
              title: Text(area.name),
              subtitle: Text("Count : ${area.count}"),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),

            child: Column(
              children: area.devices.map((device){

                return Card(
                  child: ListTile(

                    leading: Image.network(
                      "https://securisglobal.com/tracking/sales/${device.imageUrl}",
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),

                    title: Text(device.name),

                    subtitle: Text(
                      "${device.brand}\n${device.modelNo}",
                    ),

                    trailing: SizedBox(
                      width: 120,
                      child: Row(

                        children: [

                          IconButton(
                            icon: const Icon(Icons.remove),

                            onPressed: () {

                              if (device.quantity > 0) {

                                setState(() {
                                  device.quantity--;
                                });

                              }

                            },
                          ),

                          Text("${device.quantity}"),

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
                    ),

                  ),
                );

              }).toList(),
            ),
          ),

          const SizedBox(height: 20),

        ]),

      ],
    );
  }

  double get materialCost {
    double total = 0;
    for(final area in campusAreas){
      for(final device in area.devices){
        total += device.price * device.quantity;
      }
    }
    for(final item in infrastructures){

      total += item.total;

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
                  padding: const EdgeInsets.all(12),
                  color: Colors.grey.shade200,
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          "Description",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          "Total",
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),

                ...campusAreas
                    .where((area) => area.count > 0)
                    .map((area) {

                  double areaTotal = 0;

                  for (final device in area.devices) {
                    areaTotal += device.price * device.quantity;
                  }

                  int totalQty = 0;

                  for (final device in area.devices) {
                    totalQty += device.quantity;
                  }

                  return ListTile(
                    title: Text(area.name),
                    subtitle: Text(
                      "$totalQty Device(s) Selected",
                    ),
                    trailing: Text(
                      "₹${areaTotal.toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  );
                }),

                const Divider(),

                ...infrastructures
                    .where((item) => item.quantity > 0)
                    .map((item) {
                  return ListTile(
                    title: Text(item.name),
                    subtitle: Text(
                      "Qty ${item.quantity}",
                    ),
                    trailing: Text(
                      "₹${item.total.toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  );
                }),
              ],
            ),
          )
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
  @override
  void dispose() {
    projectNameController.dispose();
    descriptionController.dispose();
    deadlineController.dispose();
    super.dispose();
  }
}