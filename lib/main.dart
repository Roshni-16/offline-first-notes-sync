// import 'package:flutter/material.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Offline Sync Notes',
//       theme: ThemeData(primarySwatch: Colors.deepPurple),
//       home: const NotesScreen(),
//     );
//   }
// }

// class NotesScreen extends StatefulWidget {
//   const NotesScreen({super.key});

//   @override
//   State<NotesScreen> createState() => _NotesScreenState();
// }

// class _NotesScreenState extends State<NotesScreen> {
//   final List<String> notes = [];
//   final TextEditingController controller = TextEditingController();
//   bool isOnline = false;

//   @override
//   void initState() {
//     super.initState();
//     checkConnection();

//     Connectivity().onConnectivityChanged.listen((event) {
//       checkConnection();
//     });
//   }

//   void checkConnection() async {
//     var result = await Connectivity().checkConnectivity();

//     setState(() {
//       isOnline = result != ConnectivityResult.none;
//     });
//   }

//   void addNote() {
//     if (controller.text.isNotEmpty) {
//       setState(() {
//         notes.add(controller.text);
//         controller.clear();
//       });
//     }
//   }

//   void deleteNote(int index) {
//     setState(() {
//       notes.removeAt(index);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],

//       appBar: AppBar(
//         centerTitle: true,
//         title: Text(
//           isOnline ? "Online Sync Notes" : "Offline Sync Notes",
//           style: const TextStyle(fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: isOnline ? Colors.green : Colors.red,
//       ),

//       body: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             margin: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(blurRadius: 5, color: Colors.grey.withOpacity(0.3)),
//               ],
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: controller,
//                     decoration: const InputDecoration(
//                       hintText: "Enter a note...",
//                       border: InputBorder.none,
//                     ),
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.add_circle, color: Colors.deepPurple),
//                   onPressed: addNote,
//                 ),
//               ],
//             ),
//           ),

//           Expanded(
//             child: notes.isEmpty
//                 ? const Center(
//                     child: Text("No notes yet", style: TextStyle(fontSize: 18)),
//                   )
//                 : ListView.builder(
//                     itemCount: notes.length,
//                     itemBuilder: (context, index) {
//                       return Card(
//                         margin: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 6,
//                         ),
//                         elevation: 3,
//                         child: ListTile(
//                           title: Text(notes[index]),
//                           trailing: IconButton(
//                             icon: const Icon(Icons.delete, color: Colors.red),
//                             onPressed: () => deleteNote(index),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//           ),
//         ],
//       ),

//       floatingActionButton: FloatingActionButton(
//         backgroundColor: isOnline ? Colors.green : Colors.red,
//         child: const Icon(Icons.sync),
//         onPressed: () {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(
//                 isOnline
//                     ? "Notes synced to cloud"
//                     : "No internet. Saved locally",
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'firebase_options.dart';
import 'local/hive_service.dart';
import 'queue/action_queue.dart';
import 'repositories/note_repository.dart';
import 'services/firebase_services.dart';
import 'services/sync_service.dart';
import 'ui/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await HiveService.init();

  final queue = ActionQueue(HiveService.queueBox);
  final repository = NoteRepository(queue);

  final firebase = FirebaseService();
  final syncService = SyncService(queue, firebase);

  Connectivity().onConnectivityChanged.listen((result) {
    if (result != ConnectivityResult.none) {
      print("INTERNET RESTORED → START SYNC");
      syncService.sync();
    }
  });

  runApp(MyApp(repository));
}

class MyApp extends StatelessWidget {
  final NoteRepository repository;

  const MyApp(this.repository, {super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(repository: repository),
    );
  }
}

// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:offline_sync_app/ui/note_detail_page.dart';
// import 'firebase_options.dart';

// // void main() {
// //   runApp(const MyApp());
// // }
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: NotesScreen(),
//     );
//   }
// }

// class NotesScreen extends StatefulWidget {
//   const NotesScreen({super.key});

//   @override
//   State<NotesScreen> createState() => _NotesScreenState();
// }

// class _NotesScreenState extends State<NotesScreen> {
//   List<String> notes = [];
//   final TextEditingController controller = TextEditingController();

//   bool isOnline = true;

//   @override
//   void initState() {
//     super.initState();

//     // Initial connection check
//     Connectivity().checkConnectivity().then((results) {
//       updateConnection(results);
//     });

//     // Listen for connectivity changes
//     Connectivity().onConnectivityChanged.listen((results) {
//       updateConnection(results);
//     });
//   }

//   void updateConnection(List<ConnectivityResult> results) {
//     setState(() {
//       isOnline = !results.contains(ConnectivityResult.none);
//     });
//   }

//   void addNote() async {
//     if (controller.text.isEmpty) return;

//     String note = controller.text;

//     setState(() {
//       notes.add(note);
//     });

//     controller.clear();

//     // Upload to Firebase
//     await FirebaseFirestore.instance.collection('notes').add({
//       'text': note,
//       'timestamp': FieldValue.serverTimestamp(),
//     });
//   }
//   // void addNote() {
//   //   if (controller.text.trim().isEmpty) return;

//   //   setState(() {
//   //     notes.add(controller.text);
//   //     controller.clear();
//   //   });
//   // }

//   void deleteNote(int index) {
//     setState(() {
//       notes.removeAt(index);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],

//       appBar: AppBar(
//         centerTitle: true,
//         backgroundColor: isOnline ? Colors.green : Colors.red,
//         title: Text(
//           isOnline ? "Online Sync Notes" : "Offline Sync Notes",
//           style: const TextStyle(fontWeight: FontWeight.bold),
//         ),
//       ),

//       body: Column(
//         children: [
//           const SizedBox(height: 10),

//           Container(
//             margin: const EdgeInsets.symmetric(horizontal: 15),
//             padding: const EdgeInsets.symmetric(horizontal: 10),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(blurRadius: 4, color: Colors.grey.withOpacity(0.3)),
//               ],
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: controller,
//                     decoration: const InputDecoration(
//                       hintText: "Write a note...",
//                       border: InputBorder.none,
//                     ),
//                   ),
//                 ),

//                 IconButton(
//                   icon: const Icon(
//                     Icons.add_circle,
//                     color: Colors.deepPurple,
//                     size: 30,
//                   ),
//                   onPressed: addNote,
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(height: 10),

//           Expanded(
//             child: notes.isEmpty
//                 ? const Center(
//                     child: Text(
//                       "No notes added",
//                       style: TextStyle(fontSize: 18),
//                     ),
//                   )
//                 : StreamBuilder(
//                     stream: FirebaseFirestore.instance
//                         .collection('notes')
//                         .orderBy('timestamp', descending: true)
//                         .snapshots(),
//                     builder: (context, snapshot) {
//                       if (!snapshot.hasData) {
//                         return const Center(child: CircularProgressIndicator());
//                       }

//                       var docs = snapshot.data!.docs;

//                       return ListView.builder(
//                         itemCount: docs.length,
//                         itemBuilder: (context, index) {
//                           var note = docs[index];

//                           return Card(
//                             elevation: 6,
//                             margin: const EdgeInsets.symmetric(
//                               horizontal: 16,
//                               vertical: 8,
//                             ),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(15),
//                             ),
//                             child: ListTile(
//                               leading: const Icon(
//                                 Icons.sticky_note_2,
//                                 color: Colors.deepPurple,
//                               ),

//                               title: Text(
//                                 note['text'],
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),

//                               // 👇 Click note to open detail page
//                               onTap: () {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (_) => NoteDetailPage(
//                                       text: note['text'],
//                                       timestamp: note['timestamp'],
//                                     ),
//                                   ),
//                                 );
//                               },

//                               // 👇 Delete button
//                               trailing: IconButton(
//                                 icon: const Icon(
//                                   Icons.delete,
//                                   color: Colors.red,
//                                 ),
//                                 onPressed: () async {
//                                   await FirebaseFirestore.instance
//                                       .collection('notes')
//                                       .doc(note.id)
//                                       .delete();
//                                 },
//                               ),
//                             ),
//                           );
//                         },
//                       );
//                     },
//                   ),

//             // ListView.builder(
//             //     itemCount: notes.length,
//             //     itemBuilder: (context, index) {
//             //       return Card(
//             //         elevation: 3,
//             //         margin: const EdgeInsets.symmetric(
//             //           horizontal: 12,
//             //           vertical: 6,
//             //         ),
//             //         child: ListTile(
//             //           title: Text(notes[index]),

//             //           trailing: IconButton(
//             //             icon: const Icon(Icons.delete, color: Colors.red),
//             //             onPressed: () => deleteNote(index),
//             //           ),
//             //         ),
//             //       );
//             //     },
//             //   ),
//           ),
//         ],
//       ),

//       floatingActionButton: FloatingActionButton(
//         backgroundColor: isOnline ? Colors.green : Colors.red,
//         child: const Icon(Icons.sync),
//         onPressed: () {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(
//                 isOnline
//                     ? "Notes synced to cloud"
//                     : "Offline mode - notes saved locally",
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
