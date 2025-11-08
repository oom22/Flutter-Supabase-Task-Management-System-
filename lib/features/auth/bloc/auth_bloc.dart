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

  String? get currentUserFullName => supabaseIntegration.getCurrentUserFullName();

  AuthBloc() : super( AuthInitial()) {
    on<ToggleRole>((event, emit) {
      isManager = event.isManager;
      emit( AuthInitial());
    });

    on<trySignUp>((event, emit) async {
      try {
        emit(AuthLoading());

        await GetIt.I<SupabaseIntegration>().signup(
          emailController.text,
          passwordController.text,
          fullNameController.text,
          isManager ? 'manager' : 'employee',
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

        await Supabase.instance.client.auth.signInWithPassword(
          email: emailController.text,
          password: passwordController.text,
        );

        emailController.clear();
        passwordController.clear();
        emit(SucsessSignin());
      } catch (e) {
        emit(AuthError(e.toString()));
      }
    });
  }
}
