import 'package:flutter/material.dart';
import '../../model/custom_project_item.dart';
import '../../services/project_service.dart';

class CustomProjectWizardScreen extends StatefulWidget {
  final int projectTypeId;

  const CustomProjectWizardScreen({
    super.key,
    required this.projectTypeId,
  });

  @override
  State<CustomProjectWizardScreen> createState() =>
      _CustomProjectWizardScreenState();
}
class _CustomProjectWizardScreenState
    extends State<CustomProjectWizardScreen> {

  int currentStep = 0;

  List<CustomProjectItem> items = [
    CustomProjectItem(),
  ];

  final TextEditingController installationController =
  TextEditingController(text: "15");
  final TextEditingController projectNameController =
  TextEditingController();

  final TextEditingController descriptionController =
  TextEditingController();

  final TextEditingController deadlineController =
  TextEditingController();

  List<dynamic> customers = [];

  int? selectedCustomerId;
  double get materialCost {
    return items.fold(
      0,
          (sum, item) => sum + item.total,
    );
  }
  Future<void> saveProject() async {

    final projectData = {

      "customer_id": selectedCustomerId,

      "project_name": projectNameController.text,

      "project_type_id": widget.projectTypeId,

      "deadline": deadlineController.text,

      "description": descriptionController.text,

      "items_json": items.map((item) {

        return {
          "item_name": item.itemName,
          "category": item.category,
          "quantity": item.quantity,
          "unit_price": item.unitPrice,
          "total": item.total,
        };

      }).toList(),

      "summary_json": {
        "material_cost": materialCost,
        "installation_cost": installationCost,
        "gst_amount": gstAmount,
        "grand_total": grandTotal,
      },
    };

    print(projectData);

    bool success =
    await ProjectService.addProject(
        projectData);

    if (success) {

      Navigator.pop(context, true);

    } else {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Project Creation Failed",
          ),
        ),
      );
    }
  }
  double get installationCost {
    double installation =
        double.tryParse(
          installationController.text,
        ) ??
            0;

    return materialCost * installation / 100;
  }

  double get gstAmount {
    return (materialCost + installationCost) * 0.18;
  }

  double get grandTotal {
    return materialCost +
        installationCost +
        gstAmount;
  }
  Future<void> fetchCustomers() async {
    customers = await ProjectService.getCustomers();
    setState(() {});
  }
  @override
  void initState() {
    super.initState();
    fetchCustomers();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Custom Project Configurator",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            Expanded(
              child: _buildBody(),
            ),

            ElevatedButton(
              onPressed: () async {

                if (currentStep == 2) {

                  if (projectNameController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please enter project name"),
                      ),
                    );
                    return;
                  }

                  if (selectedCustomerId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please select customer"),
                      ),
                    );
                    return;
                  }

                  await saveProject();

                } else {

                  setState(() {
                    currentStep++;
                  });
                }
              },
              child: Text(
                currentStep == 2
                    ? "Save"
                    : "Next",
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
        return _itemsStep();

      case 1:
        return _quotationStep();

      case 2:
        return _saveStep();

      default:
        return const SizedBox();
    }
  }
  Widget _itemsStep() {
    return SingleChildScrollView(
      child: Column(
        children: [

          ...items.asMap().entries.map((entry) {

            int index = entry.key;
            CustomProjectItem item =
                entry.value;

            return Card(
              margin: const EdgeInsets.only(
                bottom: 15,
              ),

              child: Padding(
                padding:
                const EdgeInsets.all(12),

                child: Column(
                  children: [

                    TextFormField(
                      initialValue:
                      item.itemName,

                      decoration:
                      const InputDecoration(
                        labelText:
                        "Item Name",
                      ),

                      onChanged: (value) {
                        item.itemName =
                            value;
                      },
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    DropdownButtonFormField(
                      value: item.category,

                      items: const [

                        DropdownMenuItem(
                          value:
                          "Smart Lock",
                          child: Text(
                            "Smart Lock",
                          ),
                        ),

                        DropdownMenuItem(
                          value:
                          "CCTV",
                          child: Text(
                            "CCTV",
                          ),
                        ),

                        DropdownMenuItem(
                          value:
                          "Access Control",
                          child: Text(
                            "Access Control",
                          ),
                        ),
                      ],

                      onChanged: (value) {
                        setState(() {
                          item.category =
                          value!;
                        });
                      },
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    TextFormField(
                      initialValue:
                      item.quantity
                          .toString(),

                      keyboardType:
                      TextInputType
                          .number,

                      decoration:
                      const InputDecoration(
                        labelText:
                        "Qty",
                      ),

                      onChanged: (value) {
                        item.quantity =
                            int.tryParse(
                              value,
                            ) ??
                                1;

                        setState(() {});
                      },
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    TextFormField(
                      initialValue:
                      item.unitPrice
                          .toString(),

                      keyboardType:
                      TextInputType
                          .number,

                      decoration:
                      const InputDecoration(
                        labelText:
                        "Unit Price",
                      ),

                      onChanged: (value) {

                        item.unitPrice =
                            double.tryParse(
                              value,
                            ) ??
                                0;

                        setState(() {});
                      },
                    ),

                    Align(
                      alignment:
                      Alignment.centerRight,

                      child: IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color:
                          Colors.red,
                        ),

                        onPressed: () {

                          setState(() {
                            items.removeAt(
                              index,
                            );
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          ElevatedButton(
            onPressed: () {

              setState(() {
                items.add(
                  CustomProjectItem(),
                );
              });
            },

            child:
            const Text("+ Add Item"),
          ),

          const SizedBox(
            height: 20,
          ),

          TextFormField(
            controller:
            installationController,

            decoration:
            const InputDecoration(
              labelText:
              "Installation %",
            ),

            keyboardType:
            TextInputType.number,

            onChanged: (_) {
              setState(() {});
            },
          ),
        ],
      ),
    );
  }
  Widget _quotationStep() {

    return SingleChildScrollView(
      child: Column(
        children: [

          _summaryCard(
            "Material Cost",
            "₹${materialCost.toStringAsFixed(0)}",
          ),

          _summaryCard(
            "Installation",
            "₹${installationCost.toStringAsFixed(0)}",
          ),

          _summaryCard(
            "GST",
            "₹${gstAmount.toStringAsFixed(0)}",
          ),

          _summaryCard(
            "Grand Total",
            "₹${grandTotal.toStringAsFixed(0)}",
          ),

          const SizedBox(height: 20),

          ...items.map((item) {

            return ListTile(
              title: Text(item.itemName),
              subtitle: Text(item.category),
              trailing: Text(
                "₹${item.total.toStringAsFixed(0)}",
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _summaryCard(
      String title,
      String value,
      ) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),
    );
  }
  Widget _saveStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                      customer['name'] ??
                      'Unknown Customer',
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
              suffixIcon: Icon(
                Icons.calendar_month,
              ),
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.green,
              ),
            ),

            child: Text(
              "Grand Total : ₹${grandTotal.toStringAsFixed(0)}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: descriptionController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: "Description / Notes",
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
  @override
  void dispose() {
    installationController.dispose();
    projectNameController.dispose();
    descriptionController.dispose();
    deadlineController.dispose();
    super.dispose();
  }
}  