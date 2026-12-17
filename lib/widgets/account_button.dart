import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/auth_service.dart';
import '../data/models.dart';
import '../theme.dart';
import 'common.dart';

class AccountButton extends StatelessWidget {
  const AccountButton({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Account',
    icon: CircleAvatar(
      radius: 18,
      backgroundColor: AppColors.gold,
      child: Text(
        user.name.isEmpty ? '?' : user.name.characters.first.toUpperCase(),
        style: displayStyle(14, color: AppColors.ink),
      ),
    ),
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(user.name),
              subtitle: Text(user.email),
            ),
            if (user.birthdate != null)
              ListTile(
                leading: const Icon(Icons.cake_outlined),
                title: Text(formatDate(user.birthdate!)),
              ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () {
                Navigator.pop(sheetContext);
                context.read<AuthService>().signOut();
              },
            ),
          ],
        ),
      ),
    ),
  );
}
