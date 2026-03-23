import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:balr_mobile_app/core/utils/error_helpers.dart';
import '../../domain/entities/sign_in_request.dart';
import '../../domain/repositories/auth_repository.dart';
import 'sign_in_event.dart';
import 'sign_in_state.dart';

class SignInBloc extends Bloc<SignInEvent, SignInState> {
  final AuthRepository repository;

  SignInBloc({required this.repository}) : super(const SignInState()) {
    on<EmailChanged>((event, emit) {
      emit(state.copyWith(email: event.email, status: SignInStatus.initial, errorMessage: null));
    });

    on<PasswordChanged>((event, emit) {
      emit(state.copyWith(password: event.password, status: SignInStatus.initial, errorMessage: null));
    });

    on<SignInSubmitted>(_onSubmit);
  }

  Future<void> _onSubmit(SignInSubmitted event, Emitter<SignInState> emit) async {
    // Validate input from event
    if (event.email.trim().isEmpty || event.password.isEmpty || !event.email.contains('@')) {
      emit(state.copyWith(
        status: SignInStatus.failure,
        errorMessage: 'Please enter a valid email and password.',
      ));
      return;
    }

    emit(state.copyWith(
      email: event.email,
      password: event.password,
      status: SignInStatus.loading,
      errorMessage: null,
    ));

    try {
      final result = await repository.signIn(
        SignInRequest(email: event.email.trim(), password: event.password),
      );

      if (kDebugMode) {
        print('✅ Sign In: Success');
      }

      emit(state.copyWith(status: SignInStatus.success, token: result.token));
    } catch (e) {
      if (kDebugMode) {
        print('❌ Sign In: Failed');
      }

      final errorStr = e.toString();

      // Check for account pending deletion pattern: ACCOUNT_PENDING_DELETION:days:uuid
      if (errorStr.contains('ACCOUNT_PENDING_DELETION')) {
        final parts = errorStr.split('ACCOUNT_PENDING_DELETION:');
        if (parts.length > 1) {
          final data = parts[1].split(':');
          final daysLeft = int.tryParse(data[0]) ?? 30;

          emit(state.copyWith(
            status: SignInStatus.accountPendingDeletion,
            deletionDaysLeft: daysLeft,
          ));
          return;
        }
      }

      emit(state.copyWith(status: SignInStatus.failure, errorMessage: extractErrorMessage(e)));
    }
  }
}
