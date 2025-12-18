class Child {
  final String id;          // tambah ini
  final String name;
  final DateTime birthDate;
  final String gender; // "L" or "P"

  Child({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.gender,
  });

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "birthDate": birthDate.toIso8601String(),
      "gender": gender,
    };
  }
  factory Child.fromMap(Map<String, dynamic> map, String docId) {
    return Child(
      id: docId, // ← gunakan doc.id di sini
      name: map['name'] ?? '',
      birthDate: DateTime.parse(map['birthDate']),
      gender: map['gender'] ?? '',
    );
  }


}
