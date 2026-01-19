import 'dart:async';
import 'dart:io';

class NetworkService {
  static Stream<bool> get internetStream async* {
    while (true) {
      try {
        final result = await InternetAddress.lookup("google.com");
        yield result.isNotEmpty;
      } catch (_) {
        yield false;
      }
      await Future.delayed(const Duration(seconds: 2));
    }
  }
}
