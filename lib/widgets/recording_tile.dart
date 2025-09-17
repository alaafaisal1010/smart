import 'package:flutter/material.dart';
import '../modles/recording.dart';

class RecordingTile extends StatelessWidget {
  final Recording recording;
  final VoidCallback onPlay;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  const RecordingTile({
    super.key,
    required this.recording,
    required this.onPlay,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(recording.name),
      subtitle: Text('تم الإنشاء: ${recording.createdAt.toLocal()}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(onPressed: onPlay, icon: const Icon(Icons.play_arrow)),
          IconButton(onPressed: onRename, icon: const Icon(Icons.edit)),
          IconButton(onPressed: onDelete, icon: const Icon(Icons.delete)),
        ],
      ),
    );
  }
}
