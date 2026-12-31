import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import api from "../services/api";
import { useAuth } from "../utils/auth";
import IdeaCard from "../components/IdeaCard";

const USER_STORAGE_KEY = "kolaborasa_user";
const DEFAULT_AVATAR =
  "https://ui-avatars.com/api/?name=User&background=32397C&color=fff&size=256";
const STATUS_CLASS = {
  Diajukan: "status-badge--submitted",
  Diproses: "status-badge--process",
  Diterima: "status-badge--accepted",
  "Realisasi Ide": "status-badge--realization",
  Selesai: "status-badge--done",
};

function Profile() {
  const navigate = useNavigate();
  const { user: authUser, setUser, logout } = useAuth();

  const [form, setForm] = useState({
    name: authUser?.name || "",
    email: authUser?.email || "",
  });
  const [role, setRole] = useState(authUser?.role || "");
  const [ideasCount, setIdeasCount] = useState(0);
  const [ideas, setIdeas] = useState([]);
  const [activeTab, setActiveTab] = useState("overview");
  const [isEditModalOpen, setIsEditModalOpen] = useState(false);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [errors, setErrors] = useState({});
  const [message, setMessage] = useState("");
  const [errorMsg, setErrorMsg] = useState("");

  useEffect(() => {
    const controller = new AbortController();
    let active = true;

    const fetchProfile = async () => {
      setLoading(true);
      setErrorMsg("");
      setMessage("");
      setIsEditModalOpen(false);
      setActiveTab("overview");
      setForm({
        name: authUser?.name || "",
        email: authUser?.email || "",
      });
      setRole(authUser?.role || "");
      setIdeasCount(0);
      setIdeas([]);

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
        setIdeas(Array.isArray(payload?.ideas) ? payload.ideas : []);
      } catch (err) {
        if (
          !active ||
          err.name === "CanceledError" ||
          err.code === "ERR_CANCELED"
        ) {
          return;
        }
        if (err.response?.status === 401) {
          await logout();
          navigate("/login", { replace: true });
          return;
        }
        console.error("Error fetching profile:", err);
        setErrorMsg(
          err.response?.data?.message ||
            "Gagal memuat data profil. Pastikan sesi login & backend aktif."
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
    // Reload the profile when the active Mode Uji account changes.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [authUser?.id]);

  useEffect(() => {
    if (!message) return;
    const timer = setTimeout(() => setMessage(""), 4000);
    return () => clearTimeout(timer);
  }, [message]);

  useEffect(() => {
    if (!isEditModalOpen) return undefined;

    const handleEscape = (event) => {
      if (event.key === "Escape" && !saving) {
        setIsEditModalOpen(false);
        setErrors({});
        setErrorMsg("");
      }
    };

    const previousOverflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    document.addEventListener("keydown", handleEscape);

    return () => {
      document.body.style.overflow = previousOverflow;
      document.removeEventListener("keydown", handleEscape);
    };
  }, [isEditModalOpen, saving]);

  const openEditModal = () => {
    setForm({
      name: form.name || authUser?.name || "",
      email: form.email || authUser?.email || "",
    });
    setErrors({});
    setErrorMsg("");
    setIsEditModalOpen(true);
  };

  const closeEditModal = () => {
    setIsEditModalOpen(false);
    setErrors({});
    setErrorMsg("");
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setMessage("");
    setErrorMsg("");
    setErrors({});

    const trimmedName = form.name.trim();
    const trimmedEmail = form.email.trim();
    const localErrors = {};
    if (!trimmedName) localErrors.name = "Nama lengkap wajib diisi.";
    if (!trimmedEmail) localErrors.email = "Email wajib diisi.";

    if (Object.keys(localErrors).length > 0) {
      setErrors(localErrors);
      setErrorMsg("Periksa kembali input Anda.");
      return;
    }

    setSaving(true);

    try {
      const res = await api.put("/profile", {
        name: trimmedName,
        email: trimmedEmail,
      });

      const payload = res.data?.data ?? res.data;
      const updatedUser = payload?.user;

      if (updatedUser) {
        setUser(updatedUser);
        setRole(updatedUser.role ?? role);
        setForm({
          name: updatedUser.name ?? trimmedName,
          email: updatedUser.email ?? trimmedEmail,
        });
        localStorage.setItem(USER_STORAGE_KEY, JSON.stringify(updatedUser));
      }

      setMessage(res.data?.message || "Profil berhasil diperbarui.");
      setIsEditModalOpen(false);
    } catch (err) {
      if (err.response?.status === 401) {
        await logout();
        navigate("/login", { replace: true });
        return;
      }

      console.error("Error updating profile:", err);
      const apiErrors = err.response?.data?.errors;

      if (apiErrors) {
        const mapped = {};
        Object.entries(apiErrors).forEach(([key, msgs]) => {
          mapped[key] = Array.isArray(msgs) ? msgs[0] : msgs;
        });
        setErrors(mapped);
        setErrorMsg(err.response?.data?.message || "Periksa kembali input Anda.");
      } else if (!err.response) {
        setErrorMsg("Tidak dapat terhubung ke server.");
      } else {
        setErrorMsg(err.response?.data?.message || "Gagal memperbarui profil.");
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
              activeTab === "overview" && !isEditModalOpen ? "active" : ""
            }`}
            onClick={() => setActiveTab("overview")}
            title="Ringkasan Profil"
            aria-label="Ringkasan Profil"
          >
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <circle cx="12" cy="8" r="4" />
              <path d="M4 20c0-4 3.6-7 8-7s8 3 8 7" />
            </svg>
          </button>

          <button
            type="button"
            className={`sidebar-icon ${isEditModalOpen ? "active" : ""}`}
            onClick={openEditModal}
            title="Edit Profil"
            aria-label="Edit Profil"
          >
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <path d="M12 20h9" />
              <path d="M16.5 3.5a2.121 2.121 0 1 1 3 3L7 19l-4 1 1-4 12.5-12.5z" />
            </svg>
          </button>

          <Link to="/ide/tambah" className="sidebar-icon" title="Tambah Ide" aria-label="Tambah Ide">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <circle cx="12" cy="12" r="9" />
              <path d="M12 8v8M8 12h8" />
            </svg>
          </Link>
        </aside>

        <section className="profile-card-wrapper">
          <div className="profile-main-card">
            <div className="profile-avatar-container">
              <img src={avatarUrl || DEFAULT_AVATAR} alt={displayName} className="profile-avatar-img" />
            </div>

            <h2 className="profile-name">{displayName}</h2>
            <p className="profile-role">{role || "warga"}</p>
            <p className="profile-location">
              <i className="fa-solid fa-envelope" aria-hidden="true" />
              <span>{form.email || authUser?.email || "-"}</span>
            </p>

            <div className="profile-stats">
              <div className="stat-box">
                <h4>{ideasCount}</h4>
                <span>Total Ide</span>
              </div>
            </div>

            <button type="button" className="btn-logout-profile" onClick={handleLogout}>
              <i className="fa-solid fa-right-from-bracket" aria-hidden="true" />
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
              className={activeTab === "ideas" ? "active" : ""}
              onClick={() => setActiveTab("ideas")}
            >
              Ide Saya
            </button>
          </div>

          {message && (
            <div className="profile-alert profile-alert-success" role="status" style={{ marginBottom: 16 }}>
              <i className="fa-solid fa-circle-check" aria-hidden="true" />
              <span>{message}</span>
              <button type="button" className="profile-alert-close" onClick={() => setMessage("")} aria-label="Tutup notifikasi">
                ×
              </button>
            </div>
          )}

          {loading ? (
            <div className="status-container">
              <p>Memuat profil...</p>
            </div>
          ) : errorMsg && !isEditModalOpen ? (
            <div className="status-container error">
              <p>{errorMsg}</p>
            </div>
          ) : activeTab === "overview" ? (
            <div className="profile-post-card">
              <div className="profile-post-body">
                <span className="post-date">
                  <i className="fa-solid fa-id-badge" aria-hidden="true" />
                  Status Akun Aktif
                </span>
                <h4>{displayName}</h4>
                <p>Email: {form.email || "-"}</p>
                <p>Role: {role || "-"}</p>
                <p>Total Ide Terkirim: {ideasCount}</p>
              </div>
            </div>
          ) : ideas.length > 0 ? (
            <div className="profile-ideas-grid">
              {ideas.map((idea) => (
                <article className="profile-idea-item" key={idea.id}>
                  <IdeaCard idea={idea} showLike={false} />
                  <span
                    className={`status-badge profile-idea-status ${
                      STATUS_CLASS[idea.status] || ""
                    }`}
                  >
                    Status: {idea.status}
                  </span>
                </article>
              ))}
            </div>
          ) : (
            <div className="state-box">
              <i className="fa-regular fa-lightbulb" aria-hidden="true" />
              <h3>Belum Ada Ide</h3>
              <p>Ide yang Anda ajukan akan tampil di sini.</p>
              <Link to="/ide/tambah" className="btn-primary">
                Ajukan Ide
              </Link>
            </div>
          )}
        </main>
      </div>

      {isEditModalOpen && (
        <div
          className="profile-modal-backdrop"
          role="dialog"
          aria-modal="true"
          aria-labelledby="edit-profile-modal-title"
          onClick={(e) => {
            if (e.target === e.currentTarget && !saving) closeEditModal();
          }}
        >
          <div className="profile-modal-card">
            <div className="profile-modal-header">
              <h3 id="edit-profile-modal-title">Edit Profil</h3>
              <button
                type="button"
                className="profile-modal-close"
                onClick={closeEditModal}
                disabled={saving}
                aria-label="Tutup pop-up"
              >
                ×
              </button>
            </div>

            <form onSubmit={handleSubmit} className="edit-profile-form" noValidate>
              {errorMsg && (
                <div className="profile-alert profile-alert-error" role="alert">
                  <i className="fa-solid fa-circle-exclamation" aria-hidden="true" />
                  <span>{errorMsg}</span>
                  <button type="button" className="profile-alert-close" onClick={() => setErrorMsg("")} aria-label="Tutup notifikasi">
                    ×
                  </button>
                </div>
              )}

              <div className="form-group-edit">
                <label htmlFor="modal-name">NAMA LENGKAP</label>
                <input
                  id="modal-name"
                  type="text"
                  value={form.name}
                  onChange={(e) => setForm({ ...form, name: e.target.value })}
                  required
                />
                {errors.name && <span style={{ color: "#EA4335", fontSize: 13 }}>{errors.name}</span>}
              </div>

              <div className="form-group-edit">
                <label htmlFor="modal-email">EMAIL</label>
                <input
                  id="modal-email"
                  type="email"
                  value={form.email}
                  onChange={(e) => setForm({ ...form, email: e.target.value })}
                  required
                />
                {errors.email && <span style={{ color: "#EA4335", fontSize: 13 }}>{errors.email}</span>}
              </div>

              <div className="edit-profile-actions">
                <button type="button" className="btn-batal" onClick={closeEditModal} disabled={saving}>
                  Batal
                </button>
                <button type="submit" className="btn-simpan" disabled={saving}>
                  {saving ? "Menyimpan..." : "Simpan Perubahan"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}

export default Profile;