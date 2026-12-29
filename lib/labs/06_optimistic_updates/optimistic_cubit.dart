import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

class PostItem extends Equatable {
  final int id;
  final String title;
  final bool liked;
  final int likes;

  const PostItem({
    required this.id,
    required this.title,
    required this.liked,
    required this.likes,
  });

  PostItem copyWith({bool? liked, int? likes}) => PostItem(
        id: id,
        title: title,
        liked: liked ?? this.liked,
        likes: likes ?? this.likes,
      );

  @override
  List<Object?> get props => [id, title, liked, likes];
}

class OptimisticState extends Equatable {
  final List<PostItem> posts;
  final bool simulateFailure;
  final String? snackMessage;

  const OptimisticState({
    required this.posts,
    this.simulateFailure = false,
    this.snackMessage,
  });

  OptimisticState copyWith({
    List<PostItem>? posts,
    bool? simulateFailure,
    String? Function()? snackMessage,
  }) =>
      OptimisticState(
        posts: posts ?? this.posts,
        simulateFailure: simulateFailure ?? this.simulateFailure,
        snackMessage: snackMessage != null ? snackMessage() : this.snackMessage,
      );

  @override
  List<Object?> get props => [posts, simulateFailure, snackMessage];
}

/// Immediately flips UI state before awaiting server, rolling back on error.
class OptimisticFeedCubit extends Cubit<OptimisticState> {
  OptimisticFeedCubit()
      : super(
          const OptimisticState(
            posts: [
              PostItem(
                  id: 1,
                  title: 'Understanding bloc_concurrency',
                  liked: false,
                  likes: 42),
              PostItem(
                  id: 2,
                  title: 'Dart 3 Exhaustive Sealed States',
                  liked: true,
                  likes: 89),
              PostItem(
                  id: 3,
                  title: 'Clean Architecture with Flutter BLoC',
                  liked: false,
                  likes: 61),
            ],
          ),
        );

  void toggleSimulateFailure(bool value) {
    emit(state.copyWith(simulateFailure: value, snackMessage: () => null));
  }

  Future<void> toggleLike(int postId) async {
    final previous = state.posts;
    final optimistic = previous.map((p) {
      if (p.id != postId) return p;
      final nextLiked = !p.liked;
      return p.copyWith(
          liked: nextLiked, likes: p.likes + (nextLiked ? 1 : -1));
    }).toList();

    emit(state.copyWith(posts: optimistic, snackMessage: () => null));
    await Future<void>.delayed(const Duration(milliseconds: 450));

    if (state.simulateFailure) {
      emit(state.copyWith(
        posts: previous,
        snackMessage: () =>
            'Network error — rolled back Post #$postId cleanly.',
      ));
    } else {
      emit(state.copyWith(
        snackMessage: () => 'Synced Post #$postId with server.',
      ));
    }
  }
}
