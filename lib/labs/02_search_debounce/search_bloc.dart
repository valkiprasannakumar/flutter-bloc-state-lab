import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:rxdart/rxdart.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

final class SearchQueryChanged extends SearchEvent {
  final String query;
  const SearchQueryChanged(this.query);
  @override
  List<Object?> get props => [query];
}

enum SearchStatus { initial, loading, success }

class SearchState extends Equatable {
  final SearchStatus status;
  final String query;
  final List<String> results;
  final int apiCalls;

  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.results = const [],
    this.apiCalls = 0,
  });

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<String>? results,
    int? apiCalls,
  }) =>
      SearchState(
        status: status ?? this.status,
        query: query ?? this.query,
        results: results ?? this.results,
        apiCalls: apiCalls ?? this.apiCalls,
      );

  @override
  List<Object?> get props => [status, query, results, apiCalls];
}

/// Uses rxdart `debounceTime` + `switchMap` so stale in-flight requests are canceled.
EventTransformer<E> debounceSwitchMap<E>(Duration duration) {
  return (events, mapper) => events.debounceTime(duration).switchMap(mapper);
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final Duration debounceDuration;
  final Duration simulatedLatency;

  static const List<String> catalog = [
    'BLoC Core',
    'Flutter BLoC',
    'BLoC Concurrency',
    'Hydrated BLoC',
    'Replay BLoC',
    'BLoC Test',
    'Dart 3 Sealed Classes',
    'Dart Records & Patterns',
    'Dart Isolates',
    'Clean Architecture',
    'Equatable',
    'GoRouter Deep Links',
    'CustomPainter Canvas',
    'Sliver Parallax',
    'RepaintBoundary Perf',
  ];

  SearchBloc({
    this.debounceDuration = const Duration(milliseconds: 300),
    this.simulatedLatency = const Duration(milliseconds: 220),
  }) : super(const SearchState()) {
    on<SearchQueryChanged>(
      _onQueryChanged,
      transformer: debounceSwitchMap(debounceDuration),
    );
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final q = event.query.trim();
    if (q.isEmpty) {
      emit(state.copyWith(
        status: SearchStatus.initial,
        query: '',
        results: const [],
      ));
      return;
    }

    emit(state.copyWith(status: SearchStatus.loading, query: q));
    await Future<void>.delayed(simulatedLatency);
    final matches = catalog
        .where((item) => item.toLowerCase().contains(q.toLowerCase()))
        .toList();
    emit(state.copyWith(
      status: SearchStatus.success,
      query: q,
      results: matches,
      apiCalls: state.apiCalls + 1,
    ));
  }
}
