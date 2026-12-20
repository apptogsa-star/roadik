/// Warm shares return to the existing thread. No messages are sent here.
class ChatLocationReturnTarget {
  static final _targets = <Object, _Target>{};

  static void attach(
    Object owner,
    String reference,
    Future<bool> Function(String) receive,
  ) {
    _targets[owner] = _Target(reference, receive);
  }

  static void detach(Object owner) => _targets.remove(owner);

  static Future<bool> deliver(String? reference, String message) async {
    if (reference == null || reference.isEmpty) return false;
    for (final target in _targets.values.toList().reversed) {
      if (target.reference == reference && await target.receive(message)) {
        return true;
      }
    }
    return false;
  }
}

class _Target {
  const _Target(this.reference, this.receive);
  final String reference;
  final Future<bool> Function(String) receive;
}
