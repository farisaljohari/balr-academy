import 'dart:async';

import 'package:balr_mobile_app/features/sign_up/domain/entities/signup_data.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/bloc/sign_up_event.dart';
import 'package:balr_mobile_app/features/sign_up/presentation/bloc/sign_up_state.dart';
import 'package:balr_mobile_app/core/utils/error_helpers.dart';
import 'package:bloc/bloc.dart';
import '../../domain/repositories/sign_up_repository.dart';

// Auto-login dependencies
import 'package:balr_mobile_app/features/sign_in/domain/repositories/auth_repository.dart';
import 'package:balr_mobile_app/features/sign_in/domain/entities/sign_in_request.dart';
import 'package:balr_mobile_app/services/storage/secure_storage_service.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  final SignUpRepository repo;
  final AuthRepository authRepo;
  Timer? _otpTimer;

  SignupBloc(this.repo, this.authRepo) : super(SignupState()) {
    on<SignupBackPressed>(_onBack);
    on<SignupNextPressed>(_onNext);
    on<SignupSetDob>((e, emit) => emit(state.copyWith(dob: e.dob)));
    on<SignupSetPosition>(
      (e, emit) => emit(state.copyWith(position: e.position)),
    );
    on<SignupSetGender>(
      (e, emit) => emit(state.copyWith(gender: e.gender)),
    );
    on<SignupSetCountry>(
      (e, emit) => emit(state.copyWith(country: e.country)),
    );
    on<SignupSubmitPressed>(_onSubmit);
    on<SignupSendOtp>(_onSendOtp);
    on<SignupResendOtp>(_onResendOtp);
    on<SignupOtpTick>(_onOtpTick);

    on<SignupStepValidityChanged>((e, emit) {
      emit(state.copyWith(isStepValid: e.isValid));
    });
  }
  void _onBack(SignupBackPressed e, Emitter<SignupState> emit) {
    if (state.step == 3) {
      // Going back from OTP step — cancel timer but preserve cooldown
      _otpTimer?.cancel();
    }
    final prev = (state.step > 0) ? state.step - 1 : 0;
    emit(state.copyWith(step: prev, error: null, isStepValid: false));
  }

  void _onNext(SignupNextPressed e, Emitter<SignupState> emit) {
    final next = (state.step < 2) ? state.step + 1 : 2; // 0→1→2
    emit(
      state.copyWith(
        step: next,
        dob: e.dob ?? state.dob,
        position: e.position ?? state.position,
        error: null,
        isStepValid: false,
      ),
    );
  }

  Future<void> _onSubmit(
    SignupSubmitPressed e,
    Emitter<SignupState> emit,
  ) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      await repo.createAccount(
        data: SignupData(
          email: e.email,
          password: e.password,
          fullName: e.fullName,
          dateOfBirth: e.dob.toString(),
          position: e.position,
          gender: e.gender,
          country: e.country,
          policyAgreement: true,
          otpCode: e.otpCode,
        ),
      );

      // Auto-login after successful account creation
      bool loginFailed = false;
      try {
        final result = await authRepo.signIn(
          SignInRequest(email: e.email, password: e.password),
        );

        // Persist tokens for authenticated requests
        await SecureStorageService.writeAccessToken(result.token);
        if (result.refreshToken != null && result.refreshToken!.isNotEmpty) {
          await SecureStorageService.writeRefreshToken(result.refreshToken!);
        }
      } catch (_) {
        loginFailed = true;
      }

      emit(state.copyWith(
        loading: false,
        success: true,
        autoLoginFailed: loginFailed,
      ));
    } catch (err) {
      emit(state.copyWith(loading: false, error: extractErrorMessage(err)));
    }
  }

  Future<void> _onSendOtp(SignupSendOtp e, Emitter<SignupState> emit) async {
    final emailChanged = state.otpEmail != null && state.otpEmail != e.email;

    // If OTP was already sent to the SAME email and cooldown is active, just navigate
    if (state.otpSent && state.resendSecondsLeft > 0 && !emailChanged) {
      emit(state.copyWith(step: 3, error: null));
      _startOtpTimer(); // Resume the timer display
      return;
    }

    // If email changed, cancel any existing timer
    if (emailChanged) {
      _otpTimer?.cancel();
    }

    emit(state.copyWith(loading: true, error: null));
    try {
      await repo.sendOtp(e.email);
      emit(
        state.copyWith(
          loading: false,
          otpSent: true,
          otpEmail: e.email,
          step: 3,
          resendSecondsLeft: 60,
        ),
      );
      _startOtpTimer();
    } catch (err) {
      emit(state.copyWith(loading: false, error: extractErrorMessage(err)));
    }
  }

  Future<void> _onResendOtp(
    SignupResendOtp e,
    Emitter<SignupState> emit,
  ) async {
    if (state.resendSecondsLeft > 0) return;
    try {
      await repo.sendOtp(e.email);
      emit(state.copyWith(resendSecondsLeft: 60, error: null));
      _startOtpTimer();
    } catch (err) {
      emit(state.copyWith(error: extractErrorMessage(err)));
    }
  }

  void _onOtpTick(SignupOtpTick e, Emitter<SignupState> emit) {
    final v = state.resendSecondsLeft - 1;
    if (v <= 0) {
      _otpTimer?.cancel();
      emit(state.copyWith(resendSecondsLeft: 0));
    } else {
      emit(state.copyWith(resendSecondsLeft: v));
    }
  }

  void _startOtpTimer() {
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(SignupOtpTick());
    });
  }

  @override
  Future<void> close() {
    _otpTimer?.cancel();
    return super.close();
  }
}
