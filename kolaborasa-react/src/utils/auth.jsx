import React, { createContext, useContext, useEffect, useState } from 'react';
import { Navigate, useLocation } from 'react-router-dom';
import api from '../services/api';

const AuthContext = createContext(null);

const USER_STORAGE_KEY = 'kolaborasa_user';
const DEV_USER_ID_KEY = 'dev_user_id';

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => {
    try {
      const saved = localStorage.getItem(USER_STORAGE_KEY);
      return saved ? JSON.parse(saved) : null;
    } catch {
      return null;
    }
  });
  const [devAccounts, setDevAccounts] = useState([]);

  // Khusus lingkungan lokal: ambil daftar 2 akun uji dari backend agar mudah switch
  useEffect(() => {
    if (!import.meta.env.DEV) return;

    api
      .get('/dev/accounts')
      .then((res) => {
        setDevAccounts(res.data?.data || []);
      })
      .catch(() => {
        setDevAccounts([]);
      });
  }, []);

  const switchDevAccount = (account) => {
    if (!account) {
      localStorage.removeItem(DEV_USER_ID_KEY);
      localStorage.removeItem(USER_STORAGE_KEY);
      localStorage.removeItem('token');
      setUser(null);
      return;
    }

    localStorage.setItem(DEV_USER_ID_KEY, String(account.id));
    localStorage.setItem(USER_STORAGE_KEY, JSON.stringify(account));
    setUser(account);
  };

  const logout = () => {
    localStorage.removeItem('token');
    localStorage.removeItem(DEV_USER_ID_KEY);
    localStorage.removeItem(USER_STORAGE_KEY);
    setUser(null);
  };

  const value = {
    user,
    setUser,
    isAuthenticated: Boolean(user),
    isAdmin: user?.role === 'admin',
    devAccounts,
    switchDevAccount,
    logout,
    canEditIdea: (idea) =>
      Boolean(user && idea && Number(idea.user_id) === Number(user.id)),
    canDeleteIdea: (idea) =>
      Boolean(
        user &&
          idea &&
          (Number(idea.user_id) === Number(user.id) || user.role === 'admin')
      ),
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth harus dipakai di dalam AuthProvider');
  }
  return ctx;
}

/**
 * Proteksi route terpusat di satu tempat.
 * Mengarahkan pengguna yang belum login ke /login.
 */
export function ProtectedRoute({ children }) {
  const { isAuthenticated } = useAuth();
  const location = useLocation();

  if (!isAuthenticated) {
    return <Navigate to="/login" state={{ from: location }} replace />;
  }

  return children;
}
