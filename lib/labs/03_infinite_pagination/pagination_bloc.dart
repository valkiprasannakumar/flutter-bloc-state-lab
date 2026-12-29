import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

sealed class PaginationEvent extends Equatable {
  const PaginationEvent();
  @override
  List<Object?> get props => [];
}

final class PageFetched extends PaginationEvent {
  const PageFetched();
}

final class PaginationRefreshed extends PaginationEvent {
  const PaginationRefreshed();
}

enum PaginationStatus { initial, loading, success, failure }

class PaginationState extends Equatable {
  final PaginationStatus status;
  final List<String> items;
  final int page;
  final bool hasReachedMax;
  final String? error;

  const PaginationState({
    this.status = PaginationStatus.initial,
    this.items = const [],
    this.page = 0,
    this.hasReachedMax = false,
    this.error,
  });

  PaginationState copyWith({
    PaginationStatus? status,
    List<String>? items,
    int? page,
    bool? hasReachedMax,
    String? error,
  }) =>
      PaginationState(
        status: status ?? this.status,
        items: items ?? this.items,
        page: page ?? this.page,
        hasReachedMax: hasReachedMax ?? this.hasReachedMax,
        error: error,
      );

  @override
  List<Object?> get props => [status, items, page, hasReachedMax, error];
}

/// Uses `droppable()` so rapid scroll events never trigger duplicate page calls.
class PaginationBloc extends Bloc<PaginationEvent, PaginationState> {
  static const int pageSize = 8;
  static const int maxPages = 4;

  PaginationBloc() : super(const PaginationState()) {
    on<PageFetched>(_onFetched, transformer: droppable());
    on<PaginationRefreshed>(_onRefreshed, transformer: restartable());
  }

  Future<void> _onFetched(
    PageFetched event,
    Emitter<PaginationState> emit,
  ) async {
    if (state.hasReachedMax) return;
    emit(state.copyWith(status: PaginationStatus.loading));
    await Future<void>.delayed(const Duration(milliseconds: 280));
    final nextPage = state.page + 1;
    final start = (nextPage - 1) * pageSize;
    final newItems = List.generate(
      pageSize,
      (i) => 'Feed Item #${start + i + 1} (Page $nextPage)',
    );
    emit(state.copyWith(
      status: PaginationStatus.success,
      items: [...state.items, ...newItems],
      page: nextPage,
      hasReachedMax: nextPage >= maxPages,
    ));
  }

  Future<void> _onRefreshed(
    PaginationRefreshed event,
    Emitter<PaginationState> emit,
  ) async {
    emit(const PaginationState());
    add(const PageFetched());
  }
}
