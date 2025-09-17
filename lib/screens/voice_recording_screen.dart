import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key});

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen>
    with SingleTickerProviderStateMixin {
  bool _isRecording = false;
  final int _seconds = 0;
  late AnimationController _micController;
  late Animation<double> _micAnimation;
  List<Map<String, dynamic>> _recordings = [];

  get Record => Record();
  String? _currentFilePath;
  late Directory _appDir;

  get _record => null;

  @override
  void initState() {
    super.initState();
    _micController =
    AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
    _micAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
        CurvedAnimation(parent: _micController, curve: Curves.easeInOut));

    _initDirectory();
    loadRecordings();
  }

  Future<void> _initDirectory() async {
    _appDir = await getApplicationDocumentsDirectory();
  }

  @override
  void dispose() {
    _micController.dispose();
    super.dispose();
  }

  // ------------------- Shared Preferences -------------------
  Future<void> saveRecordings() async {
    final prefs = await SharedPreferences.getInstance();
    String jsonData = jsonEncode(_recordings);
    await prefs.setString('recordings', jsonData);
  }

  Future<void> loadRecordings() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonData = prefs.getString('recordings');
    if (jsonData != null) {
      List<dynamic> data = jsonDecode(jsonData);
      setState(() {
        _recordings = data.cast<Map<String, dynamic>>();
      });
    }
  }

  // ------------------- الوقت -------------------
  String _formatTime(int seconds) {
    final duration = Duration(seconds: seconds);
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  // ------------------- إعادة التسمية -------------------
  void _showRenameDialog(int index) {
    final controller = TextEditingController(text: _recordings[index]['name']);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('إعادة التسمية',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'الاسم الجديد',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء')),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _recordings[index]['name'] = controller.text;
                      });
                      saveRecordings();
                      Navigator.pop(context);
                    },
                    child: const Text('حفظ'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // ------------------- الحذف -------------------
  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('حذف التسجيل',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text('هل تريد حذف هذا التسجيل؟'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء')),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    onPressed: () async {
                      final file = File(_recordings[index]['path']);
                      if (await file.exists()) await file.delete();

                      setState(() {
                        _recordings.removeAt(index);
                      });
                      saveRecordings();
                      Navigator.pop(context);
                    },
                    child: const Text('حذف'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // ------------------- قائمة التسجيلات -------------------
  Widget _buildRecordingTile(int index) {
    final rec = _recordings[index];
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: ListTile(
        leading: const Icon(Icons.mic, color: Colors.blueAccent, size: 30),
        title:
        Text(rec['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('تم الإنشاء: ${rec['createdAt']}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () {
                // إضافة كود لتشغيل التسجيل باستخدام أي مكتبة صوتية
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.greenAccent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.4),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(Icons.play_arrow, color: Colors.white),
              ),
            ),
            IconButton(
                icon: const Icon(Icons.edit, color: Colors.orange),
                onPressed: () => _showRenameDialog(index)),
            IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _showDeleteDialog(index)),
          ],
        ),
      ),
    );
  }

  // ------------------- بدء/إيقاف التسجيل -------------------
  Future<void> _toggleRecording() async {
    if (_isRecording) {
      String? path = await _record.stop(); // يعيد مسار التسجيل
      if (path != null) {
        setState(() {
          _recordings.add({
            'name': 'تسجيل جديد',
            'createdAt': DateTime.now().toString(),
            'path': path,
          });
          _isRecording = false;
        });
        saveRecordings();
      }
    } else {
      bool permitted = await Record.hasPermission();
      if (!permitted) return;

      _currentFilePath =
      '${_appDir.path}/${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _record.start(
        path: _currentFilePath,
        encoder: AudioEncoder.aacLc, // الإصدار الجديد
        bitRate: 128000,
        samplingRate: 44100,
      );
      setState(() {
        _isRecording = true;
      });
    }
  }

  // ------------------- واجهة المستخدم -------------------
  @override
  Widget build(BuildContext context) {
    final primary = Colors.blueAccent;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text('التسجيل الصوتي'),
        backgroundColor: primary,
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('التسجيل الصوتي',
                              style:
                              TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(
                            _isRecording
                                ? 'جارٍ التسجيل...'
                                : 'اضغط زر الميكروفون للبدء',
                            style: TextStyle(
                                color: theme.textTheme.bodyMedium?.color
                                    ?.withOpacity(0.7)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 70,
                          height: 70,
                          child: CircularProgressIndicator(
                            value: _seconds % 60 / 60,
                            strokeWidth: 5,
                            color: _isRecording ? Colors.redAccent : Colors.grey,
                          ),
                        ),
                        ScaleTransition(
                          scale: _micAnimation,
                          child: FloatingActionButton(
                            backgroundColor:
                            _isRecording ? Colors.redAccent : primary,
                            onPressed: _toggleRecording,
                            child: Icon(_isRecording ? Icons.stop : Icons.mic),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(_formatTime(_seconds),
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: _recordings.isEmpty
                ? Center(
              child: Text(
                'لا توجد تسجيلات بعد',
                style: TextStyle(
                    color:
                    theme.textTheme.bodyMedium?.color?.withOpacity(0.5),
                    fontSize: 16),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _recordings.length,
              itemBuilder: (context, i) => _buildRecordingTile(i),
            ),
          ),
        ],
      ),
    );
  }
}
