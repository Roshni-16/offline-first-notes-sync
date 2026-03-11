import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../local/hive_service.dart';
import '../queue/action_queue.dart';

class NoteRepository {
  final ActionQueue queue;

  NoteRepository(this.queue);

  final uuid = Uuid();

  List<Note> getLocalNotes() {
    final box = HiveService.notesBox;

    return box.values
        .map((e) => Note.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  void addNote(String text) {
    final note = Note(id: uuid.v4(), text: text, updatedAt: DateTime.now());

    HiveService.notesBox.put(note.id, note.toMap());

    queue.addAction(note.toMap());
  }
}
