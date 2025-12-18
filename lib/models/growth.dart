class Growth {
  final String? id;   // ← tambah ini
  final String childId;   // ← tambah ini
  final DateTime date;
  final double weight;
  final double height;
  final double headCirc;

  Growth({
    this.id,
    required this.childId,
    required this.date,
    required this.weight,
    required this.height,
    required this.headCirc,
  });
  Map<String, dynamic> toMap() {
    return {
      "date": date.toIso8601String(),
      "weight": weight,
      "childId": childId,
      "id": id,
      "height": height,
      "headCirc": headCirc,
    };
  }

  factory Growth.fromMap(Map<String, dynamic> map, [String? docId]) {
    return Growth(
      id: docId,
      childId: map['childId'],
      date: DateTime.parse(map['date']),
      weight: (map['weight'] as num).toDouble(),
      height: (map['height'] as num).toDouble(),
      headCirc: (map['headCirc'] as num).toDouble(),
    );
  }
}
