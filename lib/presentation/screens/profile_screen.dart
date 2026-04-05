import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  void _showSettingsDialog(BuildContext context, user) {
    String newUsername = user?.displayName ?? '';
    String newIcon = user?.photoURL ?? '👤';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Paramètres du Profil'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: 'Nom d\'utilisateur'),
                    onChanged: (val) {
                      newUsername = val;
                    },
                    controller: TextEditingController(text: newUsername)..selection = TextSelection.collapsed(offset: newUsername.length),
                  ),
                  const SizedBox(height: 16),
                  const Text('Choisissez une icône :'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['👤', '😎', '🎬', '🍿', '👽', '👻'].map((emoji) {
                      return ChoiceChip(
                        label: Text(emoji, style: const TextStyle(fontSize: 24)),
                        selected: newIcon == emoji,
                        onSelected: (selected) {
                          if (selected) {
                            setStateDialog(() {
                              newIcon = emoji;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (user != null) {
                      await user.updateDisplayName(newUsername.isEmpty ? null : newUsername);
                      await user.updatePhotoURL(newIcon);
                      // Force UI refresh on the parent screen
                      setState(() {});
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authRepositoryProvider).currentUser;
    final displayName = user?.displayName ?? user?.email ?? 'Invité';
    final photoURL = user?.photoURL ?? '👤';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(width: double.infinity, height: 32),
            CircleAvatar(
              radius: 50,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                photoURL.length > 2 ? photoURL.substring(0, 1) : photoURL, // Just in case it's not a short emoji
                style: const TextStyle(fontSize: 40, color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              displayName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 48),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Paramètres'),
              onTap: () {
                _showSettingsDialog(context, user);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Se déconnecter', style: TextStyle(color: Colors.red)),
              onTap: () async {
                await ref.read(authRepositoryProvider).signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
