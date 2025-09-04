// @author:     Sebastian Diaz
// Purpose:     Displays the top bar with app title and optional action buttons.
// Comments:    Stateless, configurable via callbacks.
// Date:        27.08.2025
// -----------------------------------------------------------------------------------------

import 'dart:convert';
import 'package:application/src/core/network/api_client_extensions.dart';
import 'package:flutter/material.dart';
import 'package:application/src/app/app_config.dart';
import 'package:application/src/core/network/api_client.dart';
import 'package:application/src/core/auth/token_store.dart';

class TopBar extends StatefulWidget {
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
  State<TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<TopBar> {
  late final ApiClient _api;
  late Future<String?> _futurePicture; // base64 or null

  @override
  void initState() {
    super.initState();
    _api = ApiClient(baseUrl: AppConfig.i.baseUrl);
    _futurePicture = _loadPicture();
  }

  Future<String?> _loadPicture() async {
    try {
      // inject token
      if (!AppConfig.i.skipAuth) {
        final store = TokenStorePrefs();
        final saved = await store.read();
        final token =
        (saved != null && saved.isNotEmpty) ? saved : AppConfig.i.mockToken;
        if (token.isNotEmpty) _api.setBearer(token);
      }

      // call /auth/me
      final res = await _api.getJsonP('/auth/me');
      final user = res['user'] as Map<String, dynamic>;
      return user['picture'] as String?;
    } catch (_) {
      return null;
    }
  }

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
                onTap: widget.onAvatarTap,
                borderRadius: BorderRadius.circular(24),
                child: FutureBuilder<String?>(
                  future: _futurePicture,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const CircleAvatar(
                        radius: 18,
                        child: Icon(Icons.person, size: 18),
                      );
                    }

                    final base64 = snap.data;
                    if (base64 != null && base64.isNotEmpty) {
                      try {
                        return CircleAvatar(
                          radius: 18,
                          backgroundImage: MemoryImage(base64Decode(base64)),
                        );
                      } catch (_) {
                        return const CircleAvatar(
                          radius: 18,
                          child: Icon(Icons.person, size: 18),
                        );
                      }
                    }

                    return const CircleAvatar(
                      radius: 18,
                      child: Icon(Icons.person, size: 18),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.appName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (widget.onNotificationsTap != null)
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: widget.onNotificationsTap,
                  icon: const Icon(Icons.notifications_none),
                ),
              if (widget.onSettingsTap != null)
                IconButton(
                  tooltip: 'Settings',
                  onPressed: widget.onSettingsTap,
                  icon: const Icon(Icons.settings_outlined),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
