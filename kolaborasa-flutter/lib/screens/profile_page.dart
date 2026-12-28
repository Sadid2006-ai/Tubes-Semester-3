import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _activeTab = 0; // 0 = Ringkasan, 1 = Edit Profil
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _initializedForm = false;
  bool _handlingAuthRedirect = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (!auth.isGuest) {
        context.read<ProfileProvider>().loadProfile(auth: auth);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _syncFormIfNeeded(String name, String email) {
    if (_initializedForm) return;
    _nameController.text = name;
    _emailController.text = email;
    _initializedForm = true;
  }

  Future<void> _handleUnauthorized() async {
    if (_handlingAuthRedirect || !mounted) return;
    _handlingAuthRedirect = true;
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  String _avatarUrl(String name) {
    final encoded = Uri.encodeComponent(name.trim().isEmpty ? 'User' : name);
    return 'https://ui-avatars.com/api/?name=$encoded&background=32397C&color=fff&size=256';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = context.watch<ProfileProvider>();

    if (profile.unauthorized) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _handleUnauthorized(),
      );
    }

    if (auth.isGuest) {
      final guestBody = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 56,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Profil Pengguna',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Anda sedang berada di mode Tamu. Silakan masuk untuk mengakses profil Anda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.login),
                    child: const Text('Masuk ke Akun'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      return widget.showAppBar
          ? Scaffold(
              appBar: AppBar(title: const Text('Profil')),
              body: guestBody,
            )
          : guestBody;
    }

    final activeUser = profile.profileUser ?? auth.user;
    final displayName = activeUser?.name.isNotEmpty == true
        ? activeUser!.name
        : 'Pengguna';
    final displayEmail = activeUser?.email ?? '-';
    final displayRole = activeUser?.role.isNotEmpty == true
        ? activeUser!.role
        : 'warga';

    _syncFormIfNeeded(displayName, activeUser?.email ?? '');

    final content = RefreshIndicator(
      onRefresh: () => profile.loadProfile(auth: auth),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header mirip compact-header profile-header-bg
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profil Pengguna',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Kelola informasi akun dan pantau kontribusi ide Smart City Anda',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Kartu profil utama + dekorasi kuning/biru
          Card(
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned(
                  right: -24,
                  top: -24,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  left: -28,
                  bottom: -28,
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: const Color(0xFF32397C),
                        backgroundImage: NetworkImage(_avatarUrl(displayName)),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayRole,
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.email_outlined,
                            size: 16,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              displayEmail,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${profile.ideasCount}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary,
                              ),
                            ),
                            const Text(
                              'Total Ide',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.ideaCreate),
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 18,
                            ),
                            label: const Text('Tambah Ide'),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.danger,
                              side: const BorderSide(color: AppTheme.danger),
                            ),
                            onPressed: _handleLogout,
                            icon: const Icon(Icons.logout, size: 18),
                            label: const Text('Keluar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Tabs: Ringkasan / Edit Profil
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Ringkasan')),
              ButtonSegment(value: 1, label: Text('Edit Profil')),
            ],
            selected: {_activeTab},
            onSelectionChanged: (selection) {
              setState(() => _activeTab = selection.first);
            },
          ),
          const SizedBox(height: 14),

          if (profile.loading && profile.profileUser == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_activeTab == 0)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 18,
                          color: AppTheme.primary,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Status Akun Aktif',
                          style: TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Email: $displayEmail'),
                    Text('Role: $displayRole'),
                    Text('Total Ide Terkirim: ${profile.ideasCount}'),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (profile.message != null) ...[
                        Text(
                          profile.message!,
                          style: const TextStyle(
                            color: AppTheme.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (profile.submitError != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.danger.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            profile.submitError!,
                            style: const TextStyle(color: AppTheme.danger),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      const Text(
                        'NAMA LENGKAP',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          errorText: profile.fieldErrors['name'],
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'EMAIL',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          errorText: profile.fieldErrors['email'],
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Email wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: profile.saving
                                ? null
                                : () {
                                    _nameController.text =
                                        activeUser?.name ?? '';
                                    _emailController.text =
                                        activeUser?.email ?? '';
                                    profile.clearFeedback();
                                  },
                            child: const Text('Batal'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: profile.saving
                                ? null
                                : () async {
                                    if (!_formKey.currentState!.validate())
                                      return;
                                    final ok = await profile.updateProfile(
                                      name: _nameController.text,
                                      email: _emailController.text,
                                      auth: auth,
                                    );
                                    if (ok && mounted) {
                                      setState(() => _activeTab = 0);
                                    }
                                  },
                            child: Text(
                              profile.saving
                                  ? 'Menyimpan...'
                                  : 'Simpan Perubahan',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (!widget.showAppBar) return content;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Pengguna')),
      body: content,
    );
  }
}
