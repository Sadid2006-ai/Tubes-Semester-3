import api from "../services/api";
import { useAuth } from "../utils/auth";

// di dalam Dashboard():
const { logout } = useAuth();

const fetchDashboard = async (signal) => {
  setLoading(true);
  setErrorMsg("");

  try {
    const response = await api.get("/dashboard", { signal });
    const data = response.data?.data ?? response.data;

    setDashboardData({
      user: data.user ?? null,
      summary: {
        total: data.summary?.total ?? 0,
        diajukan: data.summary?.diajukan ?? 0,
        diproses: data.summary?.diproses ?? 0,
        diterima: data.summary?.diterima ?? 0,
        realisasi_ide: data.summary?.realisasi_ide ?? 0,
        selesai: data.summary?.selesai ?? 0,
        my_ideas_count: data.summary?.my_ideas_count ?? 0,
      },
      my_recent_ideas: Array.isArray(data.my_recent_ideas) ? data.my_recent_ideas : [],
    });
  } catch (error) {
    if (error.name === "CanceledError" || error.code === "ERR_CANCELED") return;
    if (error.response?.status === 401) {
      await logout();
      navigate("/login", { replace: true });
      return;
    }
    console.error("Error fetching dashboard:", error);
    setErrorMsg("Gagal memuat data dashboard dari server.");
  } finally {
    setLoading(false);
  }
};