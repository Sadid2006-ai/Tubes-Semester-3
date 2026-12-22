import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolaborasa_flutter/core/app_routes.dart';
import 'package:kolaborasa_flutter/models/category_model.dart';
import 'package:kolaborasa_flutter/models/idea_model.dart';
import 'package:kolaborasa_flutter/providers/auth_provider.dart';
import 'package:kolaborasa_flutter/providers/category_provider.dart';
import 'package:kolaborasa_flutter/providers/idea_provider.dart';
import 'package:kolaborasa_flutter/screens/home_page.dart';
import 'package:kolaborasa_flutter/screens/idea_detail_page.dart';
import 'package:kolaborasa_flutter/screens/idea_form_page.dart';
import 'package:kolaborasa_flutter/services/category_service.dart';
import 'package:kolaborasa_flutter/services/idea_service.dart';
import 'package:kolaborasa_flutter/widgets/idea_card.dart';
import 'package:kolaborasa_flutter/widgets/idea_search_card.dart';
import 'package:provider/provider.dart';

class _FakeCategoryService extends CategoryService {
  @override
  Future<List<CategoryModel>> getCategories() async => const [
        CategoryModel(
          id: 1,
          name: 'Lingkungan & Kebersihan',
          slug: 'lingkungan',
        ),
      ];
}

class _FakeIdeaService extends IdeaService {
  @override
  Future<PaginatedIdeas> getIdeas({
    int page = 1,
    int perPage = 9,
    String? location,
    int? categoryId,
    String? search,
  }) async {
    return const PaginatedIdeas(
      data: [],
      meta: IdeaMeta(currentPage: 1, lastPage: 1, perPage: 10, total: 5),
    );
  }

  @override
  Future<List<IdeaModel>> getLatestIdeas({int limit = 9}) async {
    return [
      IdeaModel(
        id: 1,
        title: 'Drone Pintar untuk Pemantauan Kota dalam Konsep Smart City',
        location: 'Bandung',
        summary:
            'Pemanfaatan drone pintar untuk memantau kondisi lalu lintas dan kebersihan kota secara berkala.',
        status: 'Disetujui',
        categoryId: 1,
        userId: 1,
        imageUrl: '',
        documentUrl: '',
        likesCount: 25,
        isLiked: false,
        canEdit: false,
        canDelete: false,
        createdAt: DateTime.utc(2024, 2, 20),
      ),
    ];
  }

  @override
  Future<IdeaModel> getIdeaDetail(int id) async {
    return IdeaModel(
      id: id,
      title: 'Taman Kota Ramah Anak dan Lansia di Pusat Kota',
      location: 'Bandung Wetan',
      summary:
          'Usulan penataan ulang ruang terbuka hijau dengan jalur kursi roda, taman bermain aman, dan pencahayaan malam.',
      status: 'Disetujui',
      categoryId: 1,
      category: const CategoryModel(
        id: 1,
        name: 'Lingkungan & Kebersihan',
        slug: 'lingkungan',
      ),
      userId: 1,
      author: const IdeaAuthor(id: 1, name: 'Budi Santoso'),
      imageUrl: '',
      documentUrl: 'http://127.0.0.1:8000/api/ideas/1/document',
      likesCount: 42,
      isLiked: true,
      canEdit: true,
      canDelete: true,
      createdAt: DateTime.utc(2024, 2, 20),
    );
  }
}

