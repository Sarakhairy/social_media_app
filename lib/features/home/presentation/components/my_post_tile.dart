import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_media_app/features/home/domain/entities/post.dart';
import 'package:social_media_app/features/home/presentation/components/my_alert_dialog.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_cubit.dart';

class MyPostTile extends StatefulWidget {
  final Post post;
  final void Function()? onUserTap;
  final void Function()? onPostTap;
  const MyPostTile({
    super.key,
    required this.post,
    this.onUserTap,
    this.onPostTap,
  });

  @override
  State<MyPostTile> createState() => _MyPostTileState();
}

class _MyPostTileState extends State<MyPostTile> {
  @override
  void initState() {
    _loadComments();
    super.initState();
  }

  void _togglelikePost() async {
    try {
      setState(() {});
      await context.read<HomeCubit>().toggleLike(widget.post.id);
    } catch (e) {
      throw Exception(e);
    }
  }

  final _commentController = TextEditingController();

  void _openNewCommentBox() {
    showDialog(
      context: context,
      builder: (context) {
        return MyAlertDialog(
          hintText: 'Type a comment',
          onPressedText: 'Comment',
          textController: _commentController,
          onPressed: () async {
            await _addComment();
          },
        );
      },
    );
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;
    try {
      Navigator.of(context).pop();
      await context.read<HomeCubit>().addComment(
        widget.post.id,
        _commentController.text.trim(),
      );
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> _loadComments() async {
    await context.read<HomeCubit>().loadComments(widget.post.id);
  }

  _showOptions() {
    String currentUid = context.read<AuthCubit>().currentUser!.uid;
    final bool onwPost = widget.post.uid == currentUid;
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              if (onwPost)
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text("Delete"),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await context.read<HomeCubit>().deletePost(widget.post.id);
                  },
                )
              else ...[
                ListTile(
                  leading: const Icon(Icons.flag),
                  title: const Text("Report"),
                  onTap: () {
                    Navigator.of(context).pop();
                    _reportPostConfirmationBox();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.block),
                  title: const Text("Block user"),
                  onTap: () {
                    Navigator.of(context).pop();
                    _blockPostConfirmationBox();
                  },
                ),
              ],
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text("Cancel"),
                onTap: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _reportPostConfirmationBox() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Report Message'),
          content: const Text("Are you sure want to report this message?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.read<HomeCubit>().reportUser(
                  widget.post.id,
                  widget.post.uid,
                );
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Message reported!")));
              },
              child: const Text('Report'),
            ),
          ],
        );
      },
    );
  }

  void _blockPostConfirmationBox() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Block User'),
          content: const Text("Are you sure want to block this user?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.read<HomeCubit>().blockUser(widget.post.uid);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("User blocked!")));
              },
              child: const Text('Block'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool likedByCurrentUser = context
        .read<HomeCubit>()
        .isPostLikedByCurrentUser(widget.post.id);
    int likeCount = context.read<HomeCubit>().getLikeCount(widget.post.id);
    int commentCount = context
        .read<HomeCubit>()
        .getCommets(widget.post.id)
        .length;
    return InkWell(
      onTap: widget.onPostTap,
      child: Container(
        padding: EdgeInsets.all(20),
        margin: EdgeInsets.symmetric(horizontal: 25, vertical: 5),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: widget.onUserTap,
              child: Row(
                children: [
                  Icon(
                    Icons.person,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.post.name,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    widget.post.email,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    onPressed: _showOptions,
                    icon: Icon(Icons.more_horiz),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.post.message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.inversePrimary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  width: 60,
                  child: Row(
                    children: [
                      InkWell(
                        onTap: _togglelikePost,
                        child: likedByCurrentUser
                            ? Icon(Icons.favorite, color: Colors.red)
                            : Icon(
                                Icons.favorite_border,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        likeCount != 0 ? likeCount.toString() : '',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: _openNewCommentBox,
                  child: Row(
                    children: [
                      Icon(
                        Icons.comment,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        commentCount != 0 ? commentCount.toString() : '',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
