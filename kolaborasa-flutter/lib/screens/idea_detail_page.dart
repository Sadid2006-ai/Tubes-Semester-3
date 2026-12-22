import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/api_config.dart';
import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/idea_model.dart';
import '../providers/auth_provider.dart';
import '../providers/idea_provider.dart';

class IdeaDetailPage extends StatefulWidget {
  const IdeaDetailPage({super.key, required this.ideaId});

  final int ideaId;

  @override
  State<IdeaDetailPage> createState() => _IdeaDetailPageState();
}

class _IdeaDetailPageState extends State<IdeaDetailPage> {
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<IdeaProvider>().fetchIdeaDetail(widget.ideaId);
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('MMMM d, y', 'en_US').format(date.toLocal());
  }

  Uri _buildDocumentUri(IdeaModel idea, {required bool download}) {
    final raw = idea.documentUrl.isNotEmpty
        ? idea.documentUrl
        : '${ApiConfig.baseUrl}/ideas/${idea.id}/document';
    final uri = Uri.parse(raw);
    if (!download) return uri;
    final params = Map<String, String>.from(uri.queryParameters);
    params['download'] = '1';
    return uri.replace(queryParameters: params);
  }

  Future<void> _openDocument(IdeaModel idea, {required bool download}) async {
    final uri = _buildDocumentUri(idea, download: download);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka dokumen PDF.')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka tautan dokumen PDF.')),
      );
    }
  }

  Future<void> _handleLike(IdeaModel idea) async {
    final auth = context.read<AuthProvider>();
    if (auth.isGuest) {
      Navigator.of(context).pushNamed(AppRoutes.login);
      return;
    }
    final ideaProvider = context.read<IdeaProvider>();
    if (ideaProvider.isLiking(idea.id)) return;
    try {
      await ideaProvider.toggleLike(idea);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _handleEdit(IdeaModel idea) async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.ideaEdit,
      arguments: idea.id,
    );
    if (result == true && mounted) {
      context.read<IdeaProvider>().fetchIdeaDetail(widget.ideaId);
    }
  }

  Future<void> _confirmDelete(IdeaModel idea) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Ide'),
        content: Text(
          'Apakah Anda yakin ingin menghapus ide "${idea.title}"? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await context.read<IdeaProvider>().deleteIdea(idea.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ide berhasil dihapus.')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ideaProvider = context.watch<IdeaProvider>();
    final selected = ideaProvider.selectedIdea;
    final idea = (selected != null && selected.id == widget.ideaId)
        ? selected
        : null;
    final isLoading = ideaProvider.detailLoading && idea == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Ide'),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: AppTheme.primary,
          onRefresh: () => ideaProvider.fetchIdeaDetail(widget.ideaId),
          child: _buildBody(context, ideaProvider, idea, isLoading),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    IdeaProvider ideaProvider,
    IdeaModel? idea,
    bool isLoading,
  ) {
    if (isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 180),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (ideaProvider.detailError != null && idea == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 60),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.danger.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 44,
                  color: AppTheme.danger,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Gagal Memuat Detail Ide',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  ideaProvider.detailError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ideaProvider.fetchIdeaDetail(widget.ideaId),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (idea == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 160),
          Center(child: Text('Ide tidak ditemukan.')),
        ],
      );
    }

    final isLiking = ideaProvider.isLiking(idea.id);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: _DetailNetworkImage(imageUrl: idea.imageUrl),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatusBadge(status: idea.status),
                if (idea.category != null && idea.category!.name.isNotEmpty)
                  _CategoryBadge(label: idea.category!.name),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              idea.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.3,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _MetaItem(
                  icon: Icons.location_on_outlined,
                  text: idea.location.isNotEmpty ? idea.location : '-',
                ),
                _MetaItem(
                  icon: Icons.calendar_today_outlined,
                  text: _formatDate(idea.createdAt),
                ),
                _MetaItem(
                  icon: Icons.person_outline_rounded,
                  text: idea.author?.name.isNotEmpty == true
                      ? idea.author!.name
                      : 'Warga',
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Ide',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    idea.summary,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dokumen Pendukung (PDF)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (idea.documentUrl.isNotEmpty)
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _openDocument(idea, download: false),
                          icon: const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 18,
                          ),
                          label: const Text('Lihat PDF'),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _openDocument(idea, download: true),
                          icon: const Icon(Icons.download_rounded, size: 18),
                          label: const Text('Unduh PDF'),
                        ),
                      ],
                    )
                  else
                    const Text(
                      'Tidak ada dokumen PDF terlampir.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton.icon(
                  onPressed: isLiking ? null : () => _handleLike(idea),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: idea.isLiked
                        ? AppTheme.primary
                        : const Color(0xFFF1F5F9),
                    foregroundColor:
                        idea.isLiked ? Colors.white : AppTheme.textPrimary,
                    elevation: 0,
                  ),
                  icon: Icon(
                    idea.isLiked
                        ? Icons.thumb_up_rounded
                        : Icons.thumb_up_outlined,
                    size: 18,
                  ),
                  label: Text('Suka (${idea.likesCount})'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.ideaComments,
                    arguments: idea.id,
                  ),
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 18,
                  ),
                  label: const Text('Komentar'),
                ),
              ],
            ),
            if (idea.canEdit || idea.canDelete) ...[
              const SizedBox(height: 18),
              const Divider(color: AppTheme.border),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (idea.canEdit)
                    ElevatedButton.icon(
                      onPressed: _deleting ? null : () => _handleEdit(idea),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        foregroundColor: AppTheme.textPrimary,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit Ide'),
                    ),
                  if (idea.canDelete)
                    OutlinedButton.icon(
                      onPressed:
                          _deleting ? null : () => _confirmDelete(idea),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.danger,
                        side: const BorderSide(color: AppTheme.danger),
                      ),
                      icon: _deleting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text(_deleting ? 'Menghapus...' : 'Hapus Ide'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailNetworkImage extends StatelessWidget {
  const _DetailNetworkImage({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _placeholder(isError: true);
    }
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _placeholder(isError: false);
      },
      errorBuilder: (context, error, stackTrace) {
        return _placeholder(isError: true);
      },
    );
  }

  Widget _placeholder({required bool isError}) {
    return Container(
      color: const Color(0xFFE2E8F0),
      alignment: Alignment.center,
      child: Icon(
        isError ? Icons.broken_image_outlined : Icons.image_outlined,
        size: 40,
        color: AppTheme.textSecondary,
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final lower = status.toLowerCase();
    final Color bg;
    final Color fg;

    if (lower.contains('setuju') ||
        lower.contains('approved') ||
        lower.contains('selesai')) {
      bg = AppTheme.success.withValues(alpha: 0.12);
      fg = AppTheme.success;
    } else if (lower.contains('tolak') || lower.contains('reject')) {
      bg = AppTheme.danger.withValues(alpha: 0.12);
      fg = AppTheme.danger;
    } else {
      bg = AppTheme.accent.withValues(alpha: 0.28);
      fg = const Color(0xFF854D0E);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.primary,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppTheme.primary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
