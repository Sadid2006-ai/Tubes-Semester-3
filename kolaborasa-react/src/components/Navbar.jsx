import React, { useState } from "react";
import { Link, NavLink, useLocation, useNavigate } from "react-router-dom";
import { LogOut, Menu, X } from "lucide-react";
import { useAuth } from "../utils/auth";

export default function Navbar() {
  const [menuOpen, setMenuOpen] = useState(false);
  const { isAdmin, isAuthenticated, user, logout } = useAuth();
  const { pathname } = useLocation();
  const navigate = useNavigate();

  // Halaman Home dan List Ide memiliki hero di atas sehingga Navbar transparan (overlay)
  const isOverlay = ["/", "/ide", "/dashboard", "/login", "/register", "/profile"].includes(pathname);

  const navItems = [
    { to: "/", label: "Home", end: true },
    ...(isAdmin ? [{ to: "/dashboard", label: "Dashboard" }] : []),
    { to: "/ide", label: "Ide" },
    { to: "/profile", label: "Profile" },
  ];

  const handleLogout = async () => {
    setMenuOpen(false);
    await logout();
    navigate("/", { replace: true });
  };

  const authActions = isAuthenticated ? (
    <>
      <span className="navbar__user" title={user?.email}>
        {user?.name}
      </span>
      <button
        type="button"
        className="navbar__btn navbar__btn--ghost"
        onClick={handleLogout}
      >
        <LogOut size={15} /> Keluar
      </button>
    </>
  ) : (
    <>
      <Link
        to="/login"
        className="navbar__btn navbar__btn--ghost"
        onClick={() => setMenuOpen(false)}
      >
        Masuk
      </Link>
      <Link
        to="/register"
        className="navbar__btn navbar__btn--accent"
        onClick={() => setMenuOpen(false)}
      >
        Daftar
      </Link>
    </>
  );

  return (
    <header
      className={`navbar ${isOverlay ? "navbar--overlay" : "navbar--solid"}`}
    >
      <div className="container navbar__inner">
        <Link
          to="/"
          className="navbar__brand"
          onClick={() => setMenuOpen(false)}
        >
          KOLABORASA
        </Link>

        <div className="navbar__right">
          <nav className="navbar__links" aria-label="Navigasi utama">
            {navItems.map((item) => (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.end}
                className={({ isActive }) =>
                  `navbar__link ${isActive ? "navbar__link--active" : ""}`
                }
              >
                {item.label}
              </NavLink>
            ))}
          </nav>

          <div className="navbar__auth">{authActions}</div>
        </div>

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
        <nav
          className="navbar__mobile navbar__mobile--open"
          aria-label="Navigasi mobile"
        >
          {navItems.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.end}
              onClick={() => setMenuOpen(false)}
              className={({ isActive }) =>
                `navbar__link ${isActive ? "navbar__link--active" : ""}`
              }
            >
              {item.label}
            </NavLink>
          ))}
          <div className="navbar__mobile-auth">{authActions}</div>
        </nav>
      )}
    </header>
  );
}
