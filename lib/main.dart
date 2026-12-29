import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/observer/app_bloc_observer.dart';
import 'lab_views.dart';
import 'labs/01_counter_cubit_vs_bloc/counter_cubit_bloc.dart';
import 'labs/02_search_debounce/search_bloc.dart';
import 'labs/03_infinite_pagination/pagination_bloc.dart';
import 'labs/05_form_validation_bloc/form_bloc.dart';
import 'labs/06_optimistic_updates/optimistic_cubit.dart';
import 'labs/07_undo_redo_bloc/undo_redo_cubit.dart';
import 'labs/08_hydrated_pattern/hydrated_cubit.dart';
import 'labs/09_bloc_to_bloc_comms/repo_stream_comms.dart';
import 'labs/11_sealed_states_dart3/sealed_states_cubit.dart';

final appBlocObserver = AppBlocObserver();

void main() {
  Bloc.observer = appBlocObserver;
  runApp(const BlocStateLabApp());
}

class BlocStateLabApp extends StatelessWidget {
  const BlocStateLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionRepo = SessionRepository();
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SessionRepository>(create: (_) => sessionRepo),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CounterCubit()),
          BlocProvider(create: (_) => CounterBloc()),
          BlocProvider(create: (_) => SearchBloc()),
          BlocProvider(
              create: (_) => PaginationBloc()..add(const PageFetched())),
          BlocProvider(create: (_) => LoginFormBloc()),
          BlocProvider(create: (_) => OptimisticFeedCubit()),
          BlocProvider(create: (_) => UndoRedoCubit()),
          BlocProvider(create: (_) => PersistedPrefsCubit()),
          BlocProvider(
              create: (c) => SessionCubit(c.read<SessionRepository>())),
          BlocProvider(
              create: (c) => CartSummaryCubit(c.read<SessionRepository>())),
          BlocProvider(create: (_) => ProfileSealedCubit()),
        ],
        child: MaterialApp(
          title: 'Flutter BLoC State Lab',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF02569B),
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF0D1117),
            cardTheme: CardThemeData(
              color: const Color(0xFF161B22),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFF30363D)),
              ),
            ),
          ),
          home: const LabHomeScreen(),
        ),
      ),
    );
  }
}

class LabTopic {
  final String number;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Widget Function() builder;

  const LabTopic({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.builder,
  });
}

class LabHomeScreen extends StatefulWidget {
  const LabHomeScreen({super.key});

  @override
  State<LabHomeScreen> createState() => _LabHomeScreenState();
}

class _LabHomeScreenState extends State<LabHomeScreen> {
  int _selected = 0;

