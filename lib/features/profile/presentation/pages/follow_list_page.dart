import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_cubit.dart';
import 'package:social_media_app/features/profile/domain/entities/profile_user.dart';
import 'package:social_media_app/features/profile/presentation/components/my_user_tile.dart';

class FollowListPage extends StatefulWidget {
  final String uid;
  const FollowListPage({super.key, required this.uid});

  @override
  State<FollowListPage> createState() => _FollowListPageState();
}

class _FollowListPageState extends State<FollowListPage> {
  Future<void> _loadData() async {
    final homeCubit = context.read<HomeCubit>();
    await homeCubit.loadUserFollowerProfiles(widget.uid);
    await homeCubit.loadUserFollowingProfiles(widget.uid);

    setState(() {
      followers = homeCubit.getListOfFollowersProfile(widget.uid);
      following = homeCubit.getListOfFollowingProfile(widget.uid);
    });
  }

  late List<ProfileUser> following;
  late List<ProfileUser> followers;
  @override
  void initState() {
    _loadData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final followers = context.read<HomeCubit>().getListOfFollowersProfile(
      widget.uid,
    );
    final following = context.read<HomeCubit>().getListOfFollowingProfile(
      widget.uid,
    );
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          foregroundColor: Theme.of(context).colorScheme.primary,
          bottom: TabBar(
            dividerColor: Colors.transparent,
            labelColor: Theme.of(context).colorScheme.inversePrimary,
            unselectedLabelColor: Theme.of(context).colorScheme.primary,
            indicatorColor: Theme.of(context).colorScheme.secondary,
            tabs: [
              Tab(text: "Folllowers"),
              Tab(text: "Following"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildUserList(followers, "No followers"),
            _buildUserList(following, "No following"),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList(List<ProfileUser> userList, String emptyMessage) {
    return userList.isEmpty
        ? Center(child: Text(emptyMessage))
        : ListView.builder(
            itemCount: userList.length,
            itemBuilder: (context, index) {
              final user = userList[index];
              return MyUserTile(user: user);
            },
          );
  }
}
