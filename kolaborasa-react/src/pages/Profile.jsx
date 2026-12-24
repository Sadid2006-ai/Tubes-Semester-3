import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import Navbar from "../components/Navbar";
import Footer from "../components/Footer";
import api from "../services/api";
import { useAuth } from "../utils/auth";

const USER_STORAGE_KEY = "kolaborasa_user";

export default function Profile() {
  const navigate = useNavigate();
<<<<<<< HEAD
  const { user: authUser, setUser, logout } = useAuth();
=======
  const { user, setUser, isAuthenticated } = useAuth();
>>>>>>> 18ad1d8 (komentar lgi)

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
<<<<<<< HEAD
    let active = true;

    const fetchProfile = async () => {
      setLoading(true);
      setSubmitError("");

      try {
        const res = await api.get("/profile");
        if (!active) return;

        const profileUser = res.data?.data?.user;
        const stats = res.data?.data?.stats;

        if (profileUser) {
          setForm({
            name: profileUser.name || "",
            email: profileUser.email || "",
          });
          setRole(profileUser.role || "");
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
        setSubmitError("Gagal memuat data profil. Pastikan backend sudah berjalan.");
=======
    if (!isAuthenticated) {
      navigate("/login");
      return;
    }

    let active = true;

    const fetchProfile = async () => {
      try {
        setLoading(true);
        const res = await api.get("/profile");

        if (!active) return;

        const data = res.data;

        setForm({
          name: data.user?.name ?? "",
          email: data.user?.email ?? "",
        });

        setRole(data.user?.role ?? "");
        setIdeasCount(data.stats?.ideas_count ?? 0);

        if (data.user) {
          setUser(data.user);
          localStorage.setItem(
            "kolaborasa_user",
            JSON.stringify(data.user)
          );
        }
      } catch (error) {
        if (!active) return;

        console.error("Gagal mengambil profil:", error);
        setErrorMsg("Gagal memuat data profil.");
>>>>>>> 18ad1d8 (komentar lgi)
      } finally {
        if (active) setLoading(false);
      }
    };

    fetchProfile();

    return () => {
      active = false;
    };
<<<<<<< HEAD
  }, [navigate, setUser, logout]);

  const handleSubmit = async (e) => {
    e.preventDefault();
=======
  }, [isAuthenticated, navigate, setUser]);

  const handleSubmit = async (e) => {
    e.preventDefault();

    setSaving(true);
>>>>>>> 18ad1d8 (komentar lgi)
    setMessage("");
    setSubmitError("");
    setErrors({});
    setSaving(true);

    try {
<<<<<<< HEAD
      const res = await api.put("/profile", {
        name: form.name.trim(),
        email: form.email.trim(),
      });

      const updatedUser = res.data?.data?.user;
      if (updatedUser) {
        setUser(updatedUser);
        setRole(updatedUser.role || role);
        localStorage.setItem(USER_STORAGE_KEY, JSON.stringify(updatedUser));
      }

      setMessage(res.data?.message || "Profil berhasil diperbarui.");
    } catch (err) {
      if (err.response?.status === 401) {
        await logout();
        navigate("/login", { replace: true });
        return;
      }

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
=======
      const res = await api.put("/profile", form);
      const data = res.data;

      setMessage(data.message || "Profil berhasil diperbarui.");

      if (data.user) {
        setUser(data.user);
        localStorage.setItem(
          "kolaborasa_user",
          JSON.stringify(data.user)
        );
        setRole(data.user.role ?? role);
      }
    } catch (error) {
      console.error("Gagal memperbarui profil:", error);

      const errors = error.response?.data?.errors;

      setErrorMsg(
        errors?.email?.[0] ||
        errors?.name?.[0] ||
        error.response?.data?.message ||
        "Gagal memperbarui profil."
      );
>>>>>>> 18ad1d8 (komentar lgi)p
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="profile-page">
      <Navbar />

<<<<<<< HEAD
      <main style={{ maxWidth: 640, margin: "2rem auto", padding: "0 1rem" }}>
=======
      <main
        className="profile-container"
        style={{ maxWidth: 640, margin: "2rem auto", padding: "0 1rem" }}
      >
>>>>>>> 18ad1d8 (komentar lgi)
        <h1>Profil Saya</h1>

        {loading ? (
          <p>Memuat profil...</p>
        ) : (
          <form onSubmit={handleSubmit} noValidate>
            {message && (
              <p style={{ color: "green", marginBottom: "1rem" }}>{message}</p>
            )}
            {submitError && (
              <p style={{ color: "crimson", marginBottom: "1rem" }}>{submitError}</p>
            )}

            <div style={{ marginBottom: "1rem" }}>
              <label htmlFor="name">Nama Lengkap</label>
              <input
                id="name"
                type="text"
                value={form.name}
<<<<<<< HEAD
                onChange={(e) => setForm({ ...form, name: e.target.value })}
=======
                onChange={(e) =>
                  setForm({ ...form, name: e.target.value })
                }
                required
>>>>>>> 18ad1d8 (komentar lgi)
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
<<<<<<< HEAD
                onChange={(e) => setForm({ ...form, email: e.target.value })}
=======
                onChange={(e) =>
                  setForm({ ...form, email: e.target.value })
                }
                required
>>>>>>> 18ad1d8 (komentar lgi)
                style={{ display: "block", width: "100%", padding: "0.6rem" }}
              />
              {errors.email && (
                <span style={{ color: "crimson", fontSize: "0.85rem" }}>
                  {errors.email}
                </span>
              )}
            </div>

<<<<<<< HEAD
            <p style={{ fontSize: "0.9rem", color: "#555", marginBottom: "1rem" }}>
=======
            <p style={{ fontSize: "0.9rem", color: "#555" }}>
>>>>>>> 18ad1d8 (komentar lgi)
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
<<<<<<< HEAD
}
=======
}

export default Profile;
>>>>>>> 18ad1d8 (komentar lgi)
