// @author:     Sebastian Diaz
// Purpose:     Full Settings page (theme toggle, logout, delete account, manage posts).
// Comments:    Uses Riverpod for theme/auth. Lists user's posts with edit only (no delete).
// Date:        03.09.2025
// -----------------------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme_mode_provider.dart';
import '../../../app/navigation/routes.dart';
import '../../../app/navigation/navigation_service.dart';
import '../../../app/app_providers.dart';
import '../../../core/network/api_client_extensions.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                // Theme switch
                SwitchListTile(
                  title: const Text("Dark Mode"),
                  value: themeMode == ThemeMode.dark,
                  onChanged: (val) {
                    ref.read(themeModeProvider.notifier).state =
                    val ? ThemeMode.dark : ThemeMode.light;
                  },
                ),
                const Divider(),

                // Logout
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text("Log out"),
                  onTap: () async {
                    final auth = ref.read(authRepositoryProvider);
                    await auth.signOut();
                    if (context.mounted) {
                      NavigationService.clearAndGo(AppRoutes.login);
                    }
                  },
                ),

                // Delete account
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text(
                    "Delete Account",
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Delete account?"),
                        content: const Text(
                            "This action is irreversible. Are you sure?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text("Cancel"),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text("Delete"),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true) {
                      try {
                        final api = ref.read(apiClientProvider);
                        await api.deleteJsonP("/auth/delete");
                        final auth = ref.read(authRepositoryProvider);
                        await auth.signOut();
                        if (context.mounted) {
                          NavigationService.clearAndGo(AppRoutes.login);
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                Text("Error deleting account: $e")),
                          );
                        }
                      }
                    }
                  },
                ),
                const Divider(),

                // User posts section
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text("My Posts",
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                const _UserPostsList(),
              ],
            ),
          ),

          // Footer
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: const [
                Text("Version 1.0.0",
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                SizedBox(height: 4),
                Text("Created by Team Budy",
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserPostsList extends ConsumerStatefulWidget {
  const _UserPostsList();

  @override
  ConsumerState<_UserPostsList> createState() => _UserPostsListState();
}

class _UserPostsListState extends ConsumerState<_UserPostsList> {
  late Future<List<Map<String, dynamic>>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = _fetchPosts();
  }

  Future<List<Map<String, dynamic>>> _fetchPosts() async {
    final api = ref.read(apiClientProvider);
    final res = await api.getJsonP("/community/posts/mine");
    final list = (res["posts"] as List).cast<Map<String, dynamic>>();
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _postsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }
        final posts = snapshot.data ?? [];
        if (posts.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text("You have no posts."),
          );
        }
        return Column(
          children: posts.map((p) {
            return ListTile(
              title: Text(p["title"] ?? "(untitled)"),
              subtitle: Text(p["content"] ?? ""),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (p["image"] != null &&
                      (p["image"] as String).isNotEmpty)
                    const Icon(Icons.brightness_1,
                        color: Colors.green, size: 12),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      final result = await NavigationService.navigateTo(
                        AppRoutes.postEdit,
                        args: p,
                      );
                      if (result == true) {
                        setState(() {
                          _postsFuture = _fetchPosts();
                        });
                      }
                    },
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
