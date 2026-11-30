class ProjectModel {

  final int id;
  final String name;
  final String status;
  final double progress;
  final String customer;

  final String budget;
  final String finalAmount;
  final String deadline;
  final String contactPerson;
  final Map<String, dynamic> extraData;
  ProjectModel({
    required this.id,
    required this.name,
    required this.status,
    required this.progress,
    required this.customer,
    required this.budget,
    required this.finalAmount,
    required this.deadline,
    required this.contactPerson,
    required this.extraData,
  });

  factory ProjectModel.fromJson(
      Map<String, dynamic> json,
      ) {
    print("PROJECT JSON:");
    print(json);
    return ProjectModel(
      id: json["id"] ?? 0,
      name: json["name"] ?? "",
      status: json["status"] ?? "",
      progress:
      ((json["progress"] ?? 0) as num).toDouble() / 100,

      customer:
      json["customer_name"] ?? "No Customer",
      budget:
      json["budget"]?.toString() ?? "0",

      finalAmount:
      json["final_amount"]?.toString() ?? "0",

      deadline:
      json["deadline"]?.toString() ?? "N/A",

      contactPerson:
      json["contact_person"]?.toString() ?? "",
      extraData: Map<String, dynamic>.from(json)
        ..removeWhere((key, value) =>
            [
              "id",
              "name",
              "status",
              "progress",
              "customer_name",
              "budget",
              "final_amount",
              "deadline",
              "contact_person"
            ].contains(key)),

    );
  }
}