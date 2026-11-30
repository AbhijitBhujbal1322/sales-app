import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../core/app_config.dart';
import '../../utils/app_colors.dart';
import 'customer_detail_screen.dart';

class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({super.key});

  @override
  State<AddCustomerScreen> createState() =>
      _AddCustomerScreenState();
}

class _AddCustomerScreenState
    extends State<AddCustomerScreen> {

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final locationController = TextEditingController();
  final companyController = TextEditingController();
  final projectController = TextEditingController();
  final budgetController = TextEditingController();
  final notesController = TextEditingController();


  bool loading = false;

  String selectedStatus = "Active";
  File? selectedImage;
  List<dynamic> projectTypes = [];
  String? selectedProjectTypeId;

  final ImagePicker picker = ImagePicker();


  @override
  void initState() {
    super.initState();
    fetchProjectTypes();
  }
  Future<void> saveCustomer() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      loading = true;
    });

    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse(AppConfig.createCustomers),
      );
      request.headers.addAll({
        "Accept": "application/json",
        "X-Requested-With": "XMLHttpRequest",
      });
      request.fields["action"] = "add_customer";
      request.fields["company_name"] = companyController.text.trim();
      request.fields["email"] = emailController.text.trim();
      request.fields["phone"] = phoneController.text.trim();
      request.fields["contact_name"] = nameController.text.trim();
      request.fields["contact_designation"] =
          projectController.text.trim();
      request.fields["project_type_id"] =
          selectedProjectTypeId ?? "";
      request.fields["contact_email"] =
          emailController.text.trim();
      request.fields["contact_phone"] =
          phoneController.text.trim();
      request.fields["contact_whatsapp"] =
          phoneController.text.trim();
      request.fields["status"] = selectedStatus;
      request.fields["address"] =
          locationController.text.trim();
      request.fields["budget"] =
          budgetController.text.trim();
      request.fields["notes"] =
          notesController.text.trim();
      if (selectedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            "logo", // Same key as Postman
            selectedImage!.path,
          ),
        );
      }
      var streamedResponse = await request.send();

      var response = await http.Response.fromStream(streamedResponse);

      print(response.body);

      final data = jsonDecode(response.body);

      if (streamedResponse.statusCode == 200 &&
          data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"])),
        );

        Navigator.pop(context);
      } else {
        print(data);
      }
    } catch (e) {
      print(e);
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> pickImage() async {

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {

      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> fetchProjectTypes() async {
    try {
      final response = await http.get(
        Uri.parse(AppConfig.projectType),

        headers: {
          "Accept": "application/json",
          "X-Requested-With": "XMLHttpRequest",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Response: ${response.body}");

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        setState(() {
          projectTypes = data["data"] ?? [];
        });
      }
    } catch (e) {
      print("Project Type Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {

    Color backgroundColor = AppColors.background(context);
    Color cardColor = AppColors.card(context);
    Color textColor = AppColors.text(context);
    Color subTextColor = AppColors.subText(context);
    Color borderColor = AppColors.border(context);
    Color textFieldColor = AppColors.textField(context);

    return Scaffold(

      backgroundColor: backgroundColor,

      body: SafeArea(

        child: Form(

          key: formKey,

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(20),

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Row(

                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

                  children: [

                    GestureDetector(

                      onTap: () {
                        Navigator.pop(context);
                      },

                      child: Container(

                        width: 45,
                        height: 45,

                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius:
                          BorderRadius.circular(14),
                        ),

                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: textColor,
                          size: 18,
                        ),
                      ),
                    ),

                    Text(
                      "Add Customer",
                      style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(width: 45),
                  ],
                ),

                const SizedBox(height: 30),

                GestureDetector(

                  onTap: pickImage,

                  child: Container(

                    width: double.infinity,

                    padding: const EdgeInsets.symmetric(
                      vertical: 30,
                    ),

                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius:
                      BorderRadius.circular(24),
                    ),

                    child: Column(

                      children: [

                        selectedImage == null

                            ? Container(

                          width: 85,
                          height: 85,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary(context)
                                .withOpacity(.12),
                          ),

                          child: Icon(
                            Icons.camera_alt,
                            color: AppColors.primary(context),
                            size: 40,
                          ),
                        )

                            : Container(

                          width: 85,
                          height: 85,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            image: DecorationImage(
                              image: FileImage(selectedImage!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          "Upload Logo",
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius:
                    BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Text(
                        "Basic Information",
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      buildTextField(
                        controller: nameController,
                        hint: "Customer Name",
                        icon: Icons.person_outline,
                      ),

                      const SizedBox(height: 16),

                      buildTextField(
                        controller: emailController,
                        hint: "Email",
                        icon: Icons.email_outlined,
                      ),

                      const SizedBox(height: 16),

                      buildTextField(
                        controller: phoneController,
                        hint: "Mobile Number",
                        icon: Icons.call_outlined,
                      ),

                      const SizedBox(height: 16),

                      buildTextField(
                        controller: locationController,
                        hint: "Address",
                        icon: Icons.location_on_outlined,
                      ),

                      const SizedBox(height: 25),

                      Text(
                        "Additional Information",
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      buildTextField(
                        controller: companyController,
                        hint: "Company Name",
                        icon: Icons.business_outlined,
                      ),

                      const SizedBox(height: 16),

                      buildTextField(
                        controller: projectController,
                        hint: "Project Name",
                        icon: Icons.work_outline,
                      ),
                      const SizedBox(height: 16),

                      buildProjectTypeDropdown(),

                      const SizedBox(height: 16),

                      buildTextField(
                        controller: budgetController,
                        hint: "Project Budget",
                        icon: Icons.attach_money,
                      ),

                      const SizedBox(height: 16),

                      buildDropdown(),

                      const SizedBox(height: 16),

                      buildNotesField(),

                      const SizedBox(height: 30),

                      SizedBox(

                        width: double.infinity,
                        height: 58,

                        child: ElevatedButton(

                          onPressed:
                          loading ? null : saveCustomer,

                          style:
                          ElevatedButton.styleFrom(

                            elevation: 0,

                            backgroundColor:
                            Colors.transparent,

                            shadowColor:
                            Colors.transparent,

                            padding: EdgeInsets.zero,

                            shape:
                            RoundedRectangleBorder(

                              borderRadius:
                              BorderRadius.circular(14),
                            ),
                          ),

                          child: Ink(

                            decoration: BoxDecoration(

                              borderRadius:
                              BorderRadius.circular(14),

                              gradient:
                              LinearGradient(
                                colors: [
                                  AppColors.primary(context),
                                  AppColors.secondary(context),
                                ],
                              ),
                            ),

                            child: Container(

                              alignment: Alignment.center,

                              child: loading

                                  ? const CircularProgressIndicator(
                                color: Colors.white,
                              )

                                  : const Text(
                                "Save Customer",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget buildProjectTypeDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: AppColors.textField(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border(context),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: selectedProjectTypeId,
          hint: const Text("Select Project Type"),
          items: projectTypes.map<DropdownMenuItem<String>>((item) {
            return DropdownMenuItem<String>(
              value: item["id"].toString(), // ✅ STORE ID
              child: Text(item["name"]),    // 👀 SHOW NAME
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedProjectTypeId = value;
            });
          },
        ),
      ),
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {

    return Builder(
      builder: (context) {

        return TextFormField(

          controller: controller,

          style: TextStyle(
            color: AppColors.text(context),
          ),

          validator: (value) {

            if (value == null || value.isEmpty) {
              return "Required Field";
            }

            return null;
          },

          decoration: InputDecoration(

            hintText: hint,

            hintStyle: TextStyle(
              color: AppColors.subText(context),
            ),

            prefixIcon: Icon(
              icon,
              color: AppColors.subText(context),
            ),

            filled: true,

            fillColor: AppColors.textField(context),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: AppColors.border(context),
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: AppColors.primary(context),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildNotesField() {

    return Builder(
      builder: (context) {

        return TextFormField(

          controller: notesController,

          maxLines: 4,

          style: TextStyle(
            color: AppColors.text(context),
          ),

          decoration: InputDecoration(

            hintText: "Notes (Optional)",

            hintStyle: TextStyle(
              color: AppColors.subText(context),
            ),

            prefixIcon: Padding(

              padding: const EdgeInsets.only(bottom: 70),

              child: Icon(
                Icons.notes_outlined,
                color: AppColors.subText(context),
              ),
            ),

            filled: true,

            fillColor: AppColors.textField(context),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: AppColors.border(context),
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: AppColors.primary(context),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildDropdown() {

    return Builder(
      builder: (context) {

        return Container(

          padding: const EdgeInsets.symmetric(
            horizontal: 15,
          ),

          decoration: BoxDecoration(

            color: AppColors.textField(context),

            borderRadius: BorderRadius.circular(16),

            border: Border.all(
              color: AppColors.border(context),
            ),
          ),

          child: DropdownButtonHideUnderline(

            child: DropdownButton<String>(

              dropdownColor: AppColors.card(context),

              value: selectedStatus,

              icon: Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.text(context),
              ),

              style: TextStyle(
                color: AppColors.text(context),
              ),

              items: [

                "Active",
                "Pending",
                "Completed",

              ].map((item) {

                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );

              }).toList(),

              onChanged: (value) {

                setState(() {
                  selectedStatus = value!;
                });
              },
            ),
          ),
        );
      },
    );
  }
}