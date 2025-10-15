import 'package:flutter/material.dart';

class MyFollowButton extends StatelessWidget {
  final void Function()? onPressed;
  final bool isFollowing;
  const MyFollowButton({super.key, this.onPressed, required this.isFollowing});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(25.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: MaterialButton(
            padding: const EdgeInsets.all(25),
            color:isFollowing? Theme.of(context).colorScheme.primary: Colors.blue,
            onPressed: onPressed,
            child: Text(
              isFollowing?'UnFollow':
              "Follow",
              style: TextStyle(
                color: Theme.of(context).colorScheme.tertiary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
