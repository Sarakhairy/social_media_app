import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:social_media_app/features/auth/data/firebase_auth_repo.dart';
import 'package:social_media_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app/features/auth/presentation/cubits/auth_states.dart';
import 'package:social_media_app/features/auth/presentation/pages/login_page.dart';
import 'package:social_media_app/features/home/data/firebase_home_repo.dart';
import 'package:social_media_app/features/home/domain/repos/home_repo.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_cubit.dart';
import 'package:social_media_app/features/home/presentation/pages/home_page.dart';
import 'package:social_media_app/features/profile/data/firebase_profile_repo.dart';
import 'package:social_media_app/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:social_media_app/themes/light_mode.dart';
import 'package:social_media_app/themes/theme_provider.dart';

class MyApp extends StatelessWidget {
  final authRepo = FirebaseAuthRepo();
  final profileRepo = FirebaseProfileRepo();
  final homeRepo = FirebaseHomeRepo();
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(authRepo)..checkAuth(),
        ),
        BlocProvider<ProfileCubit>(
          create: (context) =>
              ProfileCubit(profileRepo: profileRepo),
        ),
           BlocProvider<HomeCubit>(
          create: (context) =>
              HomeCubit(homeRepo: homeRepo),
        )
      ],

      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: Provider.of<ThemeProvider>(context).themeData,
        home: Scaffold(
          body: BlocConsumer<AuthCubit, AuthState>(
            builder: (context, state) {
              if (state is Unauthenticated) {
                return LoginPage();
              }
              if (state is Authenticated) {
                return HomePage();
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
          ),
        ),
      ),
    );
  }
}
