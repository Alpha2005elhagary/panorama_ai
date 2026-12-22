# PANORAMA AI — Feature Views (Auth, Home, Studio, Gallery, Settings)

Complete, copy-pasteable Flutter `StatelessWidget` / `StatefulWidget` views wired to `Provider` ViewModels with zero business logic inside UI widgets.

---

## 1. Login & Register Views (`lib/presentation/views/login_view.dart`)

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'main_shell_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailCtrl = TextEditingController(text: 'alex.rivera@panorama.ai');
  final _pwCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const Text(
                'Welcome Back',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sign in to sync your stitched panoramas.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const Spacer(),
              TextField(
                controller: _emailCtrl,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: const Icon(Icons.mail_outline),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _pwCtrl,
                obscureText: vm.obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(vm.obscurePassword
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: vm.togglePasswordVisibility,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    onPressed: vm.isLoading
                        ? null
                        : () async {
                            final ok = await vm.signIn(
                                _emailCtrl.text, _pwCtrl.text);
                            if (ok && context.mounted) {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                    builder: (_) => const MainShellView()),
                              );
                            }
                          },
                    child: vm.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Sign In'),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: const [
                  Expanded(
                    child: GlassCard(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      borderRadius: 16,
                      child: Center(child: Text('Google')),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: GlassCard(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      borderRadius: 16,
                      child: Center(child: Text('Apple')),
                    ),
                  ),
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## 2. Home Dashboard View (`lib/presentation/views/home_dashboard_view.dart`)

```dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/mock/mock_panorama_repository.dart';

class HomeDashboardView extends StatelessWidget {
  final VoidCallback onStartStitching;
  const HomeDashboardView({super.key, required this.onStartStitching});

  @override
  Widget build(BuildContext context) {
    final projects = MockPanoramaRepository.sampleProjects();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Welcome back, Alex',
                      style: TextStyle(color: AppColors.textSecondary)),
                  SizedBox(height: 2),
                  Text('PANORAMA AI',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                ],
              ),
              GlassCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                borderRadius: 99,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircleAvatar(radius: 4, backgroundColor: AppColors.success),
                    SizedBox(width: 6),
                    Text('Server Online', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GlassCard(
            padding: const EdgeInsets.all(20),
            borderRadius: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Create New Panorama',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                const Text(
                  'Align and blend multi-frame captures with OpenCV homography.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      onPressed: onStartStitching,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Start Stitching'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: const [
              Expanded(child: _StatCard(label: 'Panoramas', value: '42')),
              SizedBox(width: 10),
              Expanded(child: _StatCard(label: 'Avg Time', value: '1.8s')),
              SizedBox(width: 10),
              Expanded(child: _StatCard(label: 'HD Exports', value: '18')),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Recent Projects',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          SizedBox(
            height: 136,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: projects.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final item = projects[i];
                return SizedBox(
                  width: 220,
                  child: GlassCard(
                    padding: const EdgeInsets.all(14),
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Chip(label: Text(item.resolutionLabel)),
                        Text(item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Text(value,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
```

---

## 3. Stitching Studio View (`lib/presentation/views/stitch_studio_view.dart`)

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/panorama_project.dart';
import '../viewmodels/studio_viewmodel.dart';

class StitchStudioView extends StatelessWidget {
  const StitchStudioView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StudioViewModel>();

    return Stack(
      children: [
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
            children: [
              const Text('Stitching Studio',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 4 / 3,
                ),
                itemCount: vm.selectedFrames.length + 1,
                itemBuilder: (_, index) {
                  if (index == vm.selectedFrames.length) {
                    return GlassCard(
                      borderRadius: 16,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.add_photo_alternate_outlined,
                                color: AppColors.cyanNeon),
                            SizedBox(height: 6),
                            Text('Add Images'),
                          ],
                        ),
                      ),
                    );
                  }
                  return GlassCard(
                    padding: const EdgeInsets.all(10),
                    borderRadius: 16,
                    child: Stack(
                      children: [
                        Center(child: Text(vm.selectedFrames[index])),
                        Positioned(
                          top: 0,
                          left: 0,
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: AppColors.primarySolid,
                            child: Text('${index + 1}',
                                style: const TextStyle(fontSize: 12)),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () => vm.removeFrame(index),
                            child: const Icon(Icons.close, size: 18),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              GlassCard(
                borderRadius: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Projection Mode',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: StitchMode.values.map((m) {
                        return ChoiceChip(
                          label: Text(m.name),
                          selected: vm.mode == m,
                          onSelected: (_) => vm.setMode(m),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    onPressed: vm.startStitching,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Stitch Images Now'),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (vm.isProcessing)
          Container(
            color: AppColors.background.withOpacity(0.88),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: GlassCard(
                  borderRadius: 24,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${(vm.progress * 100).round()}%',
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cyanNeon)),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: vm.progress),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: vm.cancelStitching,
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
```

---

## 4. Gallery & Profile Settings Views

```dart
// lib/presentation/views/gallery_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../viewmodels/gallery_viewmodel.dart';

class GalleryView extends StatelessWidget {
  const GalleryView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GalleryViewModel>();
    final items = vm.filteredProjects;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('History & Gallery',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              onChanged: vm.setQuery,
              decoration: InputDecoration(
                hintText: 'Search panoramas...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Text(
                        'No panoramas yet. Tap below to create your first one!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final p = items[i];
                        return GestureDetector(
                          onLongPress: () => vm.deleteProject(p.id),
                          child: GlassCard(
                            borderRadius: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(p.resolutionLabel,
                                    style: const TextStyle(
                                        color: AppColors.cyanNeon)),
                                Text(p.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 5. Register View (`lib/presentation/views/register_view.dart`)

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../viewmodels/auth_viewmodel.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _acceptedTerms = true;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final strength = vm.passwordStrength;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Create Account',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text(
              'Set up your PANORAMA AI workspace.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'Full Name',
                prefixIcon: const Icon(Icons.person_outline),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _emailCtrl,
              decoration: InputDecoration(
                labelText: 'Email Address',
                prefixIcon: const Icon(Icons.mail_outline),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              obscureText: vm.obscurePassword,
              onChanged: vm.updatePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(3, (i) {
                final active = i < strength;
                final color = strength == 1
                    ? AppColors.error
                    : strength == 2
                        ? AppColors.warning
                        : AppColors.success;
                return Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: active ? color : AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            CheckboxListTile(
              value: _acceptedTerms,
              onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'I agree to the Terms & Conditions.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  onPressed: _acceptedTerms ? () {} : null,
                  child: const Text('Create Account'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 6. Profile & Settings View (`lib/presentation/views/profile_settings_view.dart`)

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../viewmodels/settings_viewmodel.dart';

class ProfileSettingsView extends StatelessWidget {
  const ProfileSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SettingsViewModel>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
        children: [
          const Text('Profile & Settings',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          GlassCard(
            borderRadius: 20,
            child: Row(
              children: const [
                CircleAvatar(radius: 26, child: Icon(Icons.person)),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Alex Rivera',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      Text('alex.rivera@panorama.ai',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            borderRadius: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('API & Server Settings',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: vm.backendUrl,
                  onChanged: vm.updateBackendUrl,
                  decoration: InputDecoration(
                    labelText: 'Python Stitching Backend URL',
                    filled: true,
                    fillColor: AppColors.surfaceHigh,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: vm.testConnection,
                    child: Text(
                      vm.isConnected ? 'Connected (Test Again)' : 'Test Connection',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            borderRadius: 20,
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Cache Size'),
                  trailing: Text('${vm.cacheSizeMb} MB'),
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: vm.clearCache,
                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                    label: const Text('Clear Cache',
                        style: TextStyle(color: AppColors.error)),
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dark Theme'),
                  value: vm.isDarkTheme,
                  onChanged: vm.toggleTheme,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```
