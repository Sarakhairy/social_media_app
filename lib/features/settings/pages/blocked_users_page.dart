import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/home/presentation/cubits/home_cubit.dart';

class BlockedUsersPage extends StatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  State<BlockedUsersPage> createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends State<BlockedUsersPage> {
  Future<void> loadBlockedUsers() async {
    await context.read<HomeCubit>().loadBlockedUsers();
  }

  @override
  void initState() {
    loadBlockedUsers();
    super.initState();
  }
    void _showUnblockBox(String userId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Unblock User'),
          content: const Text("Are you sure want to unblock this user?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  
                });
                context.read<HomeCubit>().unblockUser(
                  userId
                );
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("User unblocked!")));
              },
              child: const Text('Unblock'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final blockedUsers = context.read<HomeCubit>().blockedUsers;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        centerTitle: true,
        title: Text("Blocked Users"),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: blockedUsers.isEmpty
          ? Center(child: Text("No blocked users.."))
          : ListView.builder(
            itemCount: blockedUsers.length,
              itemBuilder: (context, index) {

                final user = blockedUsers[index];
                return ListTile(
                  title: Text(user.name),
                  subtitle: Text(user.email),
                  trailing: IconButton(onPressed: ()=>_showUnblockBox(user.uid), icon: const Icon(Icons.block)),
                );
              },
            ),
    );
  }
}
