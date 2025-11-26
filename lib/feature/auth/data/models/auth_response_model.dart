import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';
import 'session_model.dart';

part 'auth_response_model.freezed.dart';
part 'auth_response_model.g.dart';

@freezed
abstract class AuthResponseModel with _$AuthResponseModel {
  const factory AuthResponseModel({
    String? message,
    UserModel? user,
    SessionModel? session,
    String? token, // Session token for better-auth
  }) = _AuthResponseModel;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseModelFromJson(json);
}
