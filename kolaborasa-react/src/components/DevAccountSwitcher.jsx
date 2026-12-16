import React from 'react';
import { useAuth } from '../utils/auth';

/**
 * Pengalih akun uji sementara (khusus lingkungan lokal DEV).
 * Hapus pemanggilan komponen ini setelah modul login dari teman selesai.
 */
export default function DevAccountSwitcher() {
  const { user, devAccounts, switchDevAccount } = useAuth();

  if (!import.meta.env.DEV) {
    return null;
  }

  return (
    <div className="dev-switcher" role="region" aria-label="Akun Uji Lokal">
      <span className="dev-switcher__label">Mode Uji:</span>
      <button
        type="button"
        className={`dev-switcher__btn ${!user ? 'dev-switcher__btn--active' : ''}`}
        onClick={() => switchDevAccount(null)}
      >
        Tamu
      </button>
      {devAccounts.map((acc) => (
        <button
          key={acc.id}
          type="button"
          className={`dev-switcher__btn ${
            user?.id === acc.id ? 'dev-switcher__btn--active' : ''
          }`}
          onClick={() => switchDevAccount(acc)}
        >
          {acc.name} ({acc.role})
        </button>
      ))}
    </div>
  );
}
