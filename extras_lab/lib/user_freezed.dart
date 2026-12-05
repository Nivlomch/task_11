import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_freezed.freezed.dart';

@freezed
class UserState with _$UserState {
  const factory UserState.loaded({required int id, required String name}) = Loaded;
  const factory UserState.empty() = Empty;
}
