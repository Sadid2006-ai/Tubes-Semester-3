import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/CommentPage.dart';
import '../screens/auth_page.dart';
import '../screens/idea_detail_page.dart';
import '../screens/idea_form_page.dart';
import '../screens/main_shell.dart';
import '../screens/placeholder_page.dart';

/// Daftar seluruh route aplikasi Kolaborasa di satu tempat.
class AppRoutes {
  AppRoutes._();

  static const String shell = '/';
  static const String ideaDetail = '/ide/detail';
  static const String ideaCreate = '/ide/tambah';
  static const String ideaEdit = '/ide/edit';
  static const String ideaComments = '/ide/komentar';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String profile = '/profil';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case shell:
        final initialTab = settings.arguments is int ? settings.arguments as int : 0;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MainShell(initialTabIndex: initialTab),
        );

      case login:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AuthPage(),
        );

      case register:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AuthPage(isRegister: true),
        );

      case dashboard:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PlaceholderPage(
            title: 'Dashboard Admin',
            subtitle:
                'Halaman dashboard admin akan diisi oleh modul teman tim.',
            routeLabel: dashboard,
            icon: Icons.dashboard_rounded,
          ),
        );

      case profile:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PlaceholderPage(
            title: 'Profil Pengguna',
            subtitle:
                'Halaman profil pengguna akan diisi oleh modul teman tim.',
            routeLabel: profile,
            icon: Icons.person_rounded,
          ),
        );

      case ideaComments:
        final ideaId = settings.arguments is int ? settings.arguments as int : null;
        if (ideaId == null) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => const PlaceholderPage(
              title: 'Komentar Ide',
              subtitle: 'ID ide tidak valid atau tidak ditemukan.',
              routeLabel: ideaComments,
              icon: Icons.error_outline_rounded,
            ),
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Builder(
            builder: (context) {
              final userId = context.select<AuthProvider, int>(
                (auth) => auth.user?.id ?? 0,
              );
              return CommentPage(
                ideaId: ideaId,
                userId: userId,
              );
            },
          ),
        );

      case ideaDetail:
        final ideaId = settings.arguments is int ? settings.arguments as int : null;
        if (ideaId == null) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => const PlaceholderPage(
              title: 'Detail Ide',
              subtitle: 'ID ide tidak valid atau tidak ditemukan.',
              routeLabel: ideaDetail,
              icon: Icons.error_outline_rounded,
            ),
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => IdeaDetailPage(ideaId: ideaId),
        );

      case ideaCreate:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const IdeaFormPage(),
        );

      case ideaEdit:
        final ideaId = settings.arguments is int ? settings.arguments as int : null;
        if (ideaId == null) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => const PlaceholderPage(
              title: 'Edit Ide',
              subtitle: 'ID ide tidak valid atau tidak ditemukan.',
              routeLabel: ideaEdit,
              icon: Icons.error_outline_rounded,
            ),
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => IdeaFormPage(ideaId: ideaId),
        );

      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PlaceholderPage(
            title: 'Halaman Tidak Ditemukan',
            subtitle: 'Route yang diminta tidak tersedia.',
            routeLabel: '404',
            icon: Icons.error_outline_rounded,
          ),
        );
    }
  }
}
