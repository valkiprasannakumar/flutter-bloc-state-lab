import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

enum ConcurrencyMode { concurrent, sequential, droppable, restartable }

sealed class JobEvent extends Equatable {
  final int jobId;
  const JobEvent(this.jobId);
  @override
  List<Object?> get props => [jobId];
}

final class JobSubmitted extends JobEvent {
  const JobSubmitted(super.jobId);
}

final class JobCleared extends JobEvent {
  const JobCleared() : super(0);
}

class ConcurrencyState extends Equatable {
  final List<String> logs;
  final int activeCount;

  const ConcurrencyState({this.logs = const [], this.activeCount = 0});

  ConcurrencyState copyWith({List<String>? logs, int? activeCount}) =>
      ConcurrencyState(
        logs: logs ?? this.logs,
        activeCount: activeCount ?? this.activeCount,
      );

  @override
  List<Object?> get props => [logs, activeCount];
}

/// Interactive demo comparing all 4 `bloc_concurrency` event transformers.
class ConcurrencyDemoBloc extends Bloc<JobEvent, ConcurrencyState> {
  final ConcurrencyMode mode;

  ConcurrencyDemoBloc(this.mode) : super(const ConcurrencyState()) {
    final EventTransformer<JobSubmitted> transformer = switch (mode) {
      ConcurrencyMode.concurrent => concurrent(),
      ConcurrencyMode.sequential => sequential(),
      ConcurrencyMode.droppable => droppable(),
      ConcurrencyMode.restartable => restartable(),
    };
    on<JobSubmitted>(_onSubmitted, transformer: transformer);
    on<JobCleared>((event, emit) => emit(const ConcurrencyState()));
  }

  Future<void> _onSubmitted(
    JobSubmitted event,
    Emitter<ConcurrencyState> emit,
  ) async {
    emit(state.copyWith(
      activeCount: state.activeCount + 1,
      logs: ['START #${event.jobId} (${mode.name})', ...state.logs]
          .take(14)
          .toList(),
    ));
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (emit.isDone) return;
    emit(state.copyWith(
      activeCount: (state.activeCount - 1).clamp(0, 99),
      logs: ['DONE  #${event.jobId} (${mode.name})', ...state.logs]
          .take(14)
          .toList(),
    ));
  }
}
