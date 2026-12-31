import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/idea_model.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/idea_provider.dart';
import '../widgets/app_footer.dart';
import '../widgets/idea_card.dart';
import '../widgets/idea_search_card.dart';

class IdeaListPage extends StatefulWidget {
  const IdeaListPage({super.key});

  @override
  State<IdeaListPage> createState() => _IdeaListPageState();
}

class _IdeaListPageState extends State<IdeaListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _locationController = TextEditingController();
  int? _lastUserId;
  String _lastSyncedLocation = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _locationController.addListener(() {
      if (mounted) setState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ideaProvider = context.read<IdeaProvider>();
      _lastSyncedLocation = ideaProvider.locationFilter;
      _locationController.text = ideaProvider.locationFilter;
      context.read<CategoryProvider>().fetchCategories();
      if (ideaProvider.ideas.isEmpty && !ideaProvider.listLoading) {
        ideaProvider.fetchIdeas(refresh: true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentUserId = context.watch<AuthProvider>().user?.id;
    if (_lastUserId != currentUserId) {
      final isFirstInit = _lastUserId == null && currentUserId == null;
      _lastUserId = currentUserId;
      if (!isFirstInit) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<IdeaProvider>().fetchIdeas(refresh: true);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 220) {
      context.read<IdeaProvider>().loadMoreIdeas();
    }
  }

  Future<void> _applySearch({int? categoryId, bool clearCategory = false}) async {
    await context.read<IdeaProvider>().setFilters(
          location: _locationController.text,
          categoryId: categoryId,
          clearCategory: clearCategory,
        );
  }

  Future<void> _resetFilters() async {
    _locationController.clear();
    await context.read<IdeaProvider>().resetFilters();
  }

  void _openCreateIdea() {
    final auth = context.read<AuthProvider>();
    if (auth.isGuest) {
      Navigator.of(context).pushNamed(AppRoutes.login);
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.ideaCreate);
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final ideaProvider = context.watch<IdeaProvider>();

    if (_lastSyncedLocation != ideaProvider.locationFilter) {
      _lastSyncedLocation = ideaProvider.locationFilter;
      _locationController.text = ideaProvider.locationFilter;
    }

    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: () => ideaProvider.fetchIdeas(refresh: true),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _CompactHeroWithSearch(
              searchCard: IdeaSearchCard(
                locationController: _locationController,
                categories: categoryProvider.categories,
                selectedCategoryId: ideaProvider.categoryIdFilter,
                totalIdeas: ideaProvider.totalIdeasCount,
                onCategoryChanged: (val) => _applySearch(
                  categoryId: val,
                  clearCategory: val == null,
                ),
                onSearch: () => _applySearch(),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'List Ide',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _openCreateIdea,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                    child: const Icon(Icons.add_rounded, size: 22),
                  ),
                ],
              ),
            ),
          ),
          if (ideaProvider.listLoading && ideaProvider.ideas.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (ideaProvider.listError != null && ideaProvider.ideas.isEmpty)
            SliverToBoxAdapter(
              child: _StateMessageBox(
                icon: Icons.error_outline_rounded,
                isError: true,
                title: 'Terjadi Kesalahan',
                message: ideaProvider.listError!,
                primaryLabel: 'Coba Lagi',
                onPrimary: () => ideaProvider.fetchIdeas(refresh: true),
              ),
            )
          else if (ideaProvider.ideas.isEmpty)
            SliverToBoxAdapter(
              child: _StateMessageBox(
                icon: Icons.inbox_outlined,
                isError: false,
                title: 'Belum Ada Ide Ditemukan',
                message: (ideaProvider.locationFilter.isNotEmpty ||
                        ideaProvider.categoryIdFilter != null)
                    ? 'Coba ubah atau reset filter pencarian Anda.'
                    : 'Jadilah warga pertama yang membagikan ide untuk kemajuan kota!',
                primaryLabel: 'Ajukan Ide Baru',
                onPrimary: _openCreateIdea,
                secondaryLabel: (ideaProvider.locationFilter.isNotEmpty ||
                        ideaProvider.categoryIdFilter != null)
                    ? 'Reset Filter'
                    : null,
                onSecondary: _resetFilters,
              ),
            )
          else
            _ResponsiveIdeasGridSliver(ideas: ideaProvider.ideas),
          if (ideaProvider.loadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 28),
          ),
          const SliverToBoxAdapter(
            child: AppFooter(),
          ),
        ],
      ),
    );
  }
}

class _CompactHeroWithSearch extends StatelessWidget {
  const _CompactHeroWithSearch({required this.searchCard});

  final Widget searchCard;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: 150,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/gambar_kota_2.jpeg',
                fit: BoxFit.cover,
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.primaryDark.withValues(alpha: 0.55),
                      AppTheme.primaryDark.withValues(alpha: 0.25),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 84, 16, 0),
          child: searchCard,
        ),
      ],
    );
  }
}

/// Grid dinamis: 2 kolom di HP dan 3 kolom di tablet (>= 720 px)
/// tanpa tinggi kartu tetap agar tidak pernah overflow.
class _ResponsiveIdeasGridSliver extends StatelessWidget {
  const _ResponsiveIdeasGridSliver({required this.ideas});

  final List<IdeaModel> ideas;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.crossAxisExtent >= 720 ? 3 : 2;
        final rowCount = (ideas.length / crossAxisCount).ceil();

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.builder(
            itemCount: rowCount,
            itemBuilder: (context, rowIndex) {
              final start = rowIndex * crossAxisCount;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: List.generate(crossAxisCount, (colIndex) {
                      final itemIndex = start + colIndex;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: colIndex == 0 ? 0 : 6,
                            right: colIndex == crossAxisCount - 1 ? 0 : 6,
                          ),
                          child: itemIndex < ideas.length
                              ? IdeaCard(idea: ideas[itemIndex], showLike: true)
                              : const SizedBox.shrink(),
                        ),
                      );
                    }),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _StateMessageBox extends StatelessWidget {
  const _StateMessageBox({
    required this.icon,
    required this.isError,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final bool isError;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isError
                ? AppTheme.danger.withValues(alpha: 0.3)
                : AppTheme.border,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 40,
              color: isError ? AppTheme.danger : AppTheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                if (secondaryLabel != null && onSecondary != null)
                  OutlinedButton(
                    onPressed: onSecondary,
                    child: Text(secondaryLabel!),
                  ),
                ElevatedButton(
                  onPressed: onPrimary,
                  child: Text(primaryLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
