class AddProjectModel {
  String name;
  String customerId;
  String projectTypeId;
  String status;
  String budget;
  String finalAmount;
  String deadline;
  String contactPerson;
  String progress;

  AddProjectModel({
    required this.name,
    required this.customerId,
    required this.projectTypeId,
    required this.status,
    required this.budget,
    required this.finalAmount,
    required this.deadline,
    required this.contactPerson,
    required this.progress,
  });

  Map<String, String> toJson() {
    return {
      "name": name,
      "customer_id": customerId,
      "project_type_id": projectTypeId,
      "status": status,
      "budget": budget,
      "final_amount": finalAmount,
      "deadline": deadline,
      "contact_person": contactPerson,
      "progress": progress,
    };
  }
}