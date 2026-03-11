import 'package:hive/hive.dart';

class ActionQueue {
  final Box queueBox;

  ActionQueue(this.queueBox);

  void addAction(Map action) {
    queueBox.add(action);

    print("QUEUE SIZE: ${queueBox.length}");
  }

  List getActions() {
    return queueBox.values.toList();
  }

  void removeFirst() {
    if (queueBox.isNotEmpty) {
      queueBox.deleteAt(0);
    }

    print("QUEUE SIZE AFTER REMOVE: ${queueBox.length}");
  }
}
