import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

/// Simple state handled cleanly with Cubit (direct method calls).
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  void increment() => emit(state + 1);
  void decrement() => emit(state - 1);
  void reset() => emit(0);
}

sealed class CounterEvent extends Equatable {
  const CounterEvent();
  @override
  List<Object?> get props => [];
}

final class CounterIncremented extends CounterEvent {
  final int step;
  const CounterIncremented([this.step = 1]);
  @override
  List<Object?> get props => [step];
}

final class CounterDecremented extends CounterEvent {
  const CounterDecremented();
}

final class CounterReset extends CounterEvent {
  const CounterReset();
}

/// Full BLoC version: ideal when you want event traceability & transformers.
class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0) {
    on<CounterIncremented>((event, emit) => emit(state + event.step));
    on<CounterDecremented>((event, emit) => emit(state - 1));
    on<CounterReset>((event, emit) => emit(0));
  }
}
