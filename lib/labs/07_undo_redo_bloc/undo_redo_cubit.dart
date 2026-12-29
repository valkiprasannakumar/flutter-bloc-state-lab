import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

class EditorState extends Equatable {
  final List<String> items;
  final List<List<String>> undoStack;
  final List<List<String>> redoStack;

  const EditorState({
    this.items = const [],
    this.undoStack = const [],
    this.redoStack = const [],
  });

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  @override
  List<Object?> get props => [items, undoStack, redoStack];
}

/// Custom Replay/Undo-Redo stack pattern using immutable state snapshots.
class UndoRedoCubit extends Cubit<EditorState> {
  UndoRedoCubit()
      : super(const EditorState(items: ['Design BLoC', 'Write Tests']));

  void addItem(String label) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return;
    emit(EditorState(
      items: [...state.items, trimmed],
      undoStack: [...state.undoStack, state.items],
      redoStack: const [],
    ));
  }

  void removeLast() {
    if (state.items.isEmpty) return;
    emit(EditorState(
      items: state.items.sublist(0, state.items.length - 1),
      undoStack: [...state.undoStack, state.items],
      redoStack: const [],
    ));
  }

  void undo() {
    if (!state.canUndo) return;
    final previous = state.undoStack.last;
    emit(EditorState(
      items: previous,
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: [...state.redoStack, state.items],
    ));
  }

  void redo() {
    if (!state.canRedo) return;
    final next = state.redoStack.last;
    emit(EditorState(
      items: next,
      undoStack: [...state.undoStack, state.items],
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
    ));
  }
}
