class Course {
  final int? id;
  final String name;
  final int? sks;

  const Course({this.id, required this.name, this.sks});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'sks': sks};
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as int?,
      name: map['name'] as String,
      sks: map['sks'] as int?,
    );
  }
}
