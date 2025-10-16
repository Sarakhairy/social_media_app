import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/auth/presentation/components/my_button.dart';
import 'package:social_media_app/features/auth/presentation/components/my_text_field.dart';
import 'package:social_media_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app/features/auth/presentation/cubits/auth_states.dart';
import 'package:social_media_app/features/home/presentation/pages/home_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController pwController = TextEditingController();
  final confirmPwController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  void register() {
    final String name = nameController.text;
    final String email = emailController.text;
    final String password = pwController.text;
    final authCubit = context.read<AuthCubit>();
    authCubit.register(email, password, name);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          return HomePage();
        }
        if (state is Unauthenticated) {
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Form(
                    key: formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_open_rounded,
                            size: 80,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 50),
                          Text(
                            "Let's create an account for you",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 25),
                          MyTextField(
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Please enter your Name";
                              }
                              return null;
                            },
                            controller: nameController,
                            hintText: 'Name',
                            obscureText: false,
                          ),
                          const SizedBox(height: 10),
                          MyTextField(
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Please enter your email";
                              }
                              return null;
                            },
                            controller: emailController,
                            hintText: 'Email',
                            obscureText: false,
                          ),
                          const SizedBox(height: 10),
                          MyTextField(
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Please enter password";
                              }
                              return null;
                            },
                            controller: pwController,
                            hintText: 'Password',
                            obscureText: true,
                          ),
                          const SizedBox(height: 10),
                          MyTextField(
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Please enter password confirmation";
                              }
                              if (value != pwController.text) {
                                return "confirm password doesn't match password";
                              }
                              return null;
                            },
                            controller: confirmPwController,
                            hintText: 'Comfirm password',
                            obscureText: true,
                          ),
                          const SizedBox(height: 25),
                          MyButton(
                            text: 'Register',
                            onTap: () {
                              if (formKey.currentState!.validate()) {
                                register();
                              }
                            },
                          ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Not a member?',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text(
                                  'Login now',
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.inversePrimary,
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
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      },
      listener: (context, state) {
        if (state is AuthError) {
          if (context.mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        }
      },
    );
  }
}
