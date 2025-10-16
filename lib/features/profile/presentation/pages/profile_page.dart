import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/auth/domain/entities/app_user.dart';
import 'package:social_media_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app/features/home/presentation/components/my_follow_button.dart';
import 'package:social_media_app/features/home/presentation/components/my_post_tile.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_cubit.dart';
import 'package:social_media_app/features/home/presentation/pages/home_page.dart';
import 'package:social_media_app/features/profile/presentation/components/bio_box.dart';
import 'package:social_media_app/features/profile/presentation/components/my_profile_stats.dart';
import 'package:social_media_app/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:social_media_app/features/profile/presentation/cubits/profile_states.dart';
import 'package:social_media_app/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:social_media_app/features/profile/presentation/pages/follow_list_page.dart';

class ProfilePage extends StatefulWidget {
  final String uid;
  const ProfilePage({super.key, required this.uid});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final authCubit = context.read<AuthCubit>();
  late final profileCubit = context.read<ProfileCubit>();
  late AppUser? currentUser = authCubit.currentUser;
  late int followerCount;
  late int followingCount;
  @override
  void initState() {
    loadData();
    super.initState();
    profileCubit.fetchUserProfile(widget.uid);
  }

  bool _isFollowing = false;
  Future<void> loadData() async {
    await context.read<HomeCubit>().loadUserFollowers(widget.uid);
    await context.read<HomeCubit>().loadUserFollowing(widget.uid);
    final isFollowing = context.read<HomeCubit>().isFollowing(widget.uid);
    final followers = context.read<HomeCubit>().getFollowerCount(widget.uid);
    final following = context.read<HomeCubit>().getFollowingCount(widget.uid);

    setState(() {
      _isFollowing = isFollowing;
      followerCount = followers;
      followingCount = following;
    });
  }

  Future<void> toggleFollow() async {
    if (_isFollowing) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Unfollow"),
            content: const Text("Are you sure you want to unfollow?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text("Cancel"),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  setState(() {});
                  await context.read<HomeCubit>().unfollowUser(widget.uid);
                },
                child: Text("Yes"),
              ),
            ],
          );
        },
      );
    } else {
      setState(() {});
      await context.read<HomeCubit>().followUser(widget.uid);
    }
    setState(() {
      _isFollowing = !_isFollowing;
    });
  }

  @override
  Widget build(BuildContext context) {
    final allUserPosts = context.read<HomeCubit>().filterUserPosts(widget.uid);
    _isFollowing = context.read<HomeCubit>().isFollowing(widget.uid);
    final followerCount = context.read<HomeCubit>().getFollowerCount(
      widget.uid,
    );
    final followingCount = context.read<HomeCubit>().getFollowingCount(
      widget.uid,
    );
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoaded) {
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) {
                        return HomePage();
                      },
                    ),
                    (route)=>route.isFirst,
                  );
                },
                icon: Icon(Icons.arrow_back),
              ),
              centerTitle: true,
              title: Text(state.profileUser.name),
              foregroundColor: Theme.of(context).colorScheme.primary,
              actions: [
                if (widget.uid == currentUser!.uid)
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return EditProfilePage(user: state.profileUser);
                          },
                        ),
                      );
                    },
                    icon: const Icon(Icons.settings),
                  ),
              ],
            ),
            body: ListView(
              children: [
                Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          state.profileUser.email,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 25),
                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondary,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          height: 120,
                          width: 120,
                          padding: const EdgeInsets.all(25),
                          child: Center(
                            child: Icon(
                              Icons.person,
                              size: 72,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        MyProfileStats(
                          postCount: allUserPosts.length,
                          followerCount: followerCount,
                          followingCont: followingCount,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) {
                                  return FollowListPage(uid: widget.uid);
                                },
                              ),
                            );
                          },
                        ),
                        if (widget.uid != currentUser!.uid)
                          MyFollowButton(
                            isFollowing: _isFollowing,
                            onPressed: toggleFollow,
                          ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 25),
                      child: Row(
                        children: [
                          Text(
                            'Bio',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    BioBox(text: state.profileUser.bio),

                    Padding(
                      padding: EdgeInsetsGeometry.only(top: 20, left: 25),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          "Posts",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    allUserPosts.isEmpty
                        ? const Center(child: Text("No posts yet ..."))
                        : ListView.builder(
                            itemCount: allUserPosts.length,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final post = allUserPosts[index];
                              return MyPostTile(post: post);
                            },
                          ),
                  ],
                ),
              ],
            ),
          );
        } else if (state is ProfileLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else {
          return Scaffold(
            body: const Center(child: Text("No profile found..")),
          );
        }
      },
    );
  }
}
