import 'package:flutter/material.dart';
import '../models/subject.dart';

class SubjectCardWidget extends StatelessWidget {
  final Subject subject;
  const SubjectCardWidget({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(subject.name),
      ),
    );
  }
}
