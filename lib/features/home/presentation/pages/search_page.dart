import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_cubit.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_state.dart';
import 'package:social_media_app/features/profile/presentation/components/my_user_tile.dart';

class SearchPage extends StatelessWidget {
  SearchPage({super.key});
  final _searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: "Search users",
            hintStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
            border: InputBorder.none,
          ),
          onChanged: (value) {
            if (value.isNotEmpty) {
              context.read<HomeCubit>().searchUsers(value);
            }
          },
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return Center(child: CircularProgressIndicator());
          }
          if (state is HomeLoaded) {
            return context.read<HomeCubit>().searchReult.isEmpty
                ? const Center(child: Text("No users found"))
                : ListView.builder(
                    itemCount: context.read<HomeCubit>().searchReult.length,
                    itemBuilder: (context, index) {
                      final user = context.read<HomeCubit>().searchReult[index];
                      return MyUserTile(user: user);
                    },
                  );
          } else {
            return SizedBox();
          }
        },
      ),
    );
  }
}
