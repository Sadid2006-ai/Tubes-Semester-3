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

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.onNavigateToIdeas,
  });

  final VoidCallback onNavigateToIdeas;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _locationController = TextEditingController();
  final ScrollController _carouselController = ScrollController();

  int? _selectedCategoryId;
  int _activeCarouselIndex = 0;
  int? _lastUserId;
  double _lastStepExtent = 260;

  @override
  void initState() {
    super.initState();
    _locationController.addListener(() {
      if (mounted) setState(() {});
    });
    _carouselController.addListener(_onCarouselScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CategoryProvider>().fetchCategories();
      final ideaProvider = context.read<IdeaProvider>();
      if (ideaProvider.latestIdeas.isEmpty && !ideaProvider.homeLoading) {
        ideaProvider.fetchHomeData();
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
            context.read<IdeaProvider>().fetchHomeData();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _carouselController.removeListener(_onCarouselScroll);
    _carouselController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onCarouselScroll() {
    if (!_carouselController.hasClients || _lastStepExtent <= 0) return;
    final nextIndex = (_carouselController.offset / _lastStepExtent).round();
    if (nextIndex != _activeCarouselIndex && nextIndex >= 0) {
      setState(() => _activeCarouselIndex = nextIndex);
    }
  }

  void _scrollCarouselTo(int index, int maxCount) {
    if (!_carouselController.hasClients || maxCount <= 0) return;
    final clamped = index.clamp(0, maxCount - 1);
    final maxScroll = _carouselController.position.maxScrollExtent;
    final target = (clamped * _lastStepExtent).clamp(0.0, maxScroll);
    _carouselController.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _handleSearch() async {
    await context.read<IdeaProvider>().setFilters(
          location: _locationController.text,
          categoryId: _selectedCategoryId,
          clearCategory: _selectedCategoryId == null,
        );
    widget.onNavigateToIdeas();
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();
    final ideaProvider = context.watch<IdeaProvider>();
    final latestIdeas = ideaProvider.latestIdeas;
    final featuredIdea = latestIdeas.isNotEmpty ? latestIdeas.first : null;

    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: () => ideaProvider.fetchHomeData(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _HomeHeroWithSearch(
              searchCard: IdeaSearchCard(
                showWelcomeHeader: true,
                locationController: _locationController,
                categories: categoryProvider.categories,
                selectedCategoryId: _selectedCategoryId,
                totalIdeas: ideaProvider.totalIdeasCount,
                onCategoryChanged: (val) {
                  setState(() => _selectedCategoryId = val);
                },
                onSearch: _handleSearch,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          if (ideaProvider.homeLoading && latestIdeas.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (ideaProvider.homeError != null && latestIdeas.isEmpty)
            SliverToBoxAdapter(
              child: _HomeErrorBox(
                message: ideaProvider.homeError!,
                onRetry: () => ideaProvider.fetchHomeData(),
              ),
            )
          else ...[
            if (featuredIdea != null)
              SliverToBoxAdapter(
                child: _LatestInnovationBanner(
                  idea: featuredIdea,
                  onSeeAll: widget.onNavigateToIdeas,
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: _LatestIdeasCarouselSection(
                ideas: latestIdeas,
                controller: _carouselController,
                activeIndex: _activeCarouselIndex,
                onStepExtentChanged: (extent) => _lastStepExtent = extent,
                onPageSelected: (index) =>
                    _scrollCarouselTo(index, latestIdeas.length),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
          const SliverToBoxAdapter(child: AppFooter()),
        ],
      ),
    );
  }
}

class _HomeHeroWithSearch extends StatelessWidget {
  const _HomeHeroWithSearch({required this.searchCard});

  final Widget searchCard;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: 190,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/gambar_kota_1.jpeg',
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
          padding: const EdgeInsets.fromLTRB(16, 108, 16, 0),
          child: searchCard,
        ),
      ],
    );
  }
}

class _LatestInnovationBanner extends StatelessWidget {
  const _LatestInnovationBanner({
    required this.idea,
    required this.onSeeAll,
  });

  final IdeaModel idea;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/gambar_kota_1.jpeg',
            fit: BoxFit.cover,
          ),
        ),
        Positioned.fill(
          child: Container(
            color: AppTheme.primaryDark.withValues(alpha: 0.68),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'INOVASI TERBARU',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              Material(
                color: Colors.white.withValues(alpha: 0.90),
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.ideaDetail,
                    arguments: idea.id,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 560;
                        final imageWidget = ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 16 / 10,
                            child: _BannerNetworkImage(imageUrl: idea.imageUrl),
                          ),
                        );

                        final textWidget = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              idea.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              idea.summary,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        );

                        if (isWide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(flex: 5, child: textWidget),
                              const SizedBox(width: 16),
                              Expanded(flex: 4, child: imageWidget),
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            imageWidget,
                            const SizedBox(height: 12),
                            textWidget,
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onSeeAll,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  foregroundColor: AppTheme.textPrimary,
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('Lihat Semua'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LatestIdeasCarouselSection extends StatelessWidget {
  const _LatestIdeasCarouselSection({
    required this.ideas,
    required this.controller,
    required this.activeIndex,
    required this.onStepExtentChanged,
    required this.onPageSelected,
  });

  final List<IdeaModel> ideas;
  final ScrollController controller;
  final int activeIndex;
  final ValueChanged<double> onStepExtentChanged;
  final ValueChanged<int> onPageSelected;

  @override
  Widget build(BuildContext context) {
    if (ideas.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Center(
          child: Text(
            'Belum ada ide terbaru untuk ditampilkan.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final double cardWidth = maxW >= 720
            ? (maxW - 56) / 3
            : (maxW * 0.72).clamp(220.0, 300.0);
        const double gap = 12;
        onStepExtentChanged(cardWidth + gap);

        final safeActive = activeIndex.clamp(0, ideas.length - 1);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Ide Terbaru',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  _CarouselArrowButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: safeActive > 0
                        ? () => onPageSelected(safeActive - 1)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  _CarouselArrowButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: safeActive < ideas.length - 1
                        ? () => onPageSelected(safeActive + 1)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              controller: controller,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List.generate(ideas.length, (index) {
                    return Padding(
                      padding: EdgeInsets.only(
                        right: index == ideas.length - 1 ? 0 : gap,
                      ),
                      child: SizedBox(
                        width: cardWidth,
                        child: IdeaCard(
                          idea: ideas[index],
                          showLike: true,
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: List.generate(ideas.length, (index) {
                  final isActive = index == safeActive;
                  return InkWell(
                    onTap: () => onPageSelected(index),
                    borderRadius: BorderRadius.circular(8),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: isActive ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: isActive ? AppTheme.primary : AppTheme.border,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CarouselArrowButton extends StatelessWidget {
  const _CarouselArrowButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppTheme.border)),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 20,
            color: onTap != null ? AppTheme.primary : AppTheme.border,
          ),
        ),
      ),
    );
  }
}

class _BannerNetworkImage extends StatelessWidget {
  const _BannerNetworkImage({required this.imageUrl});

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
        size: 32,
        color: AppTheme.textSecondary,
      ),
    );
  }
}

class _HomeErrorBox extends StatelessWidget {
  const _HomeErrorBox({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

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
            color: AppTheme.danger.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: AppTheme.danger,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal Memuat Beranda',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
