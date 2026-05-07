import 'package:flutter/material.dart';
import '../models/study_session.dart';

class SessionCardWidget extends StatelessWidget {
  final StudySession session;
  const SessionCardWidget({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('Session: \${session.durationMinutes} mins'),
      ),
    );
  }
}