void main() {
  testWidgets('App renders MainShell with bottom navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(
            create: (_) => CategoryProvider(
              categoryService: _FakeCategoryService(),
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => IdeaProvider(
              ideaService: _FakeIdeaService(),
            ),
          ),
        ],
        child: MaterialApp(
          initialRoute: AppRoutes.shell,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Ide'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('IdeaCard 2-column and IdeaSearchCard fit 360px at 1.3x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sampleIdea = IdeaModel(
      id: 1,
      title: 'Drone Pintar untuk Pemantauan Kota dalam Konsep Smart City',
      location: 'Bandung',
      summary:
          'Dalam kegiatan pengembangan ide Smart City, masyarakat mengusulkan pemanfaatan drone pintar untuk pemantauan kota.',
      status: 'approved',
      categoryId: 1,
      userId: 1,
      imageUrl: '',
      documentUrl: '',
      likesCount: 187,
      isLiked: false,
      canEdit: false,
      canDelete: false,
      createdAt: DateTime.utc(2024, 2, 20),
    );

    final shortIdea = IdeaModel(
      id: 2,
      title: 'Ide Singkat',
      location: 'Bandung',
      summary: 'Ringkasan singkat.',
      status: 'approved',
      categoryId: 1,
      userId: 1,
      imageUrl: '',
      documentUrl: '',
      likesCount: 5,
      isLiked: false,
      canEdit: false,
      canDelete: false,
      createdAt: DateTime.utc(2024, 2, 20),
    );

    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(
            create: (_) => IdeaProvider(ideaService: _FakeIdeaService()),
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    IdeaSearchCard(
                      locationController: controller,
                      categories: const [
                        CategoryModel(
                          id: 1,
                          name: 'Lingkungan & Kebersihan',
                          slug: 'lingkungan',
                        ),
                      ],
                      selectedCategoryId: 1,
                      totalIdeas: 12,
                      onCategoryChanged: (_) {},
                      onSearch: () {},
                    ),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: IdeaCard(
                              key: const ValueKey('card_long'),
                              idea: sampleIdea,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: IdeaCard(
                              key: const ValueKey('card_short'),
                              idea: shortIdea,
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
        ),
      ),
    );

    await tester.pump();

    final longSize = tester.getSize(find.byKey(const ValueKey('card_long')));
    final shortSize = tester.getSize(find.byKey(const ValueKey('card_short')));
    expect(longSize.height, equals(shortSize.height));

    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Total Ide'), findsOneWidget);
    expect(find.text('12 Ide'), findsOneWidget);
    expect(find.text('Cari Ide'), findsOneWidget);
    expect(find.text('February 20, 2024'), findsNWidgets(2));
    expect(find.text('See more'), findsNWidgets(2));
    expect(find.text('187'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('IdeaDetailPage renders all sections at 360px and 1.3x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(
            create: (_) => IdeaProvider(ideaService: _FakeIdeaService()),
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.3),
            ),
            child: const IdeaDetailPage(ideaId: 1),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Detail Ide'), findsOneWidget);
    expect(find.text('Disetujui'), findsOneWidget);
    expect(find.text('Lingkungan & Kebersihan'), findsOneWidget);
    expect(find.text('Bandung Wetan'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Edit Ide'), 200);
    await tester.pumpAndSettle();

    expect(find.text('Lihat PDF'), findsOneWidget);
    expect(find.text('Unduh PDF'), findsOneWidget);
    expect(find.text('Suka (42)'), findsOneWidget);
    expect(find.text('Komentar'), findsOneWidget);
    expect(find.text('Edit Ide'), findsOneWidget);
    expect(find.text('Hapus Ide'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('IdeaFormPage create validation and edit prefill work at 360px',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                CategoryProvider(categoryService: _FakeCategoryService()),
          ),
          ChangeNotifierProvider(
            create: (_) => IdeaProvider(ideaService: _FakeIdeaService()),
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.3),
            ),
            child: const IdeaFormPage(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Tambah Ide'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Kirim Ide'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kirim Ide'));
    await tester.pumpAndSettle();

    expect(find.text('Gambar pendukung wajib diunggah.'), findsOneWidget);
    expect(find.text('Dokumen PDF wajib diunggah.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HomePage renders hero, banner, carousel with like at 360px',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(
            create: (_) =>
                CategoryProvider(categoryService: _FakeCategoryService()),
          ),
          ChangeNotifierProvider(
            create: (_) => IdeaProvider(ideaService: _FakeIdeaService()),
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(
              body: HomePage(onNavigateToIdeas: () {}),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('5 Ide'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('INOVASI TERBARU'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('INOVASI TERBARU'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ide Terbaru'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ide Terbaru'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('IdeaModel.fromJson handles string numeric fields from Laravel', () {
    final model = IdeaModel.fromJson({
      'id': '6',
      'title': 'Test Ide',
      'location': 'Bandung',
      'summary': 'Ringkasan ide',
      'status': 'Diajukan',
      'category_id': '1',
      'user_id': '1',
      'likes_count': '0',
      'is_liked': false,
      'can_edit': true,
      'can_delete': true,
    });
    expect(model.id, 6);
    expect(model.categoryId, 1);
    expect(model.userId, 1);
    expect(model.likesCount, 0);
  });
}
