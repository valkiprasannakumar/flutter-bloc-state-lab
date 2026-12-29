import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

/// Shared Repository emitting auth state as a broadcast stream.
/// Decouples AuthBloc and CartCubit cleanly (best practice over direct BLoC references).
class SessionRepository {
  final _controller = StreamController<String?>.broadcast();
  String? _user;

  String? get currentUser => _user;
  Stream<String?> get userStream => _controller.stream;

  void signIn(String name) {
    _user = name;
    _controller.add(name);
  }

  void signOut() {
    _user = null;
    _controller.add(null);
  }

  void dispose() => _controller.close();
}

class SessionCubit extends Cubit<String?> {
  final SessionRepository _repo;
  SessionCubit(this._repo) : super(_repo.currentUser);

  void signIn(String name) {
    _repo.signIn(name);
    emit(name);
  }

  void signOut() {
    _repo.signOut();
    emit(null);
  }
}

class CartSummaryState extends Equatable {
  final List<String> items;
  final String ownerLabel;

  const CartSummaryState({
    this.items = const [],
    this.ownerLabel = 'Guest',
  });

  @override
  List<Object?> get props => [items, ownerLabel];
}

class CartSummaryCubit extends Cubit<CartSummaryState> {
  late final StreamSubscription<String?> _sub;

  CartSummaryCubit(SessionRepository repo) : super(const CartSummaryState()) {
    _sub = repo.userStream.listen((user) {
      if (user == null) {
        emit(const CartSummaryState(
            items: [], ownerLabel: 'Guest (cleared on sign-out)'));
      } else {
        emit(CartSummaryState(items: state.items, ownerLabel: user));
      }
    });
  }

  void addItem(String item) {
    emit(CartSummaryState(
        items: [...state.items, item], ownerLabel: state.ownerLabel));
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
