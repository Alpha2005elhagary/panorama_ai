import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../viewmodels/viewmodels.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/entities.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/panorama_bottom_nav.dart';

class ProfileSettingsView extends StatefulWidget {
  ProfileSettingsView({super.key});

  @override
  State<ProfileSettingsView> createState() => _ProfileSettingsViewState();
}

class _ProfileSettingsViewState extends State<ProfileSettingsView> {
  final TextEditingController _urlCtrl = TextEditingController();
  String _appVersion = 'v2.5.0';
  bool _showDeveloperOptions = false;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final settings = context.read<SettingsViewModel>();
      _urlCtrl.text = settings.backendUrl;
      settings.ensureLoaded();
    });
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() {
        _appVersion = 'v${info.version} (${info.buildNumber})';
      });
    } catch (_) {
      // Keep fallback version label.
    }
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? AppColors.error : AppColors.success,
        ),
      );
  }

  Future<void> _confirmClearCache() async {
    final vm = context.read<SettingsViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        title: Text('Clear cached files?'),
        content: Text(
          'Removes ${vm.cacheSizeLabel} of temporary files and image cache. Your saved panoramas stay on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _clearCache();
  }

  Future<void> _clearCache() async {
    final vm = context.read<SettingsViewModel>();
    final freed = await vm.clearCache();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    await vm.refreshStorage();
    if (!mounted) return;
    _showSnack(
      freed > 0
          ? 'Cache cleared (${SettingsViewModel.formatBytes(freed)} freed)'
          : 'Cache is already empty',
    );
  }

  Future<void> _confirmClearHistory() async {
    final vm = context.read<SettingsViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        title: Text('Clear stitch history?'),
        content: Text(
          'This removes all stitch records from the local database. Your saved gallery panoramas stay on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await vm.clearHistory();
    if (!mounted) return;
    _showSnack('Stitch history cleared');
  }

  void _openHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Consumer<SettingsViewModel>(
          builder: (context, settings, child) {
            final history = settings.history;
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.outlineVariant,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Stitch History',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        Text(
                          '${history.length} records',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.cyanNeon,
                                    fontFamily: 'JetBrains Mono',
                                  ),
                        ),
                        if (history.isNotEmpty) ...[
                          SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Clear all history',
                            onPressed: () async {
                              Navigator.of(sheetContext).pop();
                              await _confirmClearHistory();
                            },
                            icon: Icon(
                              Icons.delete_sweep_rounded,
                              color: AppColors.error,
                              size: 22,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 8),
                    if (history.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'No stitch history yet. Stitch frames in the Studio to see them here.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: history.length,
                          separatorBuilder: (_, __) => Divider(
                            color: AppColors.outlineVariant,
                            height: 1,
                          ),
                          itemBuilder: (context, index) {
                            final item = history[index];
                            final title =
                                item['title']?.toString() ?? 'Panorama stitch';
                            final when = item['timestamp']?.toString() ??
                                item['created_at']?.toString() ??
                                '';
                            final mode =
                                item['mode']?.toString() ?? 'homography';
                            final frames =
                                item['frame_count']?.toString() ?? '2';
                            final seconds =
                                item['processing_seconds']?.toString() ?? '—';
                            final dims =
                                item['width'] != null && item['height'] != null
                                    ? '${item['width']} × ${item['height']}'
                                    : '';
                            final displayTime = when.length >= 16
                                ? '${when.substring(0, 10)} ${when.substring(11, 16)}'
                                : when;
                            final rowId = item['_row_id'];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.history_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                '$mode • $frames frames • $seconds s${dims.isNotEmpty ? ' • $dims' : ''}\n$displayTime',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontFamily: 'JetBrains Mono',
                                    ),
                              ),
                              trailing: rowId is int
                                  ? IconButton(
                                      tooltip: 'Delete record',
                                      onPressed: () async {
                                        await settings
                                            .deleteHistoryRecord(rowId);
                                        if (!mounted) return;
                                        _showSnack('History record deleted');
                                      },
                                      icon: Icon(
                                        Icons.close_rounded,
                                        color: AppColors.textMuted,
                                        size: 18,
                                      ),
                                    )
                                  : null,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openDatabaseSheet() {
    final settings = context.watch<SettingsViewModel>();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Local Database',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              SizedBox(height: 4),
              Text(
                'SQLite database stored on this device',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              SizedBox(height: 16),
              _StorageRow(
                icon: Icons.folder_special_rounded,
                label: 'Saved panoramas',
                value: '${settings.projectCount} projects',
              ),
              SizedBox(height: 10),
              _StorageRow(
                icon: Icons.history_rounded,
                label: 'Stitch history',
                value: '${settings.historyCount} records',
              ),
              SizedBox(height: 10),
              _StorageRow(
                icon: Icons.image_rounded,
                label: 'Panorama image files',
                value: settings.imageSizeLabel,
              ),
              SizedBox(height: 10),
              _StorageRow(
                icon: Icons.storage_rounded,
                label: 'Database file size',
                value: settings.databaseSizeLabel,
              ),
              SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    context.read<SettingsViewModel>().refreshStorage();
                    if (mounted) _showSnack('Storage stats refreshed');
                  },
                  child: Text('Refresh Stats'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatarFallback(double size) {
    return Container(
      color: AppColors.surfaceContainer,
      child: Icon(
        Icons.person,
        size: size * 0.49,
        color: AppColors.onSurfaceVariant,
      ),
    );
  }

  Widget _buildAvatarImage(AppUser? user, double size) {
    final avatarPath = user?.avatarPath;
    if (avatarPath != null &&
        avatarPath.isNotEmpty &&
        File(avatarPath).existsSync()) {
      return Image.file(
        File(avatarPath),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _avatarFallback(size),
      );
    }
    if (user?.photoUrl != null && user!.photoUrl!.isNotEmpty) {
      return Image.network(
        user.photoUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _avatarFallback(size),
      );
    }
    return Image.asset(
      'assets/images/profile_avatar.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => _avatarFallback(size),
    );
  }

  Future<void> _editProfile() async {
    final authVM = context.read<AuthViewModel>();
    final nameCtrl = TextEditingController(text: authVM.user?.name ?? '');
    String? avatarPath = authVM.user?.avatarPath;
    bool saving = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> pickPhoto() async {
              final picker = ImagePicker();
              final picked = await picker.pickImage(
                source: ImageSource.gallery,
                imageQuality: 90,
                maxWidth: 1200,
              );
              if (picked == null) return;
              final dir = await getApplicationDocumentsDirectory();
              final dest = File('${dir.path}/profile_avatar.jpg');
              await File(picked.path).copy(dest.path);
              setSheetState(() => avatarPath = dest.path);
            }

            Future<void> save() async {
              if (nameCtrl.text.trim().isEmpty) {
                setSheetState(() => error = 'Name cannot be empty.');
                return;
              }
              setSheetState(() {
                saving = true;
                error = null;
              });
              final ok = await authVM.updateProfileName(nameCtrl.text);
              if (ok) {
                await authVM.updateProfileAvatar(avatarPath);
              }
              if (!sheetContext.mounted) return;
              if (ok) {
                Navigator.of(sheetContext).pop();
                _showSnack('Profile updated');
                return;
              }
              setSheetState(() {
                saving = false;
                error = authVM.errorMessage ?? 'Could not update profile.';
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.outlineVariant,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Edit Profile',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    SizedBox(height: 20),
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 104,
                          height: 104,
                          padding: EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [AppColors.primary, AppColors.cyanNeon],
                            ),
                          ),
                          child: ClipOval(
                            child: avatarPath != null &&
                                    avatarPath!.isNotEmpty &&
                                    File(avatarPath!).existsSync()
                                ? Image.file(
                                    File(avatarPath!),
                                    width: 98,
                                    height: 98,
                                    fit: BoxFit.cover,
                                  )
                                : _buildAvatarImage(
                                    authVM.user?.copyWith(clearAvatar: true),
                                    98,
                                  ),
                          ),
                        ),
                        GestureDetector(
                          onTap: pickPhoto,
                          child: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.surfaceContainer,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    TextButton(
                      onPressed: pickPhoto,
                      child: Text('Change Photo'),
                    ),
                    if (avatarPath != null && avatarPath!.isNotEmpty)
                      TextButton(
                        onPressed: () => setSheetState(() => avatarPath = null),
                        child: Text(
                          'Remove Photo',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    SizedBox(height: 8),
                    TextField(
                      controller: nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Display name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                        filled: true,
                        fillColor: AppColors.surfaceContainerHigh,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: AppColors.outlineVariant,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: AppColors.outlineVariant,
                          ),
                        ),
                      ),
                    ),
                    if (error != null) ...[
                      SizedBox(height: 10),
                      Text(
                        error!,
                        style: TextStyle(color: AppColors.error, fontSize: 12),
                      ),
                    ],
                    SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: saving ? null : save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: saving
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text('Save Changes'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    nameCtrl.dispose();
  }

  Future<void> _signOut() async {
    final authVM = context.read<AuthViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        title: Text('Sign out?'),
        content: Text('You will need to sign in again to sync your account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await authVM.signOut();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      bottomNavigationBar: PanoramaBottomNav(currentIndex: 3),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surfaceContainerHigh,
          onRefresh: () async {
            await context.read<SettingsViewModel>().refresh();
          },
          child: CustomScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    SizedBox(height: 20),
                    Consumer<AuthViewModel>(
                      builder: (context, authVM, child) {
                        return GestureDetector(
                          onTap: _editProfile,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.cyanNeon
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.4),
                                      blurRadius: 30,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                padding: EdgeInsets.all(3),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.surfaceContainer,
                                  ),
                                  child: ClipOval(
                                    child: _buildAvatarImage(authVM.user, 90),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  padding: EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.background,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.camera_alt_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: _editProfile,
                      icon: Icon(Icons.edit_rounded, size: 16),
                      label: Text('Edit Profile'),
                    ),
                    SizedBox(height: 20),
                    Consumer<AuthViewModel>(
                      builder: (context, authVM, child) {
                        return Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  authVM.user?.name ?? 'PANORAMA User',
                                  maxLines: 1,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineLarge
                                      ?.copyWith(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.onSurface,
                                        letterSpacing: 0.5,
                                      ),
                                ),
                              ),
                            ),
                            SizedBox(height: 6),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24),
                              child: Text(
                                authVM.user?.email ?? 'Not signed in',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                              ),
                            ),
                            SizedBox(height: 12),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: (authVM.isAuthenticated
                                        ? AppColors.success
                                        : AppColors.textMuted)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: (authVM.isAuthenticated
                                          ? AppColors.success
                                          : AppColors.textMuted)
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    authVM.isAuthenticated
                                        ? Icons.verified_user_rounded
                                        : Icons.person_outline_rounded,
                                    size: 14,
                                    color: authVM.isAuthenticated
                                        ? AppColors.success
                                        : AppColors.textMuted,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    authVM.isAuthenticated
                                        ? 'Signed in'
                                        : 'Guest',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: authVM.isAuthenticated
                                              ? AppColors.success
                                              : AppColors.textMuted,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 28),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // Developer settings (hidden; long-press App Version)
                      if (_showDeveloperOptions) ...[
                        GlassCard(
                          padding: EdgeInsets.all(20),
                          borderRadius: 18,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.cyanNeon
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.dns_rounded,
                                      color: AppColors.cyanNeon,
                                      size: 22,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'API & Server Settings',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.onSurface,
                                          ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Consumer<SettingsViewModel>(
                                    builder: (context, settings, child) {
                                      final connected = settings.isConnected;
                                      final color = settings.isTesting
                                          ? AppColors.warning
                                          : connected
                                              ? AppColors.success
                                              : AppColors.error;
                                      final label = settings.isTesting
                                          ? 'Testing...'
                                          : connected
                                              ? '${settings.latencyMs ?? 0}ms'
                                              : 'Offline';
                                      return GestureDetector(
                                        onTap: () => settings.testConnection(),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                color.withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(9999),
                                            border: Border.all(
                                              color:
                                                  color.withValues(alpha: 0.3),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  color: color,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                label,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: color,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontFamily:
                                                          'JetBrains Mono',
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              SizedBox(height: 18),
                              _buildTextField(
                                label: 'Python Stitching Backend URL',
                                hint: 'https://your-server.example.com',
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Saved automatically. Hosted API works 24/7.',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final settings =
                                          context.read<SettingsViewModel>();
                                      _urlCtrl.text = settings.defaultCloudUrl;
                                      await settings.resetBackendUrl();
                                      if (!mounted) return;
                                      _showSnack(
                                        settings.isConnected
                                            ? 'Connected to cloud server'
                                            : 'Cannot reach cloud server',
                                        error: !settings.isConnected,
                                      );
                                    },
                                    child: Text('Use Cloud'),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Consumer<SettingsViewModel>(
                                builder: (context, settings, child) {
                                  return SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      onPressed: settings.isTesting
                                          ? null
                                          : () async {
                                              final ok = await settings
                                                  .testConnection();
                                              if (!context.mounted) return;
                                              _showSnack(
                                                ok
                                                    ? 'Connected to ${settings.backendUrl}'
                                                    : 'Cannot reach ${settings.backendUrl}',
                                                error: !ok,
                                              );
                                            },
                                      style: OutlinedButton.styleFrom(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        side: BorderSide(
                                          color: AppColors.outlineVariant,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: settings.isTesting
                                          ? SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: AppColors.primary,
                                              ),
                                            )
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.wifi_tethering_rounded,
                                                  color: AppColors.onSurface,
                                                  size: 18,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Test Connection',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                        color:
                                                            AppColors.onSurface,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),

                        // Storage & Database Section
                        GlassCard(
                          padding: EdgeInsets.all(20),
                          borderRadius: 18,
                          child: Consumer<SettingsViewModel>(
                            builder: (context, settings, child) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.onSurfaceVariant
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          Icons.storage_rounded,
                                          color: AppColors.onSurfaceVariant,
                                          size: 22,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Storage & Local Database',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.onSurface,
                                                  ),
                                            ),
                                            SizedBox(height: 2),
                                            Text(
                                              '${settings.totalSizeLabel} used on this device',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    color: AppColors
                                                        .onSurfaceVariant,
                                                    fontFamily:
                                                        'JetBrains Mono',
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Refresh storage',
                                        onPressed: () async {
                                          await settings.refreshStorage();
                                          if (!mounted) return;
                                          _showSnack('Storage stats refreshed');
                                        },
                                        icon: Icon(
                                          Icons.refresh_rounded,
                                          color: AppColors.cyanNeon,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 14),
                                  _StorageBar(
                                    cacheBytes: settings.cacheBytes,
                                    databaseBytes: settings.databaseBytes,
                                    imageBytes: settings.imageBytes,
                                  ),
                                  SizedBox(height: 8),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 4,
                                    children: [
                                      _LegendDot(
                                        color: AppColors.warning,
                                        label: 'Cache',
                                      ),
                                      _LegendDot(
                                        color: AppColors.cyanNeon,
                                        label: 'Database',
                                      ),
                                      _LegendDot(
                                        color: AppColors.primary,
                                        label: 'Panoramas',
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 16),
                                  _StorageRow(
                                    icon: Icons.folder_rounded,
                                    label: 'Cached files',
                                    value: settings.cacheSizeLabel,
                                    onTap: _confirmClearCache,
                                  ),
                                  SizedBox(height: 4),
                                  _StorageRow(
                                    icon: Icons.dataset_rounded,
                                    label: 'Saved panoramas',
                                    value:
                                        '${settings.projectCount} • ${settings.imageSizeLabel}',
                                    onTap: () => context.go('/gallery'),
                                  ),
                                  SizedBox(height: 4),
                                  _StorageRow(
                                    icon: Icons.storage_rounded,
                                    label: 'Local database',
                                    value: settings.databaseSizeLabel,
                                    onTap: _openDatabaseSheet,
                                  ),
                                  SizedBox(height: 4),
                                  _StorageRow(
                                    icon: Icons.history_rounded,
                                    label: 'Stitch history',
                                    value: '${settings.historyCount} records',
                                    onTap: _openHistorySheet,
                                  ),
                                  SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: settings.isClearingCache
                                              ? null
                                              : _confirmClearCache,
                                          style: OutlinedButton.styleFrom(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            side: BorderSide(
                                              color: AppColors.error
                                                  .withValues(alpha: 0.6),
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              if (settings.isClearingCache)
                                                SizedBox(
                                                  width: 16,
                                                  height: 16,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: AppColors.error,
                                                  ),
                                                )
                                              else
                                                Icon(
                                                  Icons
                                                      .cleaning_services_rounded,
                                                  color: AppColors.error,
                                                  size: 18,
                                                ),
                                              SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  settings.isClearingCache
                                                      ? 'Clearing...'
                                                      : 'Clear Cache',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                        color: AppColors.error,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: settings.historyCount == 0
                                              ? null
                                              : _confirmClearHistory,
                                          style: OutlinedButton.styleFrom(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 14,
                                            ),
                                            side: BorderSide(
                                              color: AppColors.outlineVariant,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                          child: Text(
                                            'Clear History',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                  color:
                                                      settings.historyCount == 0
                                                          ? AppColors.textMuted
                                                          : AppColors.onSurface,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 20),
                      ],

                      // Appearance Section
                      Consumer<SettingsViewModel>(
                        builder: (context, settings, child) {
                          Widget modeChip(ThemeMode mode, String label) {
                            final selected = settings.themeMode == mode;
                            return ChoiceChip(
                              label: Text(label),
                              selected: selected,
                              onSelected: (_) => settings.setThemeMode(mode),
                              selectedColor:
                                  AppColors.primary.withValues(alpha: 0.25),
                              backgroundColor: AppColors.surfaceContainerHigh,
                              side: BorderSide(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.outlineVariant,
                              ),
                              labelStyle: TextStyle(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          }

                          return GlassCard(
                            padding: EdgeInsets.all(20),
                            borderRadius: 18,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.brightness_6_rounded,
                                        color: AppColors.primary,
                                        size: 22,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Appearance',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.onSurface,
                                                ),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            'Choose light or dark mode',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: AppColors
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 8,
                                  children: [
                                    modeChip(ThemeMode.light, 'Light'),
                                    modeChip(ThemeMode.dark, 'Dark'),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 20),

                      // App Info Section
                      GlassCard(
                        padding: EdgeInsets.all(20),
                        borderRadius: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'App Version',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                                SizedBox(width: 8),
                                GestureDetector(
                                  onLongPress: () {
                                    setState(() {
                                      _showDeveloperOptions =
                                          !_showDeveloperOptions;
                                    });
                                    _showSnack(
                                      _showDeveloperOptions
                                          ? 'Developer options shown'
                                          : 'Developer options hidden',
                                    );
                                  },
                                  child: Text(
                                    _appVersion,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppColors.onSurface,
                                          fontFamily: 'JetBrains Mono',
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            SizedBox(height: 4),
                            if (_showDeveloperOptions)
                              Consumer<SettingsViewModel>(
                                builder: (context, settings, child) {
                                  return InkWell(
                                    onTap: () => settings.testConnection(),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Backend server',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: AppColors
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              settings.isConnected
                                                  ? 'Online'
                                                  : 'Offline',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.end,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    color: settings.isConnected
                                                        ? AppColors.success
                                                        : AppColors.error,
                                                    fontFamily:
                                                        'JetBrains Mono',
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            Divider(color: AppColors.outlineVariant),
                            InkWell(
                              onTap: () {
                                showLicensePage(
                                  context: context,
                                  applicationName: 'PANORAMA AI',
                                  applicationVersion: _appVersion,
                                  applicationLegalese: '© 2026 PANORAMA AI',
                                );
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Open Source Licenses',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: AppColors.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.onSurfaceVariant,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 32),

                      Consumer<AuthViewModel>(
                        builder: (context, authVM, child) {
                          return SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton(
                              onPressed: _signOut,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: AppColors.error),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: Text(
                                'Sign Out',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: AppColors.error,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 112),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: TextFormField(
            key: ValueKey('backend_url_field'),
            controller: _urlCtrl,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onChanged: (val) =>
                context.read<SettingsViewModel>().updateBackendUrl(val),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontFamily: 'JetBrains Mono',
                  color: AppColors.onSurface,
                ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontFamily: 'JetBrains Mono',
                    color: AppColors.outline,
                  ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }
}

class _StorageBar extends StatelessWidget {
  final int cacheBytes;
  final int databaseBytes;
  final int imageBytes;

  _StorageBar({
    required this.cacheBytes,
    required this.databaseBytes,
    required this.imageBytes,
  });

  @override
  Widget build(BuildContext context) {
    final total = cacheBytes + databaseBytes + imageBytes;
    if (total <= 0) {
      return Container(
        height: 10,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(9999),
        ),
      );
    }
    int flexFor(int value) =>
        value <= 0 ? 0 : (value * 1000 / total).round().clamp(1, 1000);
    final cacheFlex = flexFor(cacheBytes);
    final dbFlex = flexFor(databaseBytes);
    final imageFlex = flexFor(imageBytes);
    return ClipRRect(
      borderRadius: BorderRadius.circular(9999),
      child: SizedBox(
        height: 10,
        child: Row(
          children: [
            if (cacheFlex > 0)
              Expanded(
                flex: cacheFlex,
                child: Container(color: AppColors.warning),
              ),
            if (dbFlex > 0)
              Expanded(
                flex: dbFlex,
                child: Container(color: AppColors.cyanNeon),
              ),
            if (imageFlex > 0)
              Expanded(
                flex: imageFlex,
                child: Container(color: AppColors.primary),
              ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 10,
                fontFamily: 'JetBrains Mono',
              ),
        ),
      ],
    );
  }
}

class _StorageRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  _StorageRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, color: AppColors.onSurfaceVariant, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
          ),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.onSurface,
                    fontFamily: 'JetBrains Mono',
                  ),
            ),
          ),
          if (onTap != null) ...[
            SizedBox(width: 2),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 18,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: content,
    );
  }
}
