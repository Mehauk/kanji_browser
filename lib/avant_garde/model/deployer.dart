import 'dart:async';

class Deployer<T> {
  Stream<T> Function() reFill;
  void Function() onEmpty;

  Deployer({required this.reFill, required this.onEmpty});

  List<T> _objects = [];

  T? _lastT;

  void add(T t) => _objects.add(t);
  void clear() => _objects.clear();

  Future<void> populateStream() async {
    clear();
    Stream<T> objectStream = reFill();
    await for (final T t in objectStream) {
      add(t);
    }
  }

  Future<T> getNext() async {
    if (_objects.isEmpty) {
      await populateStream();
      onEmpty();
    }

    // Still Empty
    if (_objects.isEmpty) return _lastT!;

    T t = _objects.first;
    _objects.removeAt(0);

    _lastT = t;
    return t;
  }
}

class NotErrorJustLoading extends Error {}
