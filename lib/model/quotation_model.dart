class QuotationModel {
  final int id;
  final String quotationNo;
  final String templateName;
  final String totalAmount;
  final String quotationDate;
  final String validUntil;
  final String status;
  final String? customerName;
  final String? projectName;

  QuotationModel({
    required this.id,
    required this.quotationNo,
    required this.templateName,
    required this.totalAmount,
    required this.quotationDate,
    required this.validUntil,
    required this.status,
    this.customerName,
    this.projectName,
  });

  factory QuotationModel.fromJson(Map<String, dynamic> json) {
    return QuotationModel(
      id: json["id"] ?? 0,
      quotationNo: json["quotation_no"] ?? "",
      templateName: json["template_name"] ?? "",
      totalAmount: json["total_amount"] ?? "0",
      quotationDate: json["quotation_date"] ?? "",
      validUntil: json["valid_until"] ?? "",
      status: json["status"] ?? "",
      customerName: json["customer_name"],
      projectName: json["project_name"],
    );
  }
}