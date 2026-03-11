class Note {
  final String id;
  final String text;
  final DateTime updatedAt;

  Note({required this.id, required this.text, required this.updatedAt});

  Map<String, dynamic> toMap() {
    return {"id": id, "text": text, "updatedAt": updatedAt.toIso8601String()};
  }

  factory Note.fromMap(Map map) {
    return Note(
      id: map["id"],
      text: map["text"],
      updatedAt: DateTime.parse(map["updatedAt"]),
    );
  }
}
