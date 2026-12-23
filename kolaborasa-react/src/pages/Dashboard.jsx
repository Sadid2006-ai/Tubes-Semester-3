import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import "../styles/dashboard.css";
import Navbar from "../components/Navbar";
import Footer from "../components/Footer";

const STATUS_PROGRESS = {
  Diajukan: 20,
  Diproses: 45,
  Diterima: 70,
  "Realisasi Ide": 85,
  Selesai: 100,
};

function Dashboard() {
  const navigate = useNavigate();
  const API_BASE = (import.meta.env.VITE_API_URL || "http://127.0.0.1:8000/api").replace(/\/+$/, "");
  const STORAGE_BASE = (import.meta.env.VITE_STORAGE_URL || "http://127.0.0.1:8000/storage").replace(/\/+$/, "");

  const [dashboardData, setDashboardData] = useState({
    user: null,
    summary: {
      total: 0,
      diajukan: 0,
      diproses: 0,
      diterima: 0,
      realisasi_ide: 0,
      selesai: 0,
      my_ideas_count: 0,
    },
    my_recent_ideas: [],
  });
  const [loading, setLoading] = useState(true);
  const [errorMsg, setErrorMsg] = useState("");

  useEffect(() => {
    const token = localStorage.getItem("token");
    if (!token) {
      navigate("/login");
      return;
    }

    const controller = new AbortController();
    fetchDashboard(token, controller.signal);

    return () => controller.abort();
  }, [navigate]);

  const fetchDashboard = async (token, signal) => {
    setLoading(true);
    setErrorMsg("");

    try {
      const response = await fetch(`${API_BASE}/dashboard`, {
        signal,
        headers: {
          Accept: "application/json",
          Authorization: `Bearer ${token}`,
        },
      });

      if (response.status === 401) {
        localStorage.removeItem("token");
        navigate("/login");
        return;
      }

      if (!response.ok) {
        throw new Error(`HTTP ${response.status}`);
      }

      const data = await response.json();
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
      if (error.name === "AbortError") return;
      console.error("Error fetching dashboard:", error);
      setErrorMsg("Gagal memuat data dashboard dari server.");
    } finally {
      setLoading(false);
    }
  };

  const getStatusProgress = (status) => STATUS_PROGRESS[status] ?? 10;

  const resolveImageUrl = (item) => {
    const raw = item.image_url || item.gambar || item.image;
    if (!raw) return "https://via.placeholder.com/150";
    if (/^https?:\/\//i.test(raw)) return raw;
    return `${STORAGE_BASE}/${String(raw).replace(/^\/+/, "")}`;
  };

  const { summary, my_recent_ideas: myIdeas } = dashboardData;

  return (
    <div className="dashboard-page">
      <Navbar />

      <div className="dashboard-hero">
        <div className="hero-content">
          <h1>Dashboard Tracking Ide</h1>
          <p>
            {dashboardData.user?.name
              ? `Selamat datang, ${dashboardData.user.name} — pantau perkembangan ide kota.`
              : "Pantau perkembangan ide-ide yang telah Anda kontribusikan untuk kota."}
          </p>
        </div>
      </div>

      <div className="dashboard-container">
        <section className="stats-overview">
          <div className="stat-card">
            <span className="stat-value">{summary.my_ideas_count}</span>
            <span className="stat-label">Ide Saya</span>
          </div>
          <div className="stat-card">
            <span className="stat-value">{summary.diproses}</span>
            <span className="stat-label">Dalam Proses</span>
          </div>
          <div className="stat-card">
            <span className="stat-value">{summary.selesai}</span>
            <span className="stat-label">Selesai</span>
          </div>
        </section>

        <section className="tracking-section">
          <h2>Tracking Progress Ide</h2>

          {loading ? (
            <p>Memuat data...</p>
          ) : errorMsg ? (
            <div className="empty-state">
              <p>{errorMsg}</p>
            </div>
          ) : myIdeas.length === 0 ? (
            <div className="empty-state">
              <p>Belum ada ide yang Anda unggah dari halaman Ide Publik.</p>
            </div>
          ) : (
            <div className="tracking-list">
              {myIdeas.map((item) => {
                const id = item.id ?? item.id_ide;
                const title = item.title ?? item.judul ?? "Tanpa Judul";
                const description = item.description ?? item.isi ?? "";
                const status = item.status ?? "Diajukan";
                const progress = getStatusProgress(status);
                const statusClass = status.toLowerCase().replace(/\s+/g, "-");

                return (
                  <div key={id} className="tracking-card">
                    <div className="tracking-main">
                      <div className="tracking-image">
                        <img src={resolveImageUrl(item)} alt={title} />
                      </div>
                      <div className="tracking-info">
                        <div className="tracking-header">
                          <h3>{title}</h3>
                          <span className={`status-badge ${statusClass}`}>{status}</span>
                        </div>

                        <div className="progress-container">
                          <div className="progress-bar">
                            <div className="progress-fill" style={{ width: `${progress}%` }} />
                          </div>
                          <div className="progress-steps">
                            <span className={progress >= 20 ? "active" : ""}>Diajukan</span>
                            <span className={progress >= 45 ? "active" : ""}>Diproses</span>
                            <span className={progress >= 70 ? "active" : ""}>Diterima</span>
                            <span className={progress >= 100 ? "active" : ""}>Selesai</span>
                          </div>
                        </div>
                      </div>
                    </div>

                    <div className="tracking-footer">
                      <p>{description.slice(0, 150)}{description.length > 150 ? "..." : ""}</p>
                      <div className="action-buttons">
                        <button className="btn-detail" onClick={() => navigate(`/ide/${id}`)}>
                          Detail
                        </button>
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </section>
      </div>

      <Footer />
    </div>
  );
}

export default Dashboard;