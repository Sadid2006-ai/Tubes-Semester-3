import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/idea_model.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _handlingAuthRedirect = false;
  static const List<String> _ideaStatuses = [
    'Diajukan',
    'Diproses',
    'Diterima',
    'Realisasi Ide',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadDashboard();
    });
  }

  Future<void> _handleUnauthorized() async {
    if (_handlingAuthRedirect || !mounted) return;
    _handlingAuthRedirect = true;
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
      case 'direalisasikan':
      case 'realisasi ide':
        return AppTheme.success;
      case 'diterima':
        return const Color(0xFF0284C7);
      case 'diproses':
        return const Color(0xFFD97706);
      default:
        return AppTheme.primary;
    }
  }

  Future<void> _showStatusDialog(IdeaModel idea) async {
    final dashboardProvider = context.read<DashboardProvider>();
    final messenger = ScaffoldMessenger.of(context);
    var selectedStatus = idea.status;
    final statuses = _ideaStatuses.contains(selectedStatus)
        ? _ideaStatuses
        : [selectedStatus, ..._ideaStatuses];
    var saving = false;
    String? errorMessage;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Ubah Status Ide'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Perbarui perkembangan untuk "${idea.title}".'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedStatus,
                decoration: const InputDecoration(labelText: 'Status ide'),
                items: statuses
                    .map(
                      (status) =>
                          DropdownMenuItem(value: status, child: Text(status)),
                    )
                    .toList(),
                onChanged: saving
                    ? null
                    : (value) {
                        if (value == null) return;
                        setDialogState(() {
                          selectedStatus = value;
                          errorMessage = null;
                        });
                      },
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  errorMessage!,
                  style: const TextStyle(color: AppTheme.danger),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving
                  ? null
                  : () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: saving || selectedStatus == idea.status
                  ? null
                  : () async {
                      setDialogState(() {
                        saving = true;
                        errorMessage = null;
                      });
                      try {
                        await dashboardProvider.updateIdeaStatus(
                          ideaId: idea.id,
                          status: selectedStatus,
                        );
                        if (!mounted || !dialogContext.mounted) return;
                        Navigator.of(dialogContext).pop();
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Status ide berhasil diperbarui.'),
                          ),
                        );
                      } catch (error) {
                        if (!dialogContext.mounted) return;
                        setDialogState(() {
                          saving = false;
                          errorMessage = error.toString();
                        });
                      }
                    },
              child: Text(saving ? 'Menyimpan...' : 'Simpan Status'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final auth = context.watch<AuthProvider>();

    if (provider.unauthorized) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _handleUnauthorized(),
      );
    }

    final summary = provider.summary;
    final displayName = provider.data.user?.name ?? auth.user?.name ?? 'Admin';

    final statCards = [
      ('Total Ide', summary.total, AppTheme.primary),
      ('Diajukan', summary.diajukan, const Color(0xFF4F46E5)),
      ('Diproses', summary.diproses, const Color(0xFFD97706)),
      ('Diterima', summary.diterima, const Color(0xFF0284C7)),
      ('Realisasi Ide', summary.realisasiIde, const Color(0xFF0D9488)),
      ('Selesai', summary.selesai, AppTheme.success),
      ('Ide Saya', summary.myIdeasCount, const Color(0xFF7C3AED)),
    ];

    final body = RefreshIndicator(
      onRefresh: () => provider.loadDashboard(force: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dashboard Kolaborasa',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Halo, $displayName — pantau status aspirasi & inovasi warga.',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    foregroundColor: AppTheme.textPrimary,
                  ),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.ideaCreate),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ide'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (provider.loading && summary.total == 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (provider.errorMessage != null && summary.total == 0)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      provider.errorMessage!,
                      style: const TextStyle(color: AppTheme.danger),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => provider.loadDashboard(force: true),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: statCards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.75,
              ),
              itemBuilder: (context, index) {
                final (label, value, color) = statCards[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$value',
                              style: TextStyle(
                                color: color,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Seluruh Ide Warga',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context)
                          .pushNamed(AppRoutes.shell, arguments: 2),
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (provider.data.recentIdeas.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Belum ada ide warga yang diajukan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              )
            else
              ...provider.data.recentIdeas.map(
                (idea) => _DashboardIdeaTile(
                  idea: idea,
                  statusColor: _statusColor(idea.status),
                  onTap: () =>
                      Navigator.of(context)
                          .pushNamed(AppRoutes.ideaDetail, arguments: idea.id),
                  onChangeStatus: auth.isAdmin
                      ? () => _showStatusDialog(idea)
                      : null,
                ),
              ),
          ],
        ],
      ),
    );

    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: body,
    );
  }
}

class _DashboardIdeaTile extends StatelessWidget {
  const _DashboardIdeaTile({
    required this.idea,
    required this.statusColor,
    required this.onTap,
    this.onChangeStatus,
  });

  final IdeaModel idea;
  final Color statusColor;
  final VoidCallback onTap;
  final VoidCallback? onChangeStatus;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        title: Text(
          idea.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${idea.author?.name ?? 'Warga'} · '
          '${idea.location.isNotEmpty ? idea.location : idea.summary}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                idea.status,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onChangeStatus != null)
              IconButton(
                onPressed: onChangeStatus,
                tooltip: 'Ubah status',
                icon: const Icon(Icons.edit_outlined),
                color: AppTheme.primary,
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ),
    );
  }
}
