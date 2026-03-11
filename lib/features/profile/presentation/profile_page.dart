import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/language/language_controller.dart';
import '../../../../core/widgets/role_badge.dart';
import '../../../../core/widgets/language_dropdown.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'widgets/greeting_text_widget.dart';
import 'widgets/info_tile.dart';
import 'widgets/profile_avatar.dart';
import '../../../../core/widgets/fade_in_slide.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final langController = ref.watch(languageProvider.notifier);
    final authState = ref.watch(authProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return Scaffold(
            appBar: AppBar(title: Text(langController.translate('profile'))),
            body: const Center(child: Text('No user logged in')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(langController.translate('profile')),
            actions: const [
              LanguageDropdown(),
              SizedBox(width: 16),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Center Profile Section
                Center(
                  child: Column(
                    children: [
                      FadeInSlide(
                        child: Hero(
                          tag: 'profile_pic',
                          child: ProfileAvatar(
                            imagePath: user.profilePicture,
                            isEditable: true,
                            onImageChanged: (newPath) async {
                              final updatedUser =
                                  user.copyWith(profilePicture: newPath);
                              await ref
                                  .read(authProvider.notifier)
                                  .updateUser(updatedUser);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FadeInSlide(
                        duration: const Duration(milliseconds: 500),
                        child: Column(
                          children: [
                            GreetingTextWidget(userName: user.name),
                            const SizedBox(height: 8),
                            RoleBadge(role: user.role, isLarge: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Info Section
                // Info Section - Role Specific
                FadeInSlide(
                  duration: const Duration(milliseconds: 800),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        InfoTile(
                          icon: Icons.badge_outlined,
                          label: user.role.toLowerCase() == 'worker'
                              ? 'Worker ID'
                              : 'Employee ID',
                          value: '#${user.id.toString().padLeft(4, '0')}',
                        ),
                        const Divider(height: 1),
                        InfoTile(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: user.email.isNotEmpty ? user.email : 'N/A',
                        ),
                        const Divider(height: 1),
                        InfoTile(
                          icon: Icons.phone_outlined,
                          label: 'Phone',
                          value: user.phoneNumber ?? 'Not provided',
                        ),
                        // Role Specific Fields
                        if (user.role.toLowerCase() == 'admin' ||
                            user.role.toLowerCase() == 'engineer') ...[
                          const Divider(height: 1),
                          InfoTile(
                            icon: Icons.business,
                            label: 'Company',
                            value: user.companyName,
                          ),
                        ],
                        if (user.role.toLowerCase() == 'worker') ...[
                          const Divider(height: 1),
                          InfoTile(
                            icon: Icons.star_border,
                            label: 'Points',
                            value: '${user.currentPoints}',
                          ),
                        ],
                        const Divider(height: 1),
                        InfoTile(
                          icon: Icons.calendar_today_outlined,
                          label: 'Joined Date',
                          value: user.createdAt.toString().split(' ')[0],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Change Password Button
                TextButton.icon(
                  onPressed: () =>
                      _showChangePasswordDialog(context, ref, user),
                  icon: const Icon(Icons.lock_reset, size: 20),
                  label: const Text('Change Password'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                  ),
                ),

                const SizedBox(height: 24),

                // Edit Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Navigate to edit profile or show snagbar
                      Navigator.pushNamed(context, '/editProfile');
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(langController.translate('edit_profile')),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(authProvider.notifier).logout();
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/login', (r) => false);
                    },
                    icon: const Icon(Icons.logout),
                    label: Text(langController.translate('logout')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) =>
          Scaffold(body: Center(child: Text('Error loading profile: $err'))),
    );
  }

  void _showChangePasswordDialog(
      BuildContext context, WidgetRef ref, dynamic user) {
    final currentPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: currentPassCtrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Current Password'),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (val != user.password) return 'Incorrect Password';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: newPassCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password'),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (val.length < 6) return 'Min 6 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmPassCtrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Confirm Password'),
                validator: (val) {
                  if (val != newPassCtrl.text) return 'Passwords do not match';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final updatedUser =
                    user.copyWith(password: newPassCtrl.text.trim());
                await ref.read(authProvider.notifier).updateUser(updatedUser);
                if (context.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Password updated successfully')),
                  );
                }
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
