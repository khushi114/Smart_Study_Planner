import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../models/study_session.dart';
import '../main.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    
    Hive.registerAdapter(SubjectAdapter());
    Hive.registerAdapter(TopicAdapter());
    Hive.registerAdapter(StudySessionAdapter());
    
    await Hive.openBox<Subject>('subjects');
    await Hive.openBox<Topic>('topics');
    await Hive.openBox<StudySession>('sessions');
  }

  static Box<Subject> get _subjects => Hive.box<Subject>('subjects');
  static Box<Topic> get _topics => Hive.box<Topic>('topics');
  static Box<StudySession> get _sessions => Hive.box<StudySession>('sessions');

  static void _handleError(dynamic e) {
    debugPrint('Hive Error: \$e');
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text('Storage Error: \$e'), backgroundColor: Colors.red),
    );
  }

  // Subject CRUD
  static List<Subject> getSubjects() {
    try { return _subjects.values.toList(); } 
    catch (e) { _handleError(e); return []; }
  }
  static void addSubject(Subject s) {
    try { _subjects.put(s.id, s); } catch (e) { _handleError(e); }
  }
  static void updateSubject(Subject s) {
    try { _subjects.put(s.id, s); } catch (e) { _handleError(e); }
  }
  static void deleteSubject(String id) {
    try { _subjects.delete(id); } catch (e) { _handleError(e); }
  }

  // Topic CRUD
  static List<Topic> getTopics() {
    try { return _topics.values.toList(); } 
    catch (e) { _handleError(e); return []; }
  }
  static void addTopic(Topic t) {
    try { _topics.put(t.id, t); } catch (e) { _handleError(e); }
  }
  static void updateTopic(Topic t) {
    try { _topics.put(t.id, t); } catch (e) { _handleError(e); }
  }
  static void deleteTopic(String id) {
    try { _topics.delete(id); } catch (e) { _handleError(e); }
  }

  // Session CRUD
  static List<StudySession> getSessions() {
    try { return _sessions.values.toList(); } 
    catch (e) { _handleError(e); return []; }
  }
  static void addSession(StudySession s) {
    try { _sessions.put(s.id, s); } catch (e) { _handleError(e); }
  }
  static void updateSession(StudySession s) {
    try { _sessions.put(s.id, s); } catch (e) { _handleError(e); }
  }
  static void deleteSession(String id) {
    try { _sessions.delete(id); } catch (e) { _handleError(e); }
  }
}
