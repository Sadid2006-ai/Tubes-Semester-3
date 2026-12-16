import React, { useState } from 'react';
import { Link, NavLink, useLocation } from 'react-router-dom';
import { Menu, X } from 'lucide-react';
import { useAuth } from '../utils/auth';

export default function Navbar() {
  const [menuOpen, setMenuOpen] = useState(false);
  const { isAdmin } = useAuth();
  const { pathname } = useLocation();

  // Halaman Home dan List Ide memiliki hero di atas sehingga Navbar transparan (overlay)
  const isOverlay = pathname === '/' || pathname === '/ide';

  const navItems = [
    { to: '/', label: 'Home', end: true },
    ...(isAdmin ? [{ to: '/dashboard', label: 'Dashboard' }] : []),
    { to: '/ide', label: 'Ide' },
    { to: '/profile', label: 'Profile' },
  ];

  return (
    <header className={`navbar ${isOverlay ? 'navbar--overlay' : 'navbar--solid'}`}>
      <div className="container navbar__inner">
        <Link to="/" className="navbar__brand" onClick={() => setMenuOpen(false)}>
          KOLABORASA
        </Link>

        <nav className="navbar__links" aria-label="Navigasi utama">
          {navItems.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.end}
              className={({ isActive }) =>
                `navbar__link ${isActive ? 'navbar__link--active' : ''}`
              }
            >
              {item.label}
            </NavLink>
          ))}
        </nav>

        <button
          type="button"
          className="navbar__toggle"
          aria-label="Toggle navigasi"
          onClick={() => setMenuOpen((prev) => !prev)}
        >
          {menuOpen ? <X size={20} /> : <Menu size={20} />}
        </button>
      </div>

      {menuOpen && (
        <nav className="navbar__mobile navbar__mobile--open" aria-label="Navigasi mobile">
          {navItems.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.end}
              onClick={() => setMenuOpen(false)}
              className={({ isActive }) =>
                `navbar__link ${isActive ? 'navbar__link--active' : ''}`
              }
            >
              {item.label}
            </NavLink>
          ))}
        </nav>
      )}
    </header>
  );
}
