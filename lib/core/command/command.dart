import 'package:signals/signals.dart';

import '../result/failure.dart';
import '../result/result.dart';

typedef CommandAction0<T> = Future<Result<T>> Function();
typedef CommandAction1<T, A> = Future<Result<T>> Function(A arg);

abstract class CommandBase {
  final Signal<bool> _running = signal(false);
  final Signal<Failure?> _error = signal(null);
  final Signal<bool> _completed = signal(false);

  ReadonlySignal<bool> get running => _running;
  ReadonlySignal<Failure?> get error => _error;
  ReadonlySignal<bool> get completed => _completed;

  void clearError() => _error.value = null;
}

class Command0<T> extends CommandBase {
  Command0(this._action);
  final CommandAction0<T> _action;

  Future<Result<T>?> execute() async {
    if (_running.value) return null;
    _running.value = true;
    _error.value = null;
    _completed.value = false;
    try {
      final result = await _action();
      if (result.isFailure) {
        _error.value = result.failureOrNull;
      }
      _completed.value = true;
      return result;
    } finally {
      _running.value = false;
    }
  }
}

class Command1<T, A> extends CommandBase {
  Command1(this._action);
  final CommandAction1<T, A> _action;

  Future<Result<T>?> execute(A arg) async {
    if (_running.value) return null;
    _running.value = true;
    _error.value = null;
    _completed.value = false;
    try {
      final result = await _action(arg);
      if (result.isFailure) {
        _error.value = result.failureOrNull;
      }
      _completed.value = true;
      return result;
    } finally {
      _running.value = false;
    }
  }
}
