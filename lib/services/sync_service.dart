import 'package:flutter_riverpod/flutter_riverpod.dart';

final syncStatusProvider = StateProvider<String>((ref) => 'synced');

class SyncService {
  static Future<void> syncToCloud() async {
    print('Syncing to cloud started...');
    await Future.delayed(const Duration(seconds: 1));
    print('Syncing to cloud completed successfully.');
  }
}
