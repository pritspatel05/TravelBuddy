import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

class ReportsAdminPage extends StatelessWidget {
  ReportsAdminPage({super.key});

  final DatabaseReference reportDb = FirebaseDatabase.instance.ref("reports");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF1F6FF),
      body: StreamBuilder<DatabaseEvent>(
        stream: reportDb.onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text("No reports found"));
          }

          final Map data = snapshot.data!.snapshot.value as Map;
          final reports = data.entries.toList().reversed.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final item = reports[index].value as Map;

              return ReportCard(
                message: item["message"] ?? "",
                userName: item["userName"] ?? "Unknown User",
                userEmail: item["userEmail"] ?? "unknown@email",
                time: item["reportedAt"] ?? "",
                status: item["status"] ?? "pending",
              );
            },
          );
        },
      ),
    );
  }
}

class ReportCard extends StatelessWidget {
  final String message;
  final String userName;
  final String userEmail;
  final String time;
  final String status;

  const ReportCard({
    required this.message,
    required this.userName,
    required this.userEmail,
    required this.time,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = status == "pending";
    final formattedTime = formatTime(time);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xff2196F3),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        userEmail,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        formattedTime,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                Chip(
                  label: Text(
                    status.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: isPending ? Colors.orange : Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // MESSAGE
            Text(message, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  String formatTime(String isoTime) {
    if (isoTime.isEmpty) return "";

    final date = DateTime.parse(isoTime);
    final diff = DateTime.now().difference(date);

    if (diff.inMinutes < 1) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes} min ago";
    if (diff.inHours < 24) return "${diff.inHours} hours ago";
    if (diff.inDays < 7) return "${diff.inDays} days ago";

    return DateFormat("dd MMM yyyy, hh:mm a").format(date);
  }
}
