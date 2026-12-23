import React, { useState } from "react";
import { Link, Navigate, useNavigate } from "react-router-dom";
import { AlertCircle, Mail, User } from "lucide-react";
import AuthShell from "../components/AuthShell";
import PasswordInput from "../components/PasswordInput";
import { useAuth } from "../utils/auth";

export default function RegisterPage() {
  const { register, isAuthenticated } = useAuth();
  const navigate = useNavigate();

  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [passwordConfirmation, setPasswordConfirmation] = useState("");
  const [errors, setErrors] = useState({});
  const [submitError, setSubmitError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  if (isAuthenticated && !submitting) {
    return <Navigate to="/" replace />;
  }

  const validate = () => {
    const next = {};
    if (!name.trim()) next.name = "Nama lengkap wajib diisi.";
    if (!email.trim()) next.email = "Email wajib diisi.";
    else if (!/^\S+@\S+\.\S+$/.test(email.trim()))
      next.email = "Format email tidak valid.";
    if (!password) next.password = "Password wajib diisi.";
    else if (password.length < 8)
      next.password = "Password minimal 8 karakter.";
    if (!passwordConfirmation)
      next.password_confirmation = "Konfirmasi password wajib diisi.";
    else if (password !== passwordConfirmation) {
      next.password_confirmation = "Konfirmasi password tidak cocok.";
    }
    return next;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSubmitError("");

    const nextErrors = validate();
    setErrors(nextErrors);
    if (Object.keys(nextErrors).length > 0) return;

    setSubmitting(true);
    try {
      await register({
        name: name.trim(),
        email: email.trim(),
        password,
        password_confirmation: passwordConfirmation,
      });
      navigate("/", { replace: true });
    } catch (err) {
      setSubmitting(false);
      const apiErrors = err.response?.data?.errors;
      if (apiErrors) {
        const mapped = {};
        Object.entries(apiErrors).forEach(([key, msgs]) => {
          // Backend mengirim error "confirmed" pada field password
          const field =
            key === "password" && /konfirmasi/i.test(String(msgs[0]))
              ? "password_confirmation"
              : key;
          mapped[field] = Array.isArray(msgs) ? msgs[0] : msgs;
        });
        setErrors(mapped);
      } else if (!err.response) {
        setSubmitError(
          "Tidak dapat terhubung ke server. Pastikan backend sudah berjalan.",
        );
      } else if (err.response.status === 429) {
        setSubmitError(
          "Terlalu banyak percobaan. Coba lagi beberapa saat lagi.",
        );
      } else {
        setSubmitError("Terjadi kesalahan. Silakan coba lagi.");
      }
    }
  };

  return (
    <AuthShell
      title="Daftar di"
      highlight="Kolaborasa"
      subtitle="Buat akun dan mulai bagikan ide mu untuk memajukan kota mu"
      footer={
        <>
          Sudah punya akun? <Link to="/login">Masuk di sini</Link>
        </>
      }
    >
      {submitError && (
        <div className="form-alert" role="alert">
          <AlertCircle size={18} />
          <span>{submitError}</span>
        </div>
      )}

      <form className="auth-form" onSubmit={handleSubmit} noValidate>
        <div className="auth-field">
          <label htmlFor="name">Nama Lengkap</label>
          <div
            className={`auth-input ${errors.name ? "auth-input--error" : ""}`}
          >
            <User size={18} className="auth-input__icon" />
            <input
              id="name"
              type="text"
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="Nama lengkap kamu"
              autoComplete="name"
            />
          </div>
          {errors.name && <span className="field-error">{errors.name}</span>}
        </div>

        <div className="auth-field">
          <label htmlFor="email">Email</label>
          <div
            className={`auth-input ${errors.email ? "auth-input--error" : ""}`}
          >
            <Mail size={18} className="auth-input__icon" />
            <input
              id="email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="nama@email.com"
              autoComplete="email"
            />
          </div>
          {errors.email && <span className="field-error">{errors.email}</span>}
        </div>

        <div className="auth-row">
          <div className="auth-field">
            <label htmlFor="password">Password</label>
            <PasswordInput
              id="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="Minimal 8 karakter"
              autoComplete="new-password"
              hasError={Boolean(errors.password)}
            />
            {errors.password && (
              <span className="field-error">{errors.password}</span>
            )}
          </div>

          <div className="auth-field">
            <label htmlFor="password_confirmation">Konfirmasi Password</label>
            <PasswordInput
              id="password_confirmation"
              value={passwordConfirmation}
              onChange={(e) => setPasswordConfirmation(e.target.value)}
              placeholder="Ulangi password"
              autoComplete="new-password"
              hasError={Boolean(errors.password_confirmation)}
            />
            {errors.password_confirmation && (
              <span className="field-error">
                {errors.password_confirmation}
              </span>
            )}
          </div>
        </div>

        <button type="submit" className="auth-submit" disabled={submitting}>
          {submitting ? "Memproses..." : "Daftar"}
        </button>
      </form>
    </AuthShell>
  );
}
