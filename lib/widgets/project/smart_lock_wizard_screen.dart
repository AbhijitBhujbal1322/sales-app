import 'package:flutter/material.dart';
import '../../model/smart_devices.dart';
import '../../model/smart_lock_model.dart';
import '../../services/project_service.dart';

class SmartLockWizardScreen extends StatefulWidget{
  final int projectTypeId;
  const SmartLockWizardScreen({
    super.key,
    required this.projectTypeId,
  });
  @override
  State<SmartLockWizardScreen> createState()=>_SmartLockWizardScreenState ();
}

class _SmartLockWizardScreenState extends State<SmartLockWizardScreen> {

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
  List<SmartLockModel> allLocks = []; // ✅ REQUIRED
  String selectedCategory = "All Categories";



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
  final List<String> categories = [
    "All Categories",
    "Video Smart Lock",
    "Fingerprint Lock",
    "RFID Lock",
    "Face Recognition Lock",
    "WiFi Lock",
    "Hotel Lock",
  ];


  List<SmartDevices> allDevices = [];
  Future<void> fetchDevices() async {
    allDevices = await ProjectService.getProducts();

    allLocks = allDevices.map((device) {
      return SmartLockModel(
        name: device.name,
        brand: device.brand,
        category: device.category,
        specification: device.specifications.toString(),
        price: device.price,
        imageUrl: device.imageUrl,
      );
    }).toList();
    for (final device in allDevices) {
      print("Name: ${device.name}");
      print("Image: ${device.imageUrl}");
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

      "items_json": allLocks
          .where((lock) => lock.selected)
          .map((lock) {
        return {
          "brand": lock.brand,
          "name": lock.name,
          "category": lock.category,
          "quantity": lock.quantity,
          "unit_price": lock.price,
          "amount": lock.total,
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
    if (currentStep < 2) {
      setState(() {
        currentStep++;
      });
    }
  }

  void _showLockDetails(
      SmartLockModel lock,
      ) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(lock.name),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [

              Text(
                "Brand : ${lock.brand}",
              ),

              const SizedBox(height: 10),

              Text(
                "Category : ${lock.category}",
              ),

              const SizedBox(height: 10),

              Text(
                "Specification : ${lock.specification}",
              ),

              const SizedBox(height: 10),

              Text(
                "Price : ₹${lock.price}",
              ),
            ],
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Smart Lock Configurator",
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
                  if (currentStep == 2) {
                    saveProject();   // 🔥 final step action
                  } else {
                    _onNext();       // 🔁 normal flow
                  }
                },
                child: Text(
                  currentStep == 2 ? "Save Project" : "Continue",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildBody() {
    switch(currentStep){
      case 0:
        return _lockSelectionStep();

      case 1:
        return _quotationStep();

      case 2:
        return _saveProjectStep();

      default:
        return const SizedBox();
    }
  }


  Widget _lockSelectionStep() {

    final filteredLocks = selectedCategory == "All Categories"
        ? allLocks
        : allLocks.where(
          (e) => e.category == selectedCategory,
    ).toList();

    return Column(
      children: [

        DropdownButtonFormField<String>(
          value: selectedCategory,
          decoration: const InputDecoration(
            labelText: "Lock Category",
          ),
          items: categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedCategory = value!;
            });
          },
        ),

        const SizedBox(height: 15),

        Expanded(
          child: ListView.builder(
            itemCount: filteredLocks.length,
            itemBuilder: (context, index) {

              final lock = filteredLocks[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  vertical: 5,
                ),

                child: Column(
                  children: [

                    ListTile(

                      leading: Image.network(
                        "https://securisglobal.com/tracking/sales/${lock.imageUrl}",
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.image);
                        },
                      ),
                      title: Text(lock.name),

                      subtitle: Text(
                        "${lock.brand} | ${lock.category}",
                      ),

                      trailing: Checkbox(
                        value: lock.selected,
                        onChanged: (value) {
                          setState(() {
                            lock.selected = value ?? false;

                            if (!lock.selected) {
                              lock.quantity = 1;
                            }
                          });
                        },
                      ),

                      onTap: () {
                        _showLockDetails(lock);
                      },
                    ),

                    if (lock.selected)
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
                                if (lock.quantity > 1) {
                                  setState(() {
                                    lock.quantity--;
                                  });
                                }
                              },
                              icon: const Icon(Icons.remove),
                            ),

                            Text(
                              lock.quantity.toString(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                setState(() {
                                  lock.quantity++;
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
            },
          ),
        ),
      ],
    );
  }

  double get materialCost {

    double total = 0;

    for(final lock in allLocks){
      total += lock.total;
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

                ...allLocks
                    .where((lock) => lock.selected)
                    .map((lock) {

                  return ListTile(
                    title: Text(lock.name),

                    subtitle: Text(
                      "${lock.brand} • Qty ${lock.quantity}",
                    ),

                    trailing: Text(
                      "₹${lock.total.toStringAsFixed(0)}",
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