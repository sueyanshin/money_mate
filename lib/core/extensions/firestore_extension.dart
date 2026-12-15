import 'dart:async';

extension FirestoreOfflineWriteX<T> on Future<T> {
  Future<T?> withOfflineSupport({
    Duration timeout = const Duration(seconds: 2),
  }) async {
    try {
      return await this.timeout(timeout);
    } on TimeoutException {
      return null;
    }
  }
}
