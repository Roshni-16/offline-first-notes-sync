// import 'package:flutter/material.dart';
// import 'package:offline_sync_app/repositories/note_repository.dart';

// import '../models/note_model.dart';

// class HomePage extends StatefulWidget {
//   final NoteRepository repository;

//   const HomePage({super.key, required this.repository});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   final controller = TextEditingController();

//   List<Note> notes = [];

//   @override
//   void initState() {
//     notes = widget.repository.getLocalNotes();

//     super.initState();
//   }

//   void addNote() {
//     widget.repository.addNote(controller.text);

//     setState(() {
//       notes = widget.repository.getLocalNotes();
//     });

//     controller.clear();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Offline Sync Notes")),

//       body: Column(
//         children: [
//           TextField(controller: controller),

//           ElevatedButton(onPressed: addNote, child: Text("Add Note")),

//           Expanded(
//             child: ListView.builder(
//               itemCount: notes.length,
//               itemBuilder: (_, i) {
//                 return ListTile(title: Text(notes[i].text));
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:offline_sync_app/repositories/note_repository.dart';

import '../models/note_model.dart';
import '../local/hive_service.dart';

class HomePage extends StatefulWidget {
  final NoteRepository repository;

  const HomePage({super.key, required this.repository});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final controller = TextEditingController();

  List<Note> notes = [];

  bool isOnline = true;

  @override
  void initState() {
    super.initState();

    notes = widget.repository.getLocalNotes();

    // initial connectivity check
    Connectivity().checkConnectivity().then((result) {
      updateConnection(result);
    });

    // listen for connectivity change
    Connectivity().onConnectivityChanged.listen((result) {
      updateConnection(result);
    });
  }

  void updateConnection(List<ConnectivityResult> results) {
    setState(() {
      isOnline = !results.contains(ConnectivityResult.none);
    });
  }
  // void updateConnection(ConnectivityResult result) {
  //   setState(() {
  //     isOnline = result != ConnectivityResult.none;
  //   });
  // }

  void addNote() {
    if (controller.text.trim().isEmpty) return;

    widget.repository.addNote(controller.text);

    setState(() {
      notes = widget.repository.getLocalNotes();
    });

    controller.clear();
  }

  void deleteNote(String id) {
    HiveService.notesBox.delete(id);

    setState(() {
      notes = widget.repository.getLocalNotes();
    });

    print("NOTE DELETED: $id");
  }

  @override
  Widget build(BuildContext context) {
    final queueSize = HiveService.queueBox.length;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        centerTitle: true,
        backgroundColor: isOnline ? Colors.green : Colors.red,
        title: Text(
          isOnline ? "Online Sync Notes" : "Offline Sync Notes",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 15),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(blurRadius: 4, color: Colors.grey.withOpacity(0.3)),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: "Write a note...",
                      border: InputBorder.none,
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(
                    Icons.add_circle,
                    color: Colors.deepPurple,
                    size: 30,
                  ),
                  onPressed: addNote,
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          ValueListenableBuilder(
            valueListenable: HiveService.queueBox.listenable(),
            builder: (context, box, _) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "Pending Sync Queue: ${box.length}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            },
          ),

          Expanded(
            child: notes.isEmpty
                ? const Center(
                    child: Text(
                      "No notes added",
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : Expanded(
                    child: ValueListenableBuilder(
                      valueListenable: HiveService.notesBox.listenable(),
                      builder: (context, box, _) {
                        final notes = box.values
                            .map(
                              (e) => Note.fromMap(Map<String, dynamic>.from(e)),
                            )
                            .toList();

                        if (notes.isEmpty) {
                          return const Center(child: Text("No notes added"));
                        }

                        return ListView.builder(
                          itemCount: notes.length,
                          itemBuilder: (_, i) {
                            final note = notes[i];

                            return Card(
                              elevation: 6,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.sticky_note_2,
                                  color: Colors.deepPurple,
                                ),
                                title: Text(
                                  note.text,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(note.updatedAt.toString()),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    HiveService.notesBox.delete(note.id);
                                  },
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

            // ListView.builder(
            //     itemCount: notes.length,
            //     itemBuilder: (context, index) {
            //       final note = notes[index];

            //       return Card(
            //         elevation: 6,
            //         margin: const EdgeInsets.symmetric(
            //           horizontal: 16,
            //           vertical: 8,
            //         ),
            //         shape: RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(15),
            //         ),
            //         child: ListTile(
            //           leading: const Icon(
            //             Icons.sticky_note_2,
            //             color: Colors.deepPurple,
            //           ),

            //           title: Text(
            //             note.text,
            //             style: const TextStyle(fontWeight: FontWeight.bold),
            //           ),

            //           subtitle: Text(note.updatedAt.toString()),

            //           trailing: IconButton(
            //             icon: const Icon(Icons.delete, color: Colors.red),
            //             onPressed: () {
            //               deleteNote(note.id);
            //             },
            //           ),
            //         ),
            //       );
            //     },
            //   ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: isOnline ? Colors.green : Colors.red,
        child: const Icon(Icons.sync),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isOnline
                    ? "Online - notes will sync automatically"
                    : "Offline mode - notes stored locally",
              ),
            ),
          );
        },
      ),
    );
  }
}
