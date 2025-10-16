import 'package:flutter/material.dart';

class MyProfileStats extends StatelessWidget {
  final int postCount;
  final int followerCount;
  final int followingCont;
  final void Function()? onTap;

  const MyProfileStats({
    super.key,
    required this.postCount,
    required this.followerCount,
    required this.followingCont,required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    var textStyleForCount = TextStyle(
      fontSize: 20,
      color: Theme.of(context).colorScheme.inversePrimary,
    );
    var textStyleForText = TextStyle(
      color: Theme.of(context).colorScheme.primary,
    );
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  Text("$postCount", style: textStyleForCount),
                  Text("Posts", style: textStyleForText),
                ],
              ),
              Column(
                children: [
                  Text("$followerCount", style: textStyleForCount),
                  Text("Followers", style: textStyleForText),
                ],
              ),
              Column(
                children: [
                  Text("$followingCont", style: textStyleForCount),
                  Text("Following", style: textStyleForText),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
