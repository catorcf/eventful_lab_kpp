import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../core/widgets/custom_text_field.dart';
import '../core/widgets/load_error.dart';
import '../state/auth_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _photoUrlController = TextEditingController();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _initializedProfileFields = false;

  final List<String> _presetAvatars = [
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=200',
    'https://images.unsplash.com/photo-1633332755192-727a05c4013d?w=200',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final auth = context.read<AuthState>();
      if (!auth.profileLoaded) auth.loadProfile();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _photoUrlController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_profileFormKey.currentState!.validate()) return;

    final success = await context.read<AuthState>().updateProfile(
      displayName: _nameController.text,
      photoURL: _photoUrlController.text,
    );
    if (!mounted || !success) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Профіль успішно оновлено!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _changePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;

    final success = await context.read<AuthState>().changePassword(
      currentPassword: _oldPasswordController.text,
      newPassword: _newPasswordController.text,
    );
    if (!mounted || !success) return;

    _oldPasswordController.clear();
    _newPasswordController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Пароль успішно змінено!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _signOut() async {
    final auth = context.read<AuthState>();
    final success = await auth.signOut();
    if (!mounted || success) return;
    if (auth.errorFor(AuthAction.signOut) case final error?) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    }
  }

  void _showAvatarPickerDialog() {
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: const Text('Вибір фото профілю'),
        content: SizedBox(
          width: 450,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Оберіть із готових зображень:'),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _presetAvatars.map((url) {
                  return InkWell(
                    onTap: () {
                      setState(() => _photoUrlController.text = url);
                      Navigator.pop(context);
                    },
                    child: CircleAvatar(
                      radius: 32,
                      backgroundImage: NetworkImage(url),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              const Text('Або введіть власне HTTPS-посилання:'),
              CustomTextField(
                label: 'HTTPS URL зображення',
                controller: _photoUrlController,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ЗАКРИТИ'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('ЗАСТОСУВАТИ'),
          ),
        ],
      ),
    );
  }

  // Генерація тестової помилки для Завдання 2
  Future<void> _triggerTestError() async {
    try {
      throw StateError('Тестова помилка Eventful для лабораторної роботи №4');
    } catch (error, stackTrace) {
      await Sentry.captureException(error, stackTrace: stackTrace);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Тестову помилку згенеровано та відправлено у Sentry!',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final user = auth.user;
    final profileError = auth.errorFor(AuthAction.loadProfile);
    final isSavingProfile = auth.isRunning(AuthAction.updateProfile);
    final isChangingPassword = auth.isRunning(AuthAction.changePassword);
    final errorStyle = TextStyle(color: Theme.of(context).colorScheme.error);

    if (auth.profileLoaded && !_initializedProfileFields) {
      _nameController.text = user?.displayName ?? 'Назар';
      _photoUrlController.text = user?.photoURL ?? _presetAvatars.first;
      _initializedProfileFields = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Налаштування профілю'),
        actions: [
          TextButton.icon(
            onPressed: _triggerTestError,
            icon: const Icon(Icons.bug_report, color: Colors.orange),
            label: const Text(
              'Тест помилки',
              style: TextStyle(color: Colors.orange),
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: auth.isBusy ? null : _signOut,
            icon: auth.isRunning(AuthAction.signOut)
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout, color: Colors.red),
            label: const Text('Вийти', style: TextStyle(color: Colors.red)),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: auth.profileLoaded
          ? SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 44,
                              backgroundColor: Colors.deepPurple[100],
                              backgroundImage:
                                  _photoUrlController.text.isNotEmpty
                                  ? NetworkImage(_photoUrlController.text)
                                  : null,
                              child: _photoUrlController.text.isEmpty
                                  ? const Icon(
                                      Icons.person,
                                      size: 44,
                                      color: Colors.deepPurple,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 24),
                            ElevatedButton.icon(
                              onPressed: auth.isBusy
                                  ? null
                                  : _showAvatarPickerDialog,
                              icon: const Icon(Icons.photo_camera_outlined),
                              label: const Text('Змінити фото (HTTPS)'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Form(
                          key: _profileFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Особисті дані',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              CustomTextField(
                                label: 'Ім\'я користувача',
                                controller: _nameController,
                                prefixIcon: Icons.person_outline,
                                validator: (val) =>
                                    (val == null || val.trim().isEmpty)
                                    ? 'Ім\'я не може бути порожнім'
                                    : null,
                              ),
                              CustomTextField(
                                label: 'HTTPS URL фото профілю',
                                controller: _photoUrlController,
                                prefixIcon: Icons.link,
                                validator: (val) {
                                  if (val != null &&
                                      val.isNotEmpty &&
                                      !val.startsWith('https://')) {
                                    return 'Посилання повинно починатися з https://';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Електронна пошта: ${user?.email ?? "Не вказано"}',
                                style: const TextStyle(color: Colors.grey),
                              ),
                              if (auth.errorFor(AuthAction.updateProfile)
                                  case final error?)
                                Text(error, style: errorStyle),
                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepPurple,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                      vertical: 16,
                                    ),
                                  ),
                                  onPressed: auth.isBusy ? null : _saveProfile,
                                  child: isSavingProfile
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text('ЗБЕРЕГТИ ПРОФІЛЬ'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 48),
                        Form(
                          key: _passwordFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Зміна пароля',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              CustomTextField(
                                label: 'Поточний пароль',
                                controller: _oldPasswordController,
                                isPassword: true,
                                prefixIcon: Icons.lock_outline,
                                validator: (val) => (val == null || val.isEmpty)
                                    ? 'Введіть поточний пароль для підтвердження'
                                    : null,
                              ),
                              CustomTextField(
                                label: 'Новий пароль',
                                controller: _newPasswordController,
                                isPassword: true,
                                prefixIcon: Icons.lock_reset,
                                validator: (val) {
                                  if (val == null || val.length < 6) {
                                    return 'Новий пароль має містити щонайменше 6 символів';
                                  }
                                  return null;
                                },
                              ),
                              if (auth.errorFor(AuthAction.changePassword)
                                  case final error?)
                                Text(error, style: errorStyle),
                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton(
                                  onPressed: auth.isBusy
                                      ? null
                                      : _changePassword,
                                  child: isChangingPassword
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(),
                                        )
                                      : const Text('ОНОВИТИ ПАРОЛЬ'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : profileError != null
          ? LoadError(
              message: profileError,
              onRetry: auth.isBusy ? null : auth.loadProfile,
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
