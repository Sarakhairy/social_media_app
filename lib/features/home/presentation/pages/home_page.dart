import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/home/domain/entities/post.dart';
import 'package:social_media_app/features/home/presentation/components/my_alert_dialog.dart';
import 'package:social_media_app/features/home/presentation/components/my_drawer.dart';
import 'package:social_media_app/features/home/presentation/components/my_post_tile.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_cubit.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_state.dart';
import 'package:social_media_app/features/home/presentation/pages/post_page.dart';
import 'package:social_media_app/features/profile/presentation/pages/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late var posts;
  late var followingPost;
  final _messageController = TextEditingController();
  void _openPostMessageBox() {
    showDialog(
      context: context,
      builder: (context) {
        return MyAlertDialog(
          textController: _messageController,
          hintText: "What's on your mind?",
          onPressedText: 'Post',
          onPressed: () async {
            Navigator.of(context).pop();
            await postMessage(_messageController.text);
            _messageController.clear();
          },
        );
      },
    );
  }

  Future<void> postMessage(String message) async {
    await context.read<HomeCubit>().postMessage(message);
  }

  Future<void> loadAllPosts() async {
    await context.read<HomeCubit>().loadAllPosts();
    setState(() {
      posts = context.read<HomeCubit>().allPosts;
      followingPost = context.read<HomeCubit>().followingPosts;
    });
  }

  @override
  void initState() {
    loadAllPosts();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            "Home",
            style: TextStyle(color: Theme.of(context).colorScheme.primary),
          ),
          bottom: TabBar(
            dividerColor: Colors.transparent,
            labelColor: Theme.of(context).colorScheme.inversePrimary,
            unselectedLabelColor: Theme.of(context).colorScheme.primary,
            indicatorColor: Theme.of(context).colorScheme.secondary,
            tabs: [
              Tab(text: "For you"),
              Tab(text: "Following"),
            ],
          ),
        ),
        drawer: MyDrawer(),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.blue,
          onPressed: _openPostMessageBox,
          child: const Icon(Icons.add),
        ),
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading) {
              return Center(child: CircularProgressIndicator());
            }
            if (state is HomeLoaded) {
              posts = context.read<HomeCubit>().allPosts;
              return TabBarView(
                children: [
                  _buildPostList(posts),
                  _buildPostList(context.read<HomeCubit>().followingPosts),
                ],
              );
            }
            if (state is HomeError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
            return Text("No Posts Exists");
          },
        ),
      ),
    );
  }

  Widget _buildPostList(List<Post> posts) {
    return posts.isEmpty
        ? const Center(child: Text('Nothing here'))
        : ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return MyPostTile(
                post: post,
                onUserTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) {
                        return ProfilePage(uid: post.uid);
                      },
                    ),
                  );
                },
                onPostTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) {
                        return PostPage(post: post);
                      },
                    ),
                  );
                  await context.read<HomeCubit>().loadAllPosts();
                },
              );
            },
          );
  }
}
