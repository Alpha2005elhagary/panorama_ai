import '../entities/entities.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository _repository;
  const GetCurrentUserUseCase(this._repository);

  Future<AppUser?> call() => _repository.getCurrentUser();
}

class CreateGoogleOAuthTokenUseCase {
  final AuthRepository _repository;
  const CreateGoogleOAuthTokenUseCase(this._repository);

  Future<String> call({
    required String successUrl,
    required String failureUrl,
  }) =>
      _repository.createGoogleOAuthTokenUrl(
        successUrl: successUrl,
        failureUrl: failureUrl,
      );
}

class CreateAppleOAuthTokenUseCase {
  final AuthRepository _repository;
  const CreateAppleOAuthTokenUseCase(this._repository);

  Future<String> call({
    required String successUrl,
    required String failureUrl,
  }) =>
      _repository.createAppleOAuthTokenUrl(
        successUrl: successUrl,
        failureUrl: failureUrl,
      );
}

class CreateSessionFromTokenUseCase {
  final AuthRepository _repository;
  const CreateSessionFromTokenUseCase(this._repository);

  Future<AppUser> call({
    required String tokenId,
    required String secret,
  }) =>
      _repository.createSessionFromToken(
        tokenId: tokenId,
        secret: secret,
      );
}

class SignInWithEmailUseCase {
  final AuthRepository _repository;
  const SignInWithEmailUseCase(this._repository);

  Future<AppUser> call({
    required String email,
    required String password,
  }) =>
      _repository.signInWithEmail(email: email, password: password);
}

class SignUpWithEmailUseCase {
  final AuthRepository _repository;
  const SignUpWithEmailUseCase(this._repository);

  Future<AppUser> call({
    required String name,
    required String email,
    required String password,
  }) =>
      _repository.signUpWithEmail(
        name: name,
        email: email,
        password: password,
      );
}

class RequestPasswordResetUseCase {
  final AuthRepository _repository;
  const RequestPasswordResetUseCase(this._repository);

  Future<void> call({required String email, required String url}) =>
      _repository.requestPasswordReset(email: email, url: url);
}

class ResetPasswordUseCase {
  final AuthRepository _repository;
  const ResetPasswordUseCase(this._repository);

  Future<void> call({
    required String userId,
    required String secret,
    required String password,
  }) =>
      _repository.resetPassword(
        userId: userId,
        secret: secret,
        password: password,
      );
}

class UpdateNameUseCase {
  final AuthRepository _repository;
  const UpdateNameUseCase(this._repository);

  Future<AppUser> call(String name) => _repository.updateName(name);
}

class SignOutUseCase {
  final AuthRepository _repository;
  const SignOutUseCase(this._repository);

  Future<void> call() => _repository.signOut();
}
