import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import Navbar from "../components/Navbar";
import Footer from "../components/Footer";

function Profile() {
  const navigate = useNavigate();
  const API_BASE = (import.meta.env.VITE_API_URL || "http://127.0.0.1:8000/api").replace(/\/+$/, "");

  const [form, setForm] = useState({ name: "", email: "" });
  const [role, setRole] = useState("");
  const [ideasCount, setIdeasCount] = useState(0);
  const [activeTab, setActiveTab] = useState("overview");
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState("");
  const [errorMsg, setErrorMsg] = useState("");

  useEffect(() => {
    const token = localStorage.getItem("token");
    if (!token) {
      navigate("/login");
      return;
    }

    const controller = new AbortController();
    fetchProfile(token, controller.signal);

    return () => controller.abort();
  }, [navigate]);

  const handleUnauthorized = () => {
    localStorage.removeItem("token");
    localStorage.removeItem("user");
    navigate("/login");
  };

  const fetchProfile = async (token, signal) => {
    setLoading(true);
    setErrorMsg("");

    try {
      const res = await fetch(`${API_BASE}/profile`, {
        signal,
        headers: {
          Accept: "application/json",
          Authorization: `Bearer ${token}`,
        },
      });

      if (res.status === 401) {
        handleUnauthorized();
        return;
      }

      if (!res.ok) throw new Error(`HTTP ${res.status}`);

      const data = await res.json();
      setForm({
        name: data.user?.name ?? "",
        email: data.user?.email ?? "",
      });
      setRole(data.user?.role ?? "");
      setIdeasCount(data.stats?.ideas_count ?? 0);

      if (data.user) {
        localStorage.setItem("user", JSON.stringify(data.user));
      }
    } catch (err) {
      if (err.name === "AbortError") return;
      console.error("Error fetching profile:", err);
      setErrorMsg("Gagal memuat data profil.");
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    const token = localStorage.getItem("token");
    if (!token) {
      handleUnauthorized();
      return;
    }

    setSaving(true);
    setMessage("");
    setErrorMsg("");

    try {
      const res = await fetch(`${API_BASE}/profile`, {
        method: "PUT",
        headers: {
          Accept: "application/json",
          "Content-Type": "application/json",
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify(form),
      });

      if (res.status === 401) {
        handleUnauthorized();
        return;
      }

      const data = await res.json();

      if (!res.ok) {
        const firstError =
          data.errors?.email?.[0] ||
          data.errors?.name?.[0] ||
          data.message ||
          "Gagal memperbarui profil.";
        setErrorMsg(firstError);
        return;
      }

      setMessage(data.message || "Profil berhasil diperbarui.");
      if (data.user) {
        localStorage.setItem("user", JSON.stringify(data.user));
        setRole(data.user.role ?? role);
      }
    } catch (err) {
      console.error("Error updating profile:", err);
      setErrorMsg("Terjadi kesalahan saat menyimpan profil.");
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
    <div className="profile-page">
      <Navbar />

      <main className="profile-container" style={{ maxWidth: 640, margin: "2rem auto", padding: "0 1rem" }}>
        <h1>Profil Saya</h1>

        {loading ? (
          <p>Memuat profil...</p>
        ) : (
          <form onSubmit={handleSubmit} className="profile-form">
            {message && <p style={{ color: "green" }}>{message}</p>}
            {errorMsg && <p style={{ color: "crimson" }}>{errorMsg}</p>}

            <div style={{ marginBottom: "1rem" }}>
              <label htmlFor="name">Nama</label>
              <input
                id="name"
                type="text"
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
                required
                style={{ display: "block", width: "100%", padding: "0.6rem" }}
              />
            </div>

            <div style={{ marginBottom: "1rem" }}>
              <label htmlFor="email">Email</label>
              <input
                id="email"
                type="email"
                value={form.email}
                onChange={(e) => setForm({ ...form, email: e.target.value })}
                required
                style={{ display: "block", width: "100%", padding: "0.6rem" }}
              />
            </div>

            <p style={{ fontSize: "0.9rem", color: "#555" }}>
              Role: <strong>{role || "-"}</strong> · Total Ide: <strong>{ideasCount}</strong>
            </p>

            <button type="submit" disabled={saving}>
              {saving ? "Menyimpan..." : "Simpan Perubahan"}
            </button>
          </form>
        )}
      </main>

      <Footer />
    </div>
  );
}

export default Profile;
