import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:meta/meta.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:task_manager_project/core/repo/supabase/supabase_int.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SupabaseIntegration supabaseIntegration = GetIt.I<SupabaseIntegration>();

  TextEditingController emailController = TextEditingController();

  TextEditingController passwordController = TextEditingController();

  TextEditingController fullNameController = TextEditingController();

  bool isManager = false;

  AuthBloc() : super( AuthInitial()) {
    on<ToggleRole>((event, emit) {
      isManager = event.isManager;
      emit( AuthInitial());
    });

    on<trySignUp>((event, emit) async {
      try {
        emit(AuthLoading());

        final role = isManager ? 'manager' : 'employee';
        await GetIt.I<SupabaseIntegration>().signup(
          emailController.text,
          passwordController.text,
          fullNameController.text,
          role,
        );

        emailController.clear();
        passwordController.clear();
        fullNameController.clear();
        isManager = false;
        emit(SucsessSignUp());
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });

    on<trySignIn>((event, emit) async {
      try {
        emit(AuthLoading());

        final response = await Supabase.instance.client.auth.signInWithPassword(
          email: emailController.text.trim(),
          password: passwordController.text,
        );

        if (response.user == null) {
          emit(AuthError('Login failed. Please try again.'));
          return;
        }

        emailController.clear();
        passwordController.clear();
        emit(SucsessSignin());
      } catch (e) {
        String errorMessage = e.toString();
        
        if (errorMessage.contains('Invalid login credentials') || 
            errorMessage.contains('invalid_credentials')) {
          errorMessage = 'Invalid email or password.';
        } else if (errorMessage.contains('Email not confirmed')) {
          errorMessage = 'Please confirm your email before signing in.';
        } else if (errorMessage.contains('Failed host lookup') ||
                   errorMessage.contains('SocketException')) {
          errorMessage = 'Cannot connect to server. Please check your internet connection.';
        } else if (errorMessage.contains('User not found')) {
          errorMessage = 'No account found with this email.';
        }
        
        emit(AuthError(errorMessage));
      }
    });
  }
}
