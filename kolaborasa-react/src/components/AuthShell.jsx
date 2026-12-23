import React from "react";

/**
 * Kerangka halaman autentikasi: latar kota (sama dengan hero Home) + kartu putih mengambang.
 */
export default function AuthShell({
  title,
  highlight,
  subtitle,
  children,
  footer,
}) {
  return (
    <section className="auth-page">
      <div className="auth-page__overlay" />
      <div className="container auth-page__inner">
        <div className="auth-card">
          <div className="auth-card__header">
            <h1 className="auth-card__title">
              {title} <span>{highlight}</span>
            </h1>
            <p className="auth-card__subtitle">{subtitle}</p>
          </div>

          {children}

          <p className="auth-card__footer">{footer}</p>
        </div>
      </div>
    </section>
  );
}
