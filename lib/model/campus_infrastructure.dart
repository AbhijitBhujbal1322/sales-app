class CampusInfrastructure {
  String name;
  int quantity;
  double unitPrice;

  CampusInfrastructure({
    required this.name,
    this.quantity = 0,
    required this.unitPrice,
  });

  double get total => quantity * unitPrice;
}

/// ADD THIS BELOW THE CLASS

List<CampusInfrastructure> defaultInfrastructure() {
  return [
    CampusInfrastructure(
      name: "Server Rack",
      unitPrice: 50000,
    ),
    CampusInfrastructure(
      name: "Network Switch",
      unitPrice: 15000,
    ),
    CampusInfrastructure(
      name: "Control Room Setup",
      unitPrice: 100000,
    ),
    CampusInfrastructure(
      name: "Fiber Infrastructure",
      unitPrice: 25000,
    ),
    CampusInfrastructure(
      name: "UPS System",
      unitPrice: 75000,
    ),
  ];
}