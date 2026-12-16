import axios from 'axios';

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://127.0.0.1:8000/api';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    Accept: 'application/json',
  },
});

// Pasang token Sanctum (atau akun uji lokal sementara) secara otomatis di setiap request
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  } else if (import.meta.env.DEV) {
    const devUserId = localStorage.getItem('dev_user_id');
    if (devUserId) {
      config.headers['X-Dev-User-Id'] = devUserId;
    }
  }

  return config;
});

export { API_BASE_URL };
export default api;
