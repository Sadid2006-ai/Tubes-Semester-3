import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Footer tunggal Kolaborasa yang dipakai di akhir halaman Home dan List Ide.
class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.primary,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 600;
          final columnWidth = isWide
              ? (constraints.maxWidth - 48) / 4
              : (constraints.maxWidth - 20) / 2;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 24,
                children: [
                  SizedBox(
                    width: columnWidth,
                    child: const _FooterColumn(
                      title: 'Support',
                      items: [
                        'Help Center',
                        'Safety information',
                        'Panduan Pengajuan',
                      ],
                    ),
                  ),
                  SizedBox(
                    width: columnWidth,
                    child: const _FooterColumn(
                      title: 'Company',
                      items: [
                        'About us',
                        'Privacy policy',
                        'Community blog',
                        'Terms of service',
                      ],
                    ),
                  ),
                  SizedBox(
                    width: columnWidth,
                    child: const _FooterColumn(
                      title: 'Contact',
                      items: [
                        'FAQ',
                        'Get in touch',
                        'Partnerships',
                      ],
                    ),
                  ),
                  SizedBox(
                    width: columnWidth,
                    child: const _SocialColumn(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Divider(
                color: Colors.white.withValues(alpha: 0.18),
                height: 1,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '© Copyright Kolaborasa 2026',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                  const Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _FooterBadge(label: 'SMART CITY'),
                      _FooterBadge(label: 'KOLABORASA'),
                      _FooterBadge(label: 'OPEN IDEA'),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({
    required this.title,
    required this.items,
  });

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              item,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SocialColumn extends StatelessWidget {
  const _SocialColumn();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Social',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SocialIconButton(label: 'f'),
            _SocialIconButton(label: 'X'),
            _SocialIconButton(label: '♪'),
            _SocialIconButton(label: '▶'),
          ],
        ),
      ],
    );
  }
}

class _SocialIconButton extends StatelessWidget {
  const _SocialIconButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.primary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FooterBadge extends StatelessWidget {
  const _FooterBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
