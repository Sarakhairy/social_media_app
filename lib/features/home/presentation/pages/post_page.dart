import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/home/domain/entities/post.dart';
import 'package:social_media_app/features/home/presentation/components/my_comment_tile.dart';
import 'package:social_media_app/features/home/presentation/components/my_post_tile.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_cubit.dart';
import 'package:social_media_app/features/profile/presentation/pages/profile_page.dart';

class PostPage extends StatefulWidget {
  final Post post;
  const PostPage({super.key, required this.post});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  @override
  Widget build(BuildContext context) {
    final allComments = context.read<HomeCubit>().getCommets(widget.post.id);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(foregroundColor: Theme.of(context).colorScheme.primary),
      body: ListView(
        children: [
          MyPostTile(
            post: widget.post,
            onUserTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) {
                    return ProfilePage(uid: widget.post.uid);
                  },
                ),
              );
            },
          ),
          allComments.isEmpty
              ? Column(children:[ 
                SizedBox(height: 20,),
                Center(child: Text("No comments yet.."))])
              : ListView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: allComments.length,
                  itemBuilder: (context, index) {
                    final comment = allComments[index];
                    return MyCommentTile(
                      comment: comment,
                      onUserTap: () {
                         Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) {
                              return ProfilePage(uid: comment.uid);
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
        ],
      ),
    );
  }
}
