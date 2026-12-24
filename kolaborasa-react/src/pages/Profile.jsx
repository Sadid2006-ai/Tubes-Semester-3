import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import Navbar from "../components/Navbar";
import Footer from "../components/Footer";
import api from "../services/api";
import { useAuth } from "../utils/auth";

const USER_STORAGE_KEY = "kolaborasa_user";

export default function Profile() {
  const navigate = useNavigate();
  const { user: authUser, setUser, logout } = useAuth();

  const [form, setForm] = useState({
    name: authUser?.name || "",
    email: authUser?.email || "",
  });
  const [role, setRole] = useState(authUser?.role || "");
  const [ideasCount, setIdeasCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [errors, setErrors] = useState({});
  const [message, setMessage] = useState("");
  const [submitError, setSubmitError] = useState("");

  useEffect(() => {
    let active = true;

    const fetchProfile = async () => {
      setLoading(true);
      setSubmitError("");

      try {
        const res = await api.get("/profile");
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
        if (!active) return;
        if (err.response?.status === 401) {
          await logout();
          navigate("/login", { replace: true });
          return;
        }
        console.error("Gagal mengambil profil:", err);
        setSubmitError("Gagal memuat data profil. Pastikan backend sudah berjalan.");
      } finally {
        if (active) setLoading(false);
      }
    };

    fetchProfile();

    return () => {
      active = false;
    };
  }, [navigate, setUser, logout]);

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

  return (
    <div className="profile-page">
      <Navbar />

      <main
        className="profile-container"
        style={{ maxWidth: 640, margin: "2rem auto", padding: "0 1rem" }}
      >
        <h1>Profil Saya</h1>

        {loading ? (
          <p>Memuat profil...</p>
        ) : (
          <form onSubmit={handleSubmit} noValidate>
            {message && (
              <p style={{ color: "green", marginBottom: "1rem" }}>{message}</p>
            )}
            {submitError && (
              <p style={{ color: "crimson", marginBottom: "1rem" }}>
                {submitError}
              </p>
            )}

            <div style={{ marginBottom: "1rem" }}>
              <label htmlFor="name">Nama Lengkap</label>
              <input
                id="name"
                type="text"
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
                required
                style={{ display: "block", width: "100%", padding: "0.6rem" }}
              />
              {errors.name && (
                <span style={{ color: "crimson", fontSize: "0.85rem" }}>
                  {errors.name}
                </span>
              )}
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
              {errors.email && (
                <span style={{ color: "crimson", fontSize: "0.85rem" }}>
                  {errors.email}
                </span>
              )}
            </div>

            <p style={{ fontSize: "0.9rem", color: "#555", marginBottom: "1rem" }}>
              Role: <strong>{role || "-"}</strong> · Total Ide:{" "}
              <strong>{ideasCount}</strong>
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