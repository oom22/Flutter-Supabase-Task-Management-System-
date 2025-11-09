import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager_project/core/theme/app_color.dart';
import 'package:task_manager_project/features/auth/bloc/auth_bloc.dart';
import 'package:task_manager_project/features/auth/screens/sign_in.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    return BlocProvider(
      create: (context) => AuthBloc(),
      child: Builder(
        builder: (context) {
          final bloc = context.read<AuthBloc>();

          return Scaffold(
            backgroundColor: AppColor.primary1,
            body: BlocListener<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is SucsessSignUp) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Account created successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => LoginInScreen()),
                  );
                } else if (state is AuthError) {
                  final String errorMessage = state.message.toLowerCase();
                  if (errorMessage.contains('user already registered') ||
                      errorMessage.contains('email already in use') ||
                      errorMessage.contains('already exists')) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'error occurred: This email address is already registered Please use a different email.',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'An unexpected error occurred. Please check your internet connection',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },

              child: SafeArea(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Create a New Account',
                              style: Theme.of(context).textTheme.headlineLarge!
                                  .copyWith(
                                    fontSize: 28,
                                    color: AppColor.primary2,
                                  ),
                            ),
                            SizedBox(height: 50),

                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                final bloc = context.read<AuthBloc>();
                                return TextFormField(
                                  controller: bloc.fullNameController,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: InputDecoration(
                                    labelText: 'Full Name',
                                    prefixIcon: Icon(Icons.person_outline),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your full name';
                                    }
                                    return null;
                                  },
                                );
                              },
                            ),
                            SizedBox(height: 16),

                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                final bloc = context.read<AuthBloc>();
                                return TextFormField(
                                  controller: bloc.emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: InputDecoration(
                                    labelText: 'Email Address',
                                    prefixIcon: Icon(Icons.email_outlined),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    if (!value.contains('@') ||
                                        value.endsWith('@')) {
                                      return 'Please enter a valid email (example:user@example.com)';
                                    }
                                    return null;
                                  },
                                );
                              },
                            ),
                            SizedBox(height: 16),

                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                final bloc = context.read<AuthBloc>();
                                return TextFormField(
                                  controller: bloc.passwordController,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(Icons.lock_outlined),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your password';
                                    }
                                    if (value.length < 6) {
                                      return 'Password must be at least 6 characters';
                                    }
                                    return null;
                                  },
                                );
                              },
                            ),
                            SizedBox(height: 32),

                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                final bloc = context.read<AuthBloc>();
                                return Column(
                                  children: [
                                    CheckboxListTile(
                                      value: bloc.isManager,
                                      onChanged: (value) {
                                        bloc.add(ToggleRole(value ?? false));
                                      },
                                      title: Text(
                                        'Register as Manager',
                                        style: TextStyle(
                                          color: AppColor.primary2,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 16),
                                  ],
                                );
                              },
                            ),

                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                return SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: state is AuthLoading
                                        ? null
                                        : () {
                                            if (formKey.currentState!
                                                .validate()) {
                                              bloc.add(trySignUp());
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      backgroundColor: AppColor.primary5,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: state is AuthLoading
                                        ? SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(
                                            'Create Account',
                                            style: TextStyle(
                                              fontSize: 18,
                                              color: AppColor.primary3,
                                            ),
                                          ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: 16),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Already have an account? ',
                                  style: TextStyle(color: AppColor.primary2),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => LoginInScreen(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Sign in',
                                    style: TextStyle(
                                      color: AppColor.primary5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
