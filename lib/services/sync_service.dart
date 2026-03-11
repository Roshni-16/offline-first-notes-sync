// import 'dart:async';
// import 'package:offline_sync_app/local/hive_service.dart';
// import 'package:offline_sync_app/services/firebase_services.dart';

// import '../queue/action_queue.dart';

// import '../models/note_model.dart';

// class SyncService {
//   final ActionQueue queue;
//   final FirebaseService firebase;

//   int successCount = 0;
//   int failCount = 0;

//   SyncService(this.queue, this.firebase);

//   Future sync() async {
//     final actions = queue.getActions();

//     for (var action in actions) {
//       try {
//         Note note = Note.fromMap(action);

//         await firebase.uploadNote(note);

//         queue.removeFirst();

//         successCount++;

//         print("SYNC SUCCESS");
//       } catch (e) {
//         failCount++;

//         print("SYNC FAILED");

//         await Future.delayed(Duration(seconds: 2)); // backoff

//         break;
//       }
//     }

//     print("SYNC SUCCESS COUNT: $successCount");
//     print("SYNC FAIL COUNT: $failCount");
//   }

//   Future refreshNotes() async {
//     final remoteNotes = await firebase.fetchNotes();

//     for (var note in remoteNotes) {
//       HiveService.notesBox.put(note.id, note.toMap());
//     }
//   }
// }

import 'dart:async';

import '../models/note_model.dart';
import '../queue/action_queue.dart';
import '../services/firebase_services.dart';
import '../local/hive_service.dart';

class SyncService {
  final ActionQueue queue;
  final FirebaseService firebase;

  int successCount = 0;
  int failCount = 0;

  SyncService(this.queue, this.firebase);

  Future sync() async {
    print("SYNC STARTED");

    final actions = queue.getActions();

    print("QUEUE SIZE BEFORE: ${actions.length}");

    for (var action in actions) {
      try {
        Note note = Note.fromMap(action);

        print("SYNCING NOTE: ${note.id}");

        await firebase.uploadNote(note);

        queue.removeFirst();

        successCount++;

        print("SYNC SUCCESS");
      } catch (e) {
        print("SYNC FAILED → RETRYING");

        await Future.delayed(const Duration(seconds: 2));

        try {
          Note note = Note.fromMap(action);

          await firebase.uploadNote(note);

          queue.removeFirst();

          successCount++;

          print("RETRY SUCCESS");
        } catch (e) {
          failCount++;

          print("RETRY FAILED");

          break;
        }
      }
    }

    print("SYNC SUCCESS COUNT: $successCount");
    print("SYNC FAIL COUNT: $failCount");

    print("QUEUE SIZE AFTER: ${queue.getActions().length}");

    await refreshLocalCache();
  }

  Future refreshLocalCache() async {
    print("REFRESHING LOCAL CACHE");

    final remoteNotes = await firebase.fetchNotes();

    for (var note in remoteNotes) {
      HiveService.notesBox.put(note.id, note.toMap());
    }

    print("CACHE UPDATED");
  }
}
