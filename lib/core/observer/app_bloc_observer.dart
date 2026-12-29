import 'dart:collection';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

class BlocLogEntry {
  final DateTime timestamp;
  final String blocName;
  final String kind; // EVENT, CHANGE, TRANSITION, ERROR
  final String message;

  const BlocLogEntry({
    required this.timestamp,
    required this.blocName,
    required this.kind,
    required this.message,
  });
}

/// Global observer recording every event, transition, and error across all labs.
class AppBlocObserver extends BlocObserver {
  final ListQueue<BlocLogEntry> _entries = ListQueue<BlocLogEntry>();
  final ValueNotifier<int> revision = ValueNotifier<int>(0);
  static const int maxEntries = 60;

  List<BlocLogEntry> get entries => _entries.toList(growable: false);

  void _add(BlocLogEntry entry) {
    _entries.addFirst(entry);
    while (_entries.length > maxEntries) {
      _entries.removeLast();
    }
    revision.value++;
  }

  void clear() {
    _entries.clear();
    revision.value++;
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    _add(
      BlocLogEntry(
        timestamp: DateTime.now(),
        blocName: bloc.runtimeType.toString(),
        kind: 'EVENT',
        message: event.toString(),
      ),
    );
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (bloc is Cubit) {
      _add(
        BlocLogEntry(
          timestamp: DateTime.now(),
          blocName: bloc.runtimeType.toString(),
          kind: 'CHANGE',
          message: '${change.currentState} -> ${change.nextState}',
        ),
      );
    }
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    _add(
      BlocLogEntry(
        timestamp: DateTime.now(),
        blocName: bloc.runtimeType.toString(),
        kind: 'TRANSITION',
        message:
            '${transition.event.runtimeType}: ${transition.currentState.runtimeType} -> ${transition.nextState.runtimeType}',
      ),
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    _add(
      BlocLogEntry(
        timestamp: DateTime.now(),
        blocName: bloc.runtimeType.toString(),
        kind: 'ERROR',
        message: error.toString(),
      ),
    );
  }
}
