import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/observer/app_bloc_observer.dart';
import 'labs/01_counter_cubit_vs_bloc/counter_cubit_bloc.dart';
import 'labs/02_search_debounce/search_bloc.dart';
import 'labs/03_infinite_pagination/pagination_bloc.dart';
import 'labs/04_concurrency_transformers/concurrency_bloc.dart';
import 'labs/05_form_validation_bloc/form_bloc.dart';
import 'labs/06_optimistic_updates/optimistic_cubit.dart';
import 'labs/07_undo_redo_bloc/undo_redo_cubit.dart';
import 'labs/08_hydrated_pattern/hydrated_cubit.dart';
import 'labs/09_bloc_to_bloc_comms/repo_stream_comms.dart';
import 'labs/11_sealed_states_dart3/sealed_states_cubit.dart';

class CounterLabView extends StatelessWidget {
  const CounterLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        SizedBox(
          width: 340,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: BlocBuilder<CounterCubit, int>(
                builder: (context, count) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Chip(label: Text('Cubit (Method Driven)')),
                    const SizedBox(height: 12),
                    Text('$count',
                        style: const TextStyle(
                            fontSize: 44, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        FilledButton.tonal(
                          onPressed: () =>
                              context.read<CounterCubit>().decrement(),
                          child: const Text('-1'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () =>
                              context.read<CounterCubit>().increment(),
                          child: const Text('+1'),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => context.read<CounterCubit>().reset(),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 340,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: BlocBuilder<CounterBloc, int>(
                builder: (context, count) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Chip(label: Text('BLoC (Event Driven)')),
                    const SizedBox(height: 12),
                    Text('$count',
                        style: const TextStyle(
                            fontSize: 44, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        FilledButton.tonal(
                          onPressed: () => context
                              .read<CounterBloc>()
                              .add(const CounterDecremented()),
                          child: const Text('-1'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => context
                              .read<CounterBloc>()
                              .add(const CounterIncremented(2)),
                          child: const Text('+2 Event'),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => context
                              .read<CounterBloc>()
                              .add(const CounterReset()),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SearchLabView extends StatelessWidget {
  const SearchLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Try typing "bloc", "dart", or "clean"...',
            border: OutlineInputBorder(),
          ),
          onChanged: (q) =>
              context.read<SearchBloc>().add(SearchQueryChanged(q)),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: BlocBuilder<SearchBloc, SearchState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status: ${state.status.name.toUpperCase()} · Simulated API calls: ${state.apiCalls}',
                  style: const TextStyle(color: Color(0xFF8B949E)),
                ),
                const SizedBox(height: 8),
                if (state.status == SearchStatus.loading)
                  const LinearProgressIndicator(),
                Expanded(
                  child: ListView(
                    children: [
                      for (final item in state.results)
                        Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: const Icon(Icons.code_rounded,
                                color: Color(0xFF3FB950)),
                            title: Text(item),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PaginationLabView extends StatelessWidget {
  const PaginationLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PaginationBloc, PaginationState>(
      builder: (context, state) => Column(
        children: [
          Row(
            children: [
              Text(
                  'Loaded ${state.items.length} items (Page ${state.page}/${PaginationBloc.maxPages})'),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () => context
                    .read<PaginationBloc>()
                    .add(const PaginationRefreshed()),
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: state.hasReachedMax
                    ? null
                    : () =>
                        context.read<PaginationBloc>().add(const PageFetched()),
                icon: const Icon(Icons.add),
                label: const Text('Fetch Next Page'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: state.items.length,
              itemBuilder: (_, i) => Card(
                margin: const EdgeInsets.symmetric(vertical: 3),
                child: ListTile(dense: true, title: Text(state.items[i])),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ConcurrencyLabView extends StatefulWidget {
  const ConcurrencyLabView({super.key});

  @override
  State<ConcurrencyLabView> createState() => _ConcurrencyLabViewState();
}

class _ConcurrencyLabViewState extends State<ConcurrencyLabView> {
  ConcurrencyMode _mode = ConcurrencyMode.concurrent;
  late ConcurrencyDemoBloc _bloc = ConcurrencyDemoBloc(_mode);
  int _nextId = 1;

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  void _switchMode(ConcurrencyMode mode) {
    _bloc.close();
    setState(() {
      _mode = mode;
      _nextId = 1;
      _bloc = ConcurrencyDemoBloc(mode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final m in ConcurrencyMode.values)
              ChoiceChip(
                label: Text(m.name),
                selected: m == _mode,
                onSelected: (_) => _switchMode(m),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            FilledButton.icon(
              onPressed: () {
                _bloc.add(JobSubmitted(_nextId++));
                _bloc.add(JobSubmitted(_nextId++));
                _bloc.add(JobSubmitted(_nextId++));
              },
              icon: const Icon(Icons.bolt),
              label: const Text('Fire 3 Rapid Events'),
            ),
            const SizedBox(width: 10),
            TextButton(
              onPressed: () => _bloc.add(const JobCleared()),
              child: const Text('Clear Log'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: BlocBuilder<ConcurrencyDemoBloc, ConcurrencyState>(
            bloc: _bloc,
            builder: (_, state) => Card(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  Text(
                    'Active workers: ${state.activeCount}',
                    style: const TextStyle(
                        color: Color(0xFFBC8CFF), fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  for (final line in state.logs)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        line,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: line.startsWith('DONE')
                              ? const Color(0xFF3FB950)
                              : const Color(0xFF79C0FF),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class FormLabView extends StatelessWidget {
  const FormLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 440,
      child: BlocBuilder<LoginFormBloc, LoginFormState>(
        builder: (context, state) => Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Email',
                    errorText: state.emailError,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) =>
                      context.read<LoginFormBloc>().add(EmailChanged(v)),
                ),
                const SizedBox(height: 14),
                TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    errorText: state.passwordError,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) =>
                      context.read<LoginFormBloc>().add(PasswordChanged(v)),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed:
                      state.isValid && state.status != FormStatus.submitting
                          ? () => context
                              .read<LoginFormBloc>()
                              .add(const FormSubmitted())
                          : null,
                  child: Text(switch (state.status) {
                    FormStatus.editing => 'Sign In',
                    FormStatus.submitting => 'Submitting...',
                    FormStatus.submitted => 'Submitted Successfully ✓',
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OptimisticLabView extends StatelessWidget {
  const OptimisticLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OptimisticFeedCubit, OptimisticState>(
      listenWhen: (p, c) =>
          p.snackMessage != c.snackMessage && c.snackMessage != null,
      listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(state.snackMessage!),
            duration: const Duration(seconds: 2)),
      ),
      builder: (context, state) => Column(
        children: [
          SwitchListTile(
            title:
                const Text('Simulate server failure (demonstrates rollback)'),
            value: state.simulateFailure,
            onChanged: (v) =>
                context.read<OptimisticFeedCubit>().toggleSimulateFailure(v),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final post in state.posts)
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    child: ListTile(
                      title: Text(post.title),
                      trailing: TextButton.icon(
                        onPressed: () => context
                            .read<OptimisticFeedCubit>()
                            .toggleLike(post.id),
                        icon: Icon(
                          post.liked ? Icons.favorite : Icons.favorite_border,
                          color: post.liked ? const Color(0xFFF778BA) : null,
                        ),
                        label: Text('${post.likes}'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class UndoRedoLabView extends StatelessWidget {
  const UndoRedoLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UndoRedoCubit, EditorState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => context
                    .read<UndoRedoCubit>()
                    .addItem('Task #${state.items.length + 1}'),
                icon: const Icon(Icons.add),
                label: const Text('Add Item'),
              ),
              OutlinedButton.icon(
                onPressed: state.canUndo
                    ? () => context.read<UndoRedoCubit>().undo()
                    : null,
                icon: const Icon(Icons.undo),
                label: Text('Undo (${state.undoStack.length})'),
              ),
              OutlinedButton.icon(
                onPressed: state.canRedo
                    ? () => context.read<UndoRedoCubit>().redo()
                    : null,
                icon: const Icon(Icons.redo),
                label: Text('Redo (${state.redoStack.length})'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final item in state.items) Chip(label: Text(item))],
          ),
        ],
      ),
    );
  }
}

class HydratedLabView extends StatelessWidget {
  const HydratedLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PersistedPrefsCubit, PreferencesState>(
      builder: (context, state) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Compact layout'),
                value: state.compactMode,
                onChanged: (v) =>
                    context.read<PersistedPrefsCubit>().toggleCompact(v),
              ),
              Row(
                children: [
                  Text('Font size: ${state.fontSize}px'),
                  Slider(
                    value: state.fontSize.toDouble(),
                    min: 12,
                    max: 22,
                    divisions: 10,
                    onChanged: (v) => context
                        .read<PersistedPrefsCubit>()
                        .setFontSize(v.round()),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => context
                        .read<PersistedPrefsCubit>()
                        .simulateCrashReset(),
                    child: const Text('Simulate Reset'),
                  ),
                  FilledButton(
                    onPressed: () => context
                        .read<PersistedPrefsCubit>()
                        .restoreFromJsonSnapshot(),
                    child: const Text('Restore Snapshot'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Persisted JSON: ${context.read<PersistedPrefsCubit>().lastSavedJson}',
                style: const TextStyle(
                    fontFamily: 'monospace', color: Color(0xFF56D364)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CommsLabView extends StatelessWidget {
  const CommsLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        SizedBox(
          width: 320,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: BlocBuilder<SessionCubit, String?>(
                builder: (context, user) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('SessionCubit (Publisher)',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Active user: ${user ?? "Signed out"}'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        FilledButton(
                          onPressed: () =>
                              context.read<SessionCubit>().signIn('Prasanna'),
                          child: const Text('Sign In'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () =>
                              context.read<SessionCubit>().signOut(),
                          child: const Text('Sign Out'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 360,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: BlocBuilder<CartSummaryCubit, CartSummaryState>(
                builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CartSummaryCubit (Subscriber)',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Owner: ${state.ownerLabel}'),
                    Text('Items: ${state.items.length}'),
                    const SizedBox(height: 10),
                    FilledButton.tonal(
                      onPressed: () => context
                          .read<CartSummaryCubit>()
                          .addItem('Flutter Book'),
                      child: const Text('Add Cart Item'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SealedStatesLabView extends StatelessWidget {
  const SealedStatesLabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => context.read<ProfileSealedCubit>().reset(),
              child: const Text('Idle'),
            ),
            FilledButton.tonal(
              onPressed: () => context.read<ProfileSealedCubit>().showLoading(),
              child: const Text('Loading'),
            ),
            FilledButton(
              onPressed: () => context.read<ProfileSealedCubit>().loadSuccess(),
              child: const Text('Loaded'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => context.read<ProfileSealedCubit>().loadFailure(),
              icon: const Icon(Icons.error_outline),
              label: const Text('Error (401)'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        BlocBuilder<ProfileSealedCubit, ProfileLoadState>(
          builder: (_, state) => Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: switch (state) {
                ProfileIdle() => const Text(
                    'Tap a button above to transition the sealed state.'),
                ProfileLoading() => const Row(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 14),
                      Text('Fetching profile securely...'),
                    ],
                  ),
                ProfileLoaded(:final name, :final yearsExp, :final skills) =>
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      Text('$yearsExp years Flutter experience'),
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, children: [
                        for (final s in skills) Chip(label: Text(s))
                      ]),
                    ],
                  ),
                ProfileError(:final message, :final statusCode) => Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Color(0xFFFF7B72)),
                      const SizedBox(width: 10),
                      Text('HTTP $statusCode — $message',
                          style: const TextStyle(color: Color(0xFFFF7B72))),
                    ],
                  ),
              },
            ),
          ),
        ),
      ],
    );
  }
}

class ObserverPanel extends StatelessWidget {
  final AppBlocObserver observer;
  final bool expanded;

  const ObserverPanel(
      {super.key, required this.observer, required this.expanded});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF010409),
        border: Border(top: BorderSide(color: Color(0xFF30363D))),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.terminal, size: 15, color: Color(0xFF3FB950)),
                const SizedBox(width: 8),
                const Text(
                  'Live BlocObserver Stream',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B949E)),
                ),
                const Spacer(),
                TextButton(
                  onPressed: observer.clear,
                  child: const Text('Clear', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: observer.revision,
              builder: (_, __, ___) {
                final list = observer.entries;
                if (list.isEmpty) {
                  return const Center(
                    child: Text(
                      'Interact with any lab to watch events & state transitions in real time.',
                      style: TextStyle(color: Color(0xFF6E7681), fontSize: 12),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final e = list[i];
                    final col = switch (e.kind) {
                      'EVENT' => const Color(0xFF79C0FF),
                      'TRANSITION' => const Color(0xFF3FB950),
                      'ERROR' => const Color(0xFFFF7B72),
                      _ => const Color(0xFFD29922),
                    };
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 1.5),
                      child: Text(
                        '[${e.kind}] ${e.blocName} · ${e.message}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11.5,
                            color: col),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
