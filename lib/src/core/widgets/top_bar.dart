// @author:     Sebastian Diaz
// Purpose:     Displays the top bar with app title and optional action buttons.
// Comments:    Stateless, configurable via callbacks.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    this.onAvatarTap,
    this.onNotificationsTap,
    this.onSettingsTap,
    this.appName = 'Budy',
  });

  final VoidCallback? onAvatarTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onSettingsTap;
  final String appName;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 0.5,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              InkWell(
                onTap: onAvatarTap,
                borderRadius: BorderRadius.circular(24),
                child: const CircleAvatar(
                  radius: 18,
                  child: Icon(Icons.person, size: 18),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                appName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (onNotificationsTap != null)
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: onNotificationsTap,
                  icon: const Icon(Icons.notifications_none),
                ),
              if (onSettingsTap != null)
                IconButton(
                  tooltip: 'Settings',
                  onPressed: onSettingsTap,
                  icon: const Icon(Icons.settings_outlined),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
