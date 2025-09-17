import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/notification_service.dart';
import '../services/db_service.dart';

class StudyDashboard extends StatefulWidget {
  const StudyDashboard({super.key});

  @override
  State<StudyDashboard> createState() => _StudyDashboardState();
}

class _StudyDashboardState extends State<StudyDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, String>> lectures = [];
  List<Map<String, String>> assignments = [];

  final TextEditingController lectureNameController = TextEditingController();
  final TextEditingController lectureTimeController = TextEditingController();
  final TextEditingController taskNameController = TextEditingController();
  final TextEditingController taskDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final lec = await DBService.getLectures();
    final ass = await DBService.getAssignments();

    setState(() {
      lectures.addAll(
          lec.map<Map<String, String>>((e) => {
            "name": e["name"].toString(),
            "time": e["time"].toString()
          }).toList());
      assignments.addAll(
          ass.map<Map<String, String>>((e) => {
            "name": e["name"].toString(),
            "date": e["date"].toString()
          }).toList());
    });
  }

  Future<void> _pickDate(TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _pickTime(TextEditingController controller) async {
    TimeOfDay? picked =
    await showTimePicker(context: context, initialTime: TimeOfDay.now());

    if (picked != null) {
      controller.text = picked.format(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("جدولي الدراسي"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "محاضرات"),
            Tab(text: "تكليفات"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ===== صفحة المحاضرات =====
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                TextField(
                  controller: lectureNameController,
                  decoration: const InputDecoration(labelText: "اسم المحاضرة"),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: lectureTimeController,
                        decoration: const InputDecoration(labelText: "وقت المحاضرة"),
                        readOnly: true,
                        onTap: () => _pickTime(lectureTimeController),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.access_time),
                      onPressed: () => _pickTime(lectureTimeController),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (lectureNameController.text.isNotEmpty &&
                        lectureTimeController.text.isNotEmpty) {
                      final lecture = {
                        "name": lectureNameController.text,
                        "time": lectureTimeController.text
                      };

                      await DBService.insertLecture(lecture);

                      setState(() {
                        lectures.add(lecture);
                      });

                      // إشعار قبل 15 دقيقة
                      DateTime now = DateTime.now();
                      TimeOfDay t = TimeOfDay(
                          hour: int.parse(lectureTimeController.text.split(":")[0]),
                          minute: int.parse(lectureTimeController.text.split(":")[1]));
                      DateTime lectureDateTime = DateTime(
                          now.year, now.month, now.day, t.hour, t.minute);

                      NotificationService.scheduleNotification(
                        "محاضرتك قريبة 🎓",
                        lectureNameController.text,
                        lectureDateTime.subtract(const Duration(minutes: 15)),
                      );

                      lectureNameController.clear();
                      lectureTimeController.clear();
                    }
                  },
                  child: const Text("إضافة محاضرة"),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: lectures.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: const Icon(Icons.school, color: Colors.blue),
                        title: Text(lectures[index]["name"]!),
                        subtitle: Text("🕒 ${lectures[index]["time"]}"),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // ===== صفحة التكليفات =====
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                TextField(
                  controller: taskNameController,
                  decoration: const InputDecoration(labelText: "اسم التكليف"),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: taskDateController,
                        decoration:
                        const InputDecoration(labelText: "تاريخ التسليم"),
                        readOnly: true,
                        onTap: () => _pickDate(taskDateController),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () => _pickDate(taskDateController),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (taskNameController.text.isNotEmpty &&
                        taskDateController.text.isNotEmpty) {
                      final assignment = {
                        "name": taskNameController.text,
                        "date": taskDateController.text
                      };

                      await DBService.insertAssignment(assignment);

                      setState(() {
                        assignments.add(assignment);
                      });

                      DateTime taskDate =
                      DateFormat('yyyy-MM-dd').parse(taskDateController.text);

                      NotificationService.scheduleNotification(
                          "موعد تسليم التكليف 📌",
                          "غدًا: ${taskNameController.text}",
                          taskDate.subtract(const Duration(days: 1)));

                      NotificationService.scheduleNotification(
                          "موعد تسليم التكليف 📌",
                          "اليوم: ${taskNameController.text}",
                          taskDate);

                      taskNameController.clear();
                      taskDateController.clear();
                    }
                  },
                  child: const Text("إضافة تكليف"),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    itemCount: assignments.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: const Icon(Icons.task, color: Colors.green),
                        title: Text(assignments[index]["name"]!),
                        subtitle: Text("📅 ${assignments[index]["date"]}"),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