  late final List<LabTopic> _topics = [
    LabTopic(
      number: '01',
      title: 'Cubit vs BLoC',
      subtitle: 'Direct method calls vs event-driven traceability',
      icon: Icons.compare_arrows_rounded,
      accent: const Color(0xFF58A6FF),
      builder: () => const CounterLabView(),
    ),
    LabTopic(
      number: '02',
      title: 'Search Debounce',
      subtitle: 'rxdart debounceTime + switchMap cancellation',
      icon: Icons.search_rounded,
      accent: const Color(0xFF3FB950),
      builder: () => const SearchLabView(),
    ),
    LabTopic(
      number: '03',
      title: 'Infinite Pagination',
      subtitle: 'droppable() guards against duplicate page loads',
      icon: Icons.view_list_rounded,
      accent: const Color(0xFFD29922),
      builder: () => const PaginationLabView(),
    ),
    LabTopic(
      number: '04',
      title: 'Concurrency Transformers',
      subtitle: 'concurrent · sequential · droppable · restartable',
      icon: Icons.alt_route_rounded,
      accent: const Color(0xFFBC8CFF),
      builder: () => const ConcurrencyLabView(),
    ),
    LabTopic(
      number: '05',
      title: 'Form Validation BLoC',
      subtitle: 'Reactive field validation & submission states',
      icon: Icons.fact_check_rounded,
      accent: const Color(0xFFFF7B72),
      builder: () => const FormLabView(),
    ),
    LabTopic(
      number: '06',
      title: 'Optimistic Updates',
      subtitle: 'Instant UI toggle with automatic error rollback',
      icon: Icons.favorite_rounded,
      accent: const Color(0xFFF778BA),
      builder: () => const OptimisticLabView(),
    ),
    LabTopic(
      number: '07',
      title: 'Undo / Redo Replay',
      subtitle: 'Immutable snapshot history stacks',
      icon: Icons.undo_rounded,
      accent: const Color(0xFF79C0FF),
      builder: () => const UndoRedoLabView(),
    ),
    LabTopic(
      number: '08',
      title: 'Hydration Pattern',
      subtitle: 'JSON serialize, reset, and restore snapshot',
      icon: Icons.save_rounded,
      accent: const Color(0xFF56D364),
      builder: () => const HydratedLabView(),
    ),
    LabTopic(
      number: '09',
      title: 'BLoC-to-BLoC Comms',
      subtitle: 'Decoupled broadcast Repository stream',
      icon: Icons.hub_rounded,
      accent: const Color(0xFFE3B341),
      builder: () => const CommsLabView(),
    ),
    LabTopic(
      number: '10',
      title: 'Global BlocObserver',
      subtitle: 'Live EVENT · CHANGE · TRANSITION · ERROR inspector',
      icon: Icons.terminal_rounded,
      accent: const Color(0xFF39D353),
      builder: () => ObserverPanel(observer: appBlocObserver, expanded: true),
    ),
    LabTopic(
      number: '11',
      title: 'Dart 3 Sealed States',
      subtitle: 'Exhaustive switch expressions enforced by compiler',
      icon: Icons.shield_rounded,
      accent: const Color(0xFFA5D6FF),
      builder: () => const SealedStatesLabView(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final topic = _topics[_selected];

    final sidebar = Container(
      width: 290,
      decoration: const BoxDecoration(
        color: Color(0xFF161B22),
        border: Border(right: BorderSide(color: Color(0xFF30363D))),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
            alignment: Alignment.centerLeft,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bolt_rounded,
                        color: Color(0xFF58A6FF), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'BLoC State Lab',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  '11 topic-wise practice labs · Dart 3',
                  style: TextStyle(color: Color(0xFF8B949E), fontSize: 12),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFF30363D)),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              itemCount: _topics.length,
              itemBuilder: (_, i) {
                final t = _topics[i];
                final active = i == _selected;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: ListTile(
                    dense: true,
                    selected: active,
                    selectedTileColor: t.accent.withValues(alpha: 0.14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: active
                            ? t.accent.withValues(alpha: 0.5)
                            : Colors.transparent,
                      ),
                    ),
                    leading: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: t.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        t.number,
                        style: TextStyle(
                          color: t.accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(
                      t.title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    onTap: () => setState(() => _selected = i),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: wide
          ? null
          : AppBar(
              title: Text('${topic.number} · ${topic.title}'),
              backgroundColor: const Color(0xFF161B22),
            ),
      drawer: wide ? null : Drawer(child: sidebar),
      body: Row(
        children: [
          if (wide) sidebar,
          Expanded(
            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0D1117),
                    border:
                        Border(bottom: BorderSide(color: Color(0xFF30363D))),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: topic.accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(topic.icon, color: topic.accent, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lab ${topic.number}: ${topic.title}',
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              topic.subtitle,
                              style: const TextStyle(
                                  color: Color(0xFF8B949E), fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      if (wide)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF238636).withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF2EA043)),
                          ),
                          child: const Text(
                            'flutter_bloc 9',
                            style: TextStyle(
                                color: Color(0xFF3FB950), fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: topic.builder(),
                  ),
                ),
                if (wide && _selected != 9)
                  SizedBox(
                    height: 150,
                    child: ObserverPanel(
                        observer: appBlocObserver, expanded: false),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
