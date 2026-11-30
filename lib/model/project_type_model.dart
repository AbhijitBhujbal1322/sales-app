class ProjectTypeModel {
  final int id;
  final String name;
  ProjectTypeModel({
    required this.id,
    required this.name,
  });
  factory ProjectTypeModel.fromJson(Map<String,dynamic>json){
    return ProjectTypeModel(
        id: json['id'],
        name: json['name']
    );
  }
}