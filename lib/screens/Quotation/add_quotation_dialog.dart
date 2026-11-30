import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:project_tracker/core/app_config.dart';

import '../../utils/app_colors.dart';

class AddQuotationScreen extends StatefulWidget {
  const AddQuotationScreen({super.key});

  @override
  State<AddQuotationScreen> createState() =>
      _AddQuotationScreenState();
}

class _AddQuotationScreenState
    extends State<AddQuotationScreen> {

  final formKey = GlobalKey<FormState>();

  bool loading = false;

  final quotationNoController =
  TextEditingController();

  final templateController =
  TextEditingController();

  final amountController =
  TextEditingController();

  String? selectedCustomer;
  String? selectedProject;

  String selectedStatus = "Draft";

  String quotationDate = "";
  String validUntil = "";

  List customers = [];
  List projects = [];

  @override
  void initState() {
    super.initState();

    loadCustomers();
    loadProjects();
  }

  Future<void> loadCustomers() async {
    try {
      final response = await http.get(
        Uri.parse(AppConfig.getCustomers),
      );

      if (response.statusCode == 200) {
        setState(() {
          customers =
              jsonDecode(response.body);
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> loadProjects() async {
    try {
      final response = await http.get(
        Uri.parse(AppConfig.getProjects),
      );

      if (response.statusCode == 200) {

        final data =
        jsonDecode(response.body);

        List allProjects = [];

        final sections =
        data["data"];

        sections.forEach((key, value) {

          if (value["projects"] != null) {
            allProjects.addAll(
              value["projects"],
            );
          }
        });

        setState(() {
          projects = allProjects;
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> selectQuotationDate() async {

    DateTime? date =
    await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate:
      DateTime(2024),
      lastDate:
      DateTime(2100),
    );

    if (date != null) {
      setState(() {
        quotationDate =
            date
                .toIso8601String()
                .split("T")
                .first;
      });
    }
  }

  Future<void> selectValidUntil() async {

    DateTime? date =
    await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate:
      DateTime(2024),
      lastDate:
      DateTime(2100),
    );

    if (date != null) {
      setState(() {
        validUntil =
            date
                .toIso8601String()
                .split("T")
                .first;
      });
    }
  }

  Future<void> saveQuotation() async {

    if (!formKey.currentState!
        .validate()) {
      return;
    }

    if (selectedCustomer == null) {
      showMessage(
          "Select Customer");
      return;
    }

    if (selectedProject == null) {
      showMessage(
          "Select Project");
      return;
    }

    if (quotationDate.isEmpty) {
      showMessage(
          "Select Quotation Date");
      return;
    }

    if (validUntil.isEmpty) {
      showMessage(
          "Select Valid Until Date");
      return;
    }

    setState(() {
      loading = true;
    });

    try {

      final response =
      await http.post(
        Uri.parse(
          // AppConfig.addQuotations,""
          ""
        ),
        body: {
          "action":
          "add_quotation",
          "quotation_no":
          quotationNoController
              .text,
          "template_name":
          templateController
              .text,
          "customer_id":
          selectedCustomer!,
          "project_id":
          selectedProject!,
          "total_amount":
          amountController
              .text,
          "quotation_date":
          quotationDate,
          "valid_until":
          validUntil,
          "status":
          selectedStatus,
        },
      );

      final data =
      jsonDecode(
          response.body);

      if (data["success"] ==
          true) {

        if (mounted) {

          ScaffoldMessenger.of(
              context)
              .showSnackBar(
            SnackBar(
              content: Text(
                data["message"] ??
                    "Quotation Created",
              ),
            ),
          );

          Navigator.pop(
              context, true);
        }
      } else {

        showMessage(
          data["message"] ??
              "Failed",
        );
      }

    } catch (e) {

      showMessage(
          e.toString());
    }

    setState(() {
      loading = false;
    });
  }

  void showMessage(
      String message) {

    ScaffoldMessenger.of(
        context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Widget textField({
    required String hint,
    required TextEditingController
    controller,
    TextInputType?
    keyboardType,
  }) {
    return Padding(
      padding:
      const EdgeInsets.only(
          bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType:
        keyboardType,
        validator: (value) {
          if (value == null ||
              value
                  .trim()
                  .isEmpty) {
            return "Required";
          }
          return null;
        },
        decoration:
        InputDecoration(
          hintText: hint,
          border:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(
                12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(
      BuildContext context) {

    return Scaffold(

      backgroundColor:
      AppColors.background(
          context),

      appBar: AppBar(
        title:
        const Text(
            "Add Quotation"),
      ),

      body: loading

          ? const Center(
        child:
        CircularProgressIndicator(),
      )

          : Form(
        key: formKey,

        child:
        SingleChildScrollView(

          padding:
          const EdgeInsets.all(
              20),

          child: Column(

            children: [

              textField(
                hint:
                "Quotation Number",
                controller:
                quotationNoController,
              ),

              textField(
                hint:
                "Template Name",
                controller:
                templateController,
              ),

              textField(
                hint:
                "Total Amount",
                controller:
                amountController,
                keyboardType:
                TextInputType
                    .number,
              ),

              DropdownButtonFormField<
                  String>(

                value:
                selectedCustomer,

                decoration:
                const InputDecoration(
                  labelText:
                  "Customer",
                  border:
                  OutlineInputBorder(),
                ),

                items: customers
                    .map<
                    DropdownMenuItem<
                        String>>(
                        (customer) {

                      return DropdownMenuItem<
                          String>(
                        value:
                        customer["id"]
                            .toString(),

                        child:
                        Text(
                          customer[
                          "company_name"],
                        ),
                      );
                    }).toList(),

                onChanged:
                    (value) {
                  setState(() {
                    selectedCustomer =
                        value;
                  });
                },
              ),

              const SizedBox(
                  height: 16),

              DropdownButtonFormField<
                  String>(

                value:
                selectedProject,

                decoration:
                const InputDecoration(
                  labelText:
                  "Project",
                  border:
                  OutlineInputBorder(),
                ),

                items: projects
                    .map<
                    DropdownMenuItem<
                        String>>(
                        (project) {

                      return DropdownMenuItem<
                          String>(
                        value:
                        project["id"]
                            .toString(),

                        child:
                        Text(
                          project[
                          "name"],
                        ),
                      );
                    }).toList(),

                onChanged:
                    (value) {
                  setState(() {
                    selectedProject =
                        value;
                  });
                },
              ),

              const SizedBox(
                  height: 16),

              DropdownButtonFormField<
                  String>(

                value:
                selectedStatus,

                decoration:
                const InputDecoration(
                  labelText:
                  "Status",
                  border:
                  OutlineInputBorder(),
                ),

                items: const [

                  DropdownMenuItem(
                    value:
                    "Draft",
                    child:
                    Text(
                        "Draft"),
                  ),

                  DropdownMenuItem(
                    value:
                    "Approved",
                    child:
                    Text(
                        "Approved"),
                  ),

                  DropdownMenuItem(
                    value:
                    "Rejected",
                    child:
                    Text(
                        "Rejected"),
                  ),
                ],

                onChanged:
                    (value) {

                  setState(() {
                    selectedStatus =
                    value!;
                  });
                },
              ),

              const SizedBox(
                  height: 16),

              ListTile(
                title: Text(
                  quotationDate
                      .isEmpty
                      ? "Select Quotation Date"
                      : quotationDate,
                ),
                trailing:
                const Icon(
                    Icons.calendar_month),
                onTap:
                selectQuotationDate,
              ),

              ListTile(
                title: Text(
                  validUntil
                      .isEmpty
                      ? "Select Valid Until"
                      : validUntil,
                ),
                trailing:
                const Icon(
                    Icons.calendar_month),
                onTap:
                selectValidUntil,
              ),

              const SizedBox(
                  height: 30),

              SizedBox(

                width:
                double.infinity,

                height: 55,

                child:
                ElevatedButton(

                  onPressed:
                  saveQuotation,

                  child:
                  const Text(
                    "Create Quotation",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}