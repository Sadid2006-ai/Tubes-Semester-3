import React from "react";
import { Navigate, Route, Routes } from "react-router-dom";
import Layout from "./components/Layout";
import HomePage from "./pages/HomePage";
import IdeaListPage from "./pages/IdeaListPage";
import IdeaDetailPage from "./pages/IdeaDetailPage";
import IdeaFormPage from "./pages/IdeaFormPage";
import PlaceholderPage from "./pages/PlaceholderPage";
import LoginPage from "./pages/LoginPage";
import RegisterPage from "./pages/RegisterPage";
import Profile from "./pages/Profile";
import { ProtectedRoute } from "./utils/auth";

export default function App() {
  return (
    <Layout>
      <Routes>
        {/* Halaman Utama (Tahap 7) */}
        <Route path="/" element={<HomePage />} />

        {/* Daftar & Detail Ide (Tahap 5) */}
        <Route path="/ide" element={<IdeaListPage />} />
        <Route path="/news" element={<Navigate to="/ide" replace />} />
        <Route path="/ide/:id" element={<IdeaDetailPage />} />

        {/* Form Tambah & Edit Ide (Tahap 6) - dilindungi login */}
        <Route
          path="/ide/tambah"
          element={
            <ProtectedRoute>
              <IdeaFormPage />
            </ProtectedRoute>
          }
        />
        <Route
          path="/ide/:id/edit"
          element={
            <ProtectedRoute>
              <IdeaFormPage />
            </ProtectedRoute>
          }
        />

        {/* Auth */}
        <Route path="/login" element={<LoginPage />} />
        <Route path="/register" element={<RegisterPage />} />

        {/* Profil - dilindungi login */}
        <Route
          path="/profile"
          element={
            <ProtectedRoute>
              <Profile />
            </ProtectedRoute>
          }
        />

        {/* Halaman Placeholder untuk Bagian Teman */}
        <Route
          path="/dashboard"
          element={
            <PlaceholderPage
              title="Dashboard Admin"
              description="Halaman Dashboard Admin (ubah status ide & kelola kategori) dikerjakan oleh rekan tim."
            />
          }
        />
        <Route
          path="/ide/:id/komentar"
          element={
            <PlaceholderPage
              title="Komentar Ide"
              description="Halaman Komentar dikerjakan oleh rekan tim."
              showIdeaId
            />
          }
        />

        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </Layout>
  );
}