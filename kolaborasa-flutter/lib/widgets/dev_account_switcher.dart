import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';

/// Pengalih akun uji sementara khusus mode debug (mudah dihapus nanti).
class DevAccountSwitcher extends StatelessWidget {
  const DevAccountSwitcher({super.key, this.onAccountChanged});

  final VoidCallback? onAccountChanged;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();

    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.primaryDark,
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Mode Uji:',
                style: TextStyle(
                  color: AppTheme.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              _AccountChip(
                label: 'Tamu',
                selected: auth.isGuest,
                onTap: () async {
                  await auth.switchDevAccount(null);
                  onAccountChanged?.call();
                },
              ),
              ...auth.devAccounts.map(
                (UserModel acc) => _AccountChip(
                  label: '${acc.name} (${acc.role})',
                  selected: auth.user?.id == acc.id,
                  onTap: () async {
                    await auth.switchDevAccount(acc);
                    onAccountChanged?.call();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AccountChip extends StatelessWidget {
  const _AccountChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppTheme.accent : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.primaryDark : Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
