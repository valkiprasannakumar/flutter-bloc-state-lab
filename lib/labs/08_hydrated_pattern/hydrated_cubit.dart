import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

class PreferencesState extends Equatable {
  final bool compactMode;
  final int fontSize;
  final String accentName;

  const PreferencesState({
    this.compactMode = false,
    this.fontSize = 15,
    this.accentName = 'Indigo',
  });

  Map<String, dynamic> toJson() => {
        'compactMode': compactMode,
        'fontSize': fontSize,
        'accentName': accentName,
      };

  factory PreferencesState.fromJson(Map<String, dynamic> json) =>
      PreferencesState(
        compactMode: json['compactMode'] as bool? ?? false,
        fontSize: json['fontSize'] as int? ?? 15,
        accentName: json['accentName'] as String? ?? 'Indigo',
      );

  PreferencesState copyWith({
    bool? compactMode,
    int? fontSize,
    String? accentName,
  }) =>
      PreferencesState(
        compactMode: compactMode ?? this.compactMode,
        fontSize: fontSize ?? this.fontSize,
        accentName: accentName ?? this.accentName,
      );

  @override
  List<Object?> get props => [compactMode, fontSize, accentName];
}

/// Demonstrates deterministic JSON hydration/restoration contract used by `hydrated_bloc`.
class PersistedPrefsCubit extends Cubit<PreferencesState> {
  String _snapshotJson = '';

  PersistedPrefsCubit() : super(const PreferencesState()) {
    _snapshotJson = jsonEncode(state.toJson());
  }

  String get lastSavedJson => _snapshotJson;

  void _persist() {
    _snapshotJson = jsonEncode(state.toJson());
  }

  void toggleCompact(bool value) {
    emit(state.copyWith(compactMode: value));
    _persist();
  }

  void setFontSize(int size) {
    emit(state.copyWith(fontSize: size.clamp(12, 22)));
    _persist();
  }

  void setAccent(String accent) {
    emit(state.copyWith(accentName: accent));
    _persist();
  }

  void simulateCrashReset() {
    emit(const PreferencesState());
  }

  void restoreFromJsonSnapshot() {
    if (_snapshotJson.isEmpty) return;
    final map = jsonDecode(_snapshotJson) as Map<String, dynamic>;
    emit(PreferencesState.fromJson(map));
  }
}
