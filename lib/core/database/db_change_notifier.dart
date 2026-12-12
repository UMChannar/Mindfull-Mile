import 'dart:async';

final class DbChangeNotifier {
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  Stream<String> get changes => _controller.stream;

  void notify(String table) {
    if (!_controller.isClosed) {
      _controller.add(table);
    }
  }

  Stream<void> watchTables(Set<String> tables) async* {
    yield null;
    await for (final table in _controller.stream) {
      if (tables.contains(table)) {
        yield null;
      }
    }
  }

  Future<void> dispose() => _controller.close();
}
