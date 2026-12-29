import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc_state_lab/labs/01_counter_cubit_vs_bloc/counter_cubit_bloc.dart';
import 'package:flutter_bloc_state_lab/labs/02_search_debounce/search_bloc.dart';
import 'package:flutter_bloc_state_lab/labs/03_infinite_pagination/pagination_bloc.dart';
import 'package:flutter_bloc_state_lab/labs/05_form_validation_bloc/form_bloc.dart';
import 'package:flutter_bloc_state_lab/labs/06_optimistic_updates/optimistic_cubit.dart';
import 'package:flutter_bloc_state_lab/labs/07_undo_redo_bloc/undo_redo_cubit.dart';
import 'package:flutter_bloc_state_lab/labs/08_hydrated_pattern/hydrated_cubit.dart';
import 'package:flutter_bloc_state_lab/labs/09_bloc_to_bloc_comms/repo_stream_comms.dart';
import 'package:flutter_bloc_state_lab/labs/11_sealed_states_dart3/sealed_states_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('01 CounterCubit & CounterBloc', () {
    blocTest<CounterCubit, int>(
      'emits [1, 2, 1, 0]',
      build: CounterCubit.new,
      act: (c) => c
        ..increment()
        ..increment()
        ..decrement()
        ..reset(),
      expect: () => [1, 2, 1, 0],
    );

    blocTest<CounterBloc, int>(
      'handles step events',
      build: CounterBloc.new,
      act: (b) => b
        ..add(const CounterIncremented(3))
        ..add(const CounterDecremented())
        ..add(const CounterReset()),
      expect: () => [3, 2, 0],
    );
  });

  group('02 SearchBloc (debounce + switchMap)', () {
    blocTest<SearchBloc, SearchState>(
      'debounces rapid typing into a single API call',
      build: () => SearchBloc(
        debounceDuration: const Duration(milliseconds: 20),
        simulatedLatency: const Duration(milliseconds: 10),
      ),
      act: (b) => b
        ..add(const SearchQueryChanged('d'))
        ..add(const SearchQueryChanged('da'))
        ..add(const SearchQueryChanged('dart')),
      wait: const Duration(milliseconds: 120),
      expect: () => [
        isA<SearchState>()
            .having((s) => s.status, 'status', SearchStatus.loading)
            .having((s) => s.query, 'query', 'dart'),
        isA<SearchState>()
            .having((s) => s.status, 'status', SearchStatus.success)
            .having((s) => s.apiCalls, 'apiCalls', 1)
            .having((s) => s.results.isNotEmpty, 'has results', true),
      ],
    );
  });

  group('03 PaginationBloc', () {
    blocTest<PaginationBloc, PaginationState>(
      'fetches first page once even with rapid droppable events',
      build: PaginationBloc.new,
      act: (b) => b
        ..add(const PageFetched())
        ..add(const PageFetched()),
      wait: const Duration(milliseconds: 350),
      verify: (b) {
        expect(b.state.page, 1);
        expect(b.state.items.length, PaginationBloc.pageSize);
      },
    );
  });

  group('05 LoginFormBloc', () {
    blocTest<LoginFormBloc, LoginFormState>(
      'validates email and password then submits',
      build: LoginFormBloc.new,
      act: (b) => b
        ..add(const EmailChanged('dev@flutter.dev'))
        ..add(const PasswordChanged('supersecret'))
        ..add(const FormSubmitted()),
      wait: const Duration(milliseconds: 560),
      expect: () => [
        isA<LoginFormState>().having((s) => s.emailError, 'emailError', isNull),
        isA<LoginFormState>()
            .having((s) => s.passwordError, 'passwordError', isNull)
            .having((s) => s.isValid, 'isValid', true),
        isA<LoginFormState>()
            .having((s) => s.status, 'submitting', FormStatus.submitting),
        isA<LoginFormState>()
            .having((s) => s.status, 'submitted', FormStatus.submitted),
      ],
    );
  });

  group('06 OptimisticFeedCubit', () {
    blocTest<OptimisticFeedCubit, OptimisticState>(
      'rolls back like count when simulateFailure is true',
      build: () => OptimisticFeedCubit()..toggleSimulateFailure(true),
      act: (c) => c.toggleLike(1),
      wait: const Duration(milliseconds: 520),
      verify: (c) {
        final post = c.state.posts.firstWhere((p) => p.id == 1);
        expect(post.liked, isFalse);
        expect(post.likes, 42);
      },
    );
  });

  group('07 UndoRedoCubit', () {
    blocTest<UndoRedoCubit, EditorState>(
      'supports add, undo, and redo snapshots',
      build: UndoRedoCubit.new,
      act: (c) => c
        ..addItem('Ship App')
        ..undo()
        ..redo(),
      verify: (c) {
        expect(c.state.items.last, 'Ship App');
        expect(c.state.canUndo, isTrue);
        expect(c.state.canRedo, isFalse);
      },
    );
  });

  group('08 PersistedPrefsCubit', () {
    blocTest<PersistedPrefsCubit, PreferencesState>(
      'restores snapshot after crash reset',
      build: PersistedPrefsCubit.new,
      act: (c) => c
        ..toggleCompact(true)
        ..setFontSize(18)
        ..simulateCrashReset()
        ..restoreFromJsonSnapshot(),
      verify: (c) {
        expect(c.state.compactMode, isTrue);
        expect(c.state.fontSize, 18);
      },
    );
  });

  group('09 Decoupled Repository Stream Comms', () {
    test('clears cart when session signs out via broadcast stream', () async {
      final repo = SessionRepository();
      final session = SessionCubit(repo);
      final cart = CartSummaryCubit(repo);

      session.signIn('Prasanna');
      cart.addItem('Dart Guide');
      await Future<void>.delayed(Duration.zero);
      expect(cart.state.ownerLabel, 'Prasanna');
      expect(cart.state.items, ['Dart Guide']);

      session.signOut();
      await Future<void>.delayed(Duration.zero);
      expect(cart.state.items, isEmpty);

      await cart.close();
      await session.close();
      repo.dispose();
    });
  });

  group('11 ProfileSealedCubit', () {
    blocTest<ProfileSealedCubit, ProfileLoadState>(
      'emits exhaustive sealed state lifecycle',
      build: ProfileSealedCubit.new,
      act: (c) => c
        ..showLoading()
        ..loadSuccess()
        ..loadFailure()
        ..reset(),
      expect: () => [
        isA<ProfileLoading>(),
        isA<ProfileLoaded>(),
        isA<ProfileError>(),
        isA<ProfileIdle>(),
      ],
    );
  });
}
