// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../models/note_model.dart';

// class FirebaseService {
//   final FirebaseFirestore firestore = FirebaseFirestore.instance;

//   Future uploadNote(Note note) async {
//     await firestore.collection("notes").doc(note.id).set(note.toMap());
//   }

//   Future<List<Note>> fetchNotes() async {
//   final snapshot = await firestore.collection("notes").get();

//   return snapshot.docs.map((doc) {
//     return Note.fromMap(doc.data());
//   }).toList();
// }

// }

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note_model.dart';

class FirebaseService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future uploadNote(Note note) async {
    final docRef = firestore.collection("notes").doc(note.id);

    final doc = await docRef.get();

    if (doc.exists) {
      final serverNote = Note.fromMap(doc.data()!);

      if (serverNote.updatedAt.isAfter(note.updatedAt)) {
        print("SERVER VERSION NEWER - SKIP");
        return;
      }
    }

    await docRef.set(note.toMap());

    print("UPLOADED NOTE: ${note.id}");
  }

  Future<List<Note>> fetchNotes() async {
    final snapshot = await firestore.collection("notes").get();

    return snapshot.docs.map((doc) {
      return Note.fromMap(doc.data());
    }).toList();
  }
}
