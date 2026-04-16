import 'package:flutter/material.dart';
import 'package:mixalis_app/core/constants/avatars.dart';
import 'package:mixalis_app/features/profile/data/user_repo.dart';

class AvatarPickerScreen extends StatelessWidget {
  const AvatarPickerScreen({super.key, this.mandatory = false});

  final bool mandatory;

  @override
  Widget build(BuildContext context) {
    final repo = UserRepo();

    return PopScope(
      canPop: !mandatory,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Select Avatar'),
          automaticallyImplyLeading: !mandatory,
        ),
        body: GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: Avatars.all.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final avatarPath = Avatars.all[index];

            return GestureDetector(
              onTap: () async {
                await repo.updateMyProfileEverywhere(avatar: avatarPath);
                // If not mandatory, pop back. If mandatory, the router
                // will automatically redirect once Firestore updates.
                if (!mandatory && context.mounted && Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              child: CircleAvatar(backgroundImage: AssetImage(avatarPath)),
            );
          },
        ),
      ),
    );
  }
}
