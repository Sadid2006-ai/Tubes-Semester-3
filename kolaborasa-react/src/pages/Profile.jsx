import React, { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import api from "../services/api";
import { useAuth } from "../utils/auth";

const USER_STORAGE_KEY = "kolaborasa_user";
const DEFAULT_AVATAR =
  "https://ui-avatars.com/api/?name=User&background=32397C&color=fff&size=256";

export default function Profile() {
  const navigate = useNavigate();
  const { user: authUser, setUser, logout } = useAuth();

  const [form, setForm] = useState({
    name: authUser?.name || "",
    email: authUser?.email || "",
  });
  const [role, setRole] = useState(authUser?.role || "");
  const [ideasCount, setIdeasCount] = useState(0);
  const [activeTab, setActiveTab] = useState("overview");
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [errors, setErrors] = useState({});
  const [message, setMessage] = useState("");
  const [submitError, setSubmitError] = useState("");

  useEffect(() => {
    const controller = new AbortController();
    let active = true;

    const fetchProfile = async () => {
      setLoading(true);
      setSubmitError("");

      try {
        const res = await api.get("/profile", { signal: controller.signal });
        if (!active) return;

        const payload = res.data?.data ?? res.data;
        const profileUser = payload?.user;
        const stats = payload?.stats;

        if (profileUser) {
          setForm({
            name: profileUser.name ?? "",
            email: profileUser.email ?? "",
          });
          setRole(profileUser.role ?? "");
          setUser(profileUser);
          localStorage.setItem(USER_STORAGE_KEY, JSON.stringify(profileUser));
        }

        setIdeasCount(stats?.ideas_count ?? 0);
      } catch (err) {
        if (!active || err.name === "CanceledError" || err.code === "ERR_CANCELED") {
          return;
        }
        if (err.response?.status === 401) {
          await logout();
          navigate("/login", { replace: true });
          return;
        }
        console.error("Gagal mengambil profil:", err);
        setSubmitError(
          err.response?.data?.message ||
            "Gagal memuat data profil. Pastikan backend & sesi login aktif."
        );
      } finally {
        if (active) setLoading(false);
      }
    };

    fetchProfile();

    return () => {
      active = false;
      controller.abort();
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setMessage("");
    setSubmitError("");
    setErrors({});
    setSaving(true);

    try {
      const res = await api.put("/profile", {
        name: form.name.trim(),
        email: form.email.trim(),
      });

      const payload = res.data?.data ?? res.data;
      const updatedUser = payload?.user;

      if (updatedUser) {
        setUser(updatedUser);
        setRole(updatedUser.role ?? role);
        localStorage.setItem(USER_STORAGE_KEY, JSON.stringify(updatedUser));
      }

      setMessage(res.data?.message || "Profil berhasil diperbarui.");
    } catch (err) {
      if (err.response?.status === 401) {
        await logout();
        navigate("/login", { replace: true });
        return;
      }

      console.error("Gagal memperbarui profil:", err);
      const apiErrors = err.response?.data?.errors;

      if (apiErrors) {
        const mapped = {};
        Object.entries(apiErrors).forEach(([key, msgs]) => {
          mapped[key] = Array.isArray(msgs) ? msgs[0] : msgs;
        });
        setErrors(mapped);
        setSubmitError(err.response?.data?.message || "");
      } else if (!err.response) {
        setSubmitError("Tidak dapat terhubung ke server.");
      } else {
        setSubmitError("Gagal memperbarui profil. Silakan coba lagi.");
      }
    } finally {
      setSaving(false);
    }
  };

  const handleLogout = async () => {
    await logout();
    navigate("/login", { replace: true });
  };

  const displayName = form.name || authUser?.name || "Pengguna";
  const avatarUrl =
    authUser?.avatar_url ||
    `https://ui-avatars.com/api/?name=${encodeURIComponent(
      displayName
    )}&background=32397C&color=fff&size=256`;

  return (
    <div className="profile-page edit-profile-page">
      <header className="compact-header profile-header-bg">
        <div className="compact-header-content">
          <h1>Profil Pengguna</h1>
          <p>Kelola informasi akun dan pantau kontribusi ide Smart City Anda</p>
        </div>
      </header>

      <div className="profile-layout-container">
        <aside className="profile-sidebar" aria-label="Navigasi Profil">
  <button
    type="button"
    className={`sidebar-icon user-icon ${
      activeTab === "overview" ? "active" : ""
    }`}
    onClick={() => setActiveTab("overview")}
    title="Ringkasan Profil"
    aria-label="Ringkasan Profil"
  >
    <svg
      width="20"
      height="20"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <circle cx="12" cy="8" r="4" />
      <path d="M4 20c0-4 3.6-7 8-7s8 3 8 7" />
    </svg>
  </button>

  <button
    type="button"
    className={`sidebar-icon ${activeTab === "edit" ? "active" : ""}`}
    onClick={() => setActiveTab("edit")}
    title="Edit Profil"
    aria-label="Edit Profil"
  >
    <svg
      width="20"
      height="20"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="M12 20h9" />
      <path d="M16.5 3.5a2.121 2.121 0 1 1 3 3L7 19l-4 1 1-4 12.5-12.5z" />
    </svg>
  </button>

  <Link
    to="/ide/tambah"
    className="sidebar-icon"
    title="Tambah Ide"
    aria-label="Tambah Ide"
  >
    <svg
      width="20"
      height="20"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <circle cx="12" cy="12" r="9" />
      <path d="M12 8v8M8 12h8" />
    </svg>
  </Link>
</aside>

        <section className="profile-card-wrapper">
          <div className="profile-main-card">
            <div className="profile-avatar-container">
              <img
                src={avatarUrl || DEFAULT_AVATAR}
                alt={displayName}
                className="profile-avatar-img"
              />
            </div>

            <h2 className="profile-name">{displayName}</h2>
            <p className="profile-role">{role || "warga"}</p>
            <p className="profile-location">
              <i className="fa-solid fa-envelope" />
              <span>{form.email || authUser?.email || "-"}</span>
            </p>

            <div className="profile-stats">
              <div className="stat-box">
                <h4>{ideasCount}</h4>
                <span>Total Ide</span>
              </div>
            </div>

            <button
              type="button"
              className="btn-logout-profile"
              onClick={handleLogout}
            >
              <i className="fa-solid fa-right-from-bracket" />
              Keluar
            </button>

            <div className="profile-card-decoration" aria-hidden="true">
              <div className="decor-yellow" />
              <div className="decor-blue" />
            </div>
          </div>
        </section>

        <main className="profile-content-area">
          <div className="profile-tabs">
            <button
              type="button"
              className={activeTab === "overview" ? "active" : ""}
              onClick={() => setActiveTab("overview")}
            >
              Ringkasan
            </button>
            <button
              type="button"
              className={activeTab === "edit" ? "active" : ""}
              onClick={() => setActiveTab("edit")}
            >
              Edit Profil
            </button>
          </div>

          {loading ? (
            <div className="status-container">
              <p>Memuat profil...</p>
            </div>
          ) : submitError && !form.name && !form.email ? (
            <div className="status-container error">
              <p>{submitError}</p>
            </div>
          ) : activeTab === "overview" ? (
            <div className="profile-post-card">
              <div className="profile-post-body">
                <span className="post-date">
                  <i className="fa-solid fa-id-badge" />
                  Status Akun Aktif
                </span>
                <h4>{displayName}</h4>
                <p>Email: {form.email || "-"}</p>
                <p>Role: {role || "-"}</p>
                <p>Total Ide Terkirim: {ideasCount}</p>
              </div>
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="edit-profile-form" noValidate>
              {message && (
                <p style={{ color: "#155724", fontWeight: 600 }}>{message}</p>
              )}
              {submitError && (
                <div className="glass-error-message">{submitError}</div>
              )}

              <div className="form-group-edit">
                <label htmlFor="name">NAMA LENGKAP</label>
                <input
                  id="name"
                  type="text"
                  value={form.name}
                  onChange={(e) => setForm({ ...form, name: e.target.value })}
                  required
                />
                {errors.name && (
                  <span style={{ color: "#EA4335", fontSize: 13 }}>
                    {errors.name}
                  </span>
                )}
              </div>

              <div className="form-group-edit">
                <label htmlFor="email">EMAIL</label>
                <input
                  id="email"
                  type="email"
                  value={form.email}
                  onChange={(e) => setForm({ ...form, email: e.target.value })}
                  required
                />
                {errors.email && (
                  <span style={{ color: "#EA4335", fontSize: 13 }}>
                    {errors.email}
                  </span>
                )}
              </div>

              <div className="edit-profile-actions">
                <button
                  type="button"
                  className="btn-batal"
                  onClick={() => {
                    setForm({
                      name: authUser?.name || "",
                      email: authUser?.email || "",
                    });
                    setErrors({});
                    setMessage("");
                    setSubmitError("");
                  }}
                >
                  Batal
                </button>
                <button type="submit" className="btn-simpan" disabled={saving}>
                  {saving ? "Menyimpan..." : "Simpan Perubahan"}
                </button>
              </div>
            </form>
          )}
        </main>
      </div>
    </div>
  );
}