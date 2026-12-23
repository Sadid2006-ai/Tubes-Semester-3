import React, { useState } from "react";
import { Link, Navigate, useLocation, useNavigate } from "react-router-dom";
import { AlertCircle, Mail } from "lucide-react";
import AuthShell from "../components/AuthShell";
import PasswordInput from "../components/PasswordInput";
import { useAuth } from "../utils/auth";

export default function LoginPage() {
  const { login, isAuthenticated } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const redirectTo = location.state?.from?.pathname || "/";

  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [errors, setErrors] = useState({});
  const [submitError, setSubmitError] = useState("");
  const [submitting, setSubmitting] = useState(false);

  if (isAuthenticated && !submitting) {
    return <Navigate to={redirectTo} replace />;
  }

  const validate = () => {
    const next = {};
    if (!email.trim()) next.email = "Email wajib diisi.";
    else if (!/^\S+@\S+\.\S+$/.test(email.trim()))
      next.email = "Format email tidak valid.";
    if (!password) next.password = "Password wajib diisi.";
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
      await login({ email: email.trim(), password });
      navigate(redirectTo, { replace: true });
    } catch (err) {
      setSubmitting(false);
      const apiErrors = err.response?.data?.errors;
      if (apiErrors) {
        const mapped = {};
        Object.entries(apiErrors).forEach(([key, msgs]) => {
          mapped[key] = Array.isArray(msgs) ? msgs[0] : msgs;
        });
        setErrors(mapped);
        setSubmitError(err.response?.data?.message || "");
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
      title="Masuk ke"
      highlight="Kolaborasa"
      subtitle="Login untuk membagikan dan mendukung ide memajukan kotamu"
      footer={
        <>
          Belum punya akun? <Link to="/register">Daftar sekarang</Link>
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

        <div className="auth-field">
          <label htmlFor="password">Password</label>
          <PasswordInput
            id="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            placeholder="Masukkan password"
            autoComplete="current-password"
            hasError={Boolean(errors.password)}
          />
          {errors.password && (
            <span className="field-error">{errors.password}</span>
          )}
        </div>

        <button type="submit" className="auth-submit" disabled={submitting}>
          {submitting ? "Memproses..." : "Masuk"}
        </button>
      </form>
    </AuthShell>
  );
}
