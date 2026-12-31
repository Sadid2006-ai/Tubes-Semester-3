import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import {
  AlertCircle,
  CheckCircle2,
  Inbox,
  Lightbulb,
  Plus,
  RefreshCw,
  TrendingUp,
} from "lucide-react";
import api from "../services/api";
import IdeaCard from "../components/IdeaCard";
import { useAuth } from "../utils/auth";

export default function Dashboard() {
  const navigate = useNavigate();
  const { isAdmin, logout } = useAuth();
  const [dashboardData, setDashboardData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [errorMsg, setErrorMsg] = useState("");

  useEffect(() => {
    if (!isAdmin) {
      navigate("/ide", { replace: true });
    }
  }, [isAdmin, navigate]);

  useEffect(() => {
    const controller = new AbortController();

    const fetchDashboard = async () => {
      setLoading(true);
      setErrorMsg("");

      try {
        const response = await api.get("/dashboard", {
          signal: controller.signal,
        });
        setDashboardData(response.data?.data ?? response.data);
      } catch (error) {
        if (
          error.name === "CanceledError" ||
          error.code === "ERR_CANCELED"
        ) {
          return;
        }
        if (error.response?.status === 401) {
          await logout();
          navigate("/login", { replace: true });
          return;
        }
        console.error("Error fetching dashboard:", error);
        setErrorMsg("Gagal memuat data dashboard dari server.");
      } finally {
        if (!controller.signal.aborted) setLoading(false);
      }
    };

    if (isAdmin) fetchDashboard();

    return () => controller.abort();
  }, [isAdmin, logout, navigate]);

  const summary = dashboardData?.summary ?? {};
  const recentIdeas = Array.isArray(dashboardData?.recent_ideas)
    ? dashboardData.recent_ideas
    : [];

  const handleLikeUpdated = (ideaId, likesCount, isLiked) => {
    setDashboardData((prev) => {
      if (!prev) return prev;
      const list = Array.isArray(prev.recent_ideas) ? prev.recent_ideas : [];
      return {
        ...prev,
        recent_ideas: list.map((item) =>
          item.id === ideaId
            ? { ...item, likes_count: likesCount, is_liked: isLiked }
            : item
        ),
      };
    });
  };

  const stats = [
    {
      label: "Total Ide",
      value: summary.total ?? 0,
      icon: Lightbulb,
      tone: "primary",
    },
    {
      label: "Diajukan",
      value: summary.diajukan ?? 0,
      icon: Inbox,
      tone: "yellow",
    },
    {
      label: "Diproses",
      value: summary.diproses ?? 0,
      icon: RefreshCw,
      tone: "blue",
    },
    {
      label: "Selesai",
      value: summary.selesai ?? 0,
      icon: CheckCircle2,
      tone: "green",
    },
  ];

  return (
    <div className="dashboard-page">
      <section className="hero-banner hero-banner--compact dashboard-hero">
        <div className="hero-banner__overlay" />
        <div className="container dashboard-hero__content">
          <span className="dashboard-hero__eyebrow">Dashboard Admin</span>
          <h1>Kelola Inovasi Kota</h1>
          <p>Pantau ide warga dan perkembangan setiap pengajuan secara real-time.</p>
        </div>
      </section>

      <div className="container dashboard-content">
        {loading ? (
          <div className="dashboard-loading" role="status">
            <RefreshCw className="dashboard-loading__icon" size={28} />
            <p>Memuat data dashboard...</p>
          </div>
        ) : errorMsg ? (
          <div className="state-box state-box--error">
            <AlertCircle size={38} />
            <h3>Terjadi Kesalahan</h3>
            <p>{errorMsg}</p>
            <button
              type="button"
              className="btn-primary"
              onClick={() => window.location.reload()}
            >
              Coba Lagi
            </button>
          </div>
        ) : (
          <>
            <section className="dashboard-summary" aria-label="Ringkasan ide">
              {stats.map((stat) => {
                const Icon = stat.icon;
                return (
                  <article
                    className={`dashboard-stat dashboard-stat--${stat.tone}`}
                    key={stat.label}
                  >
                    <div className="dashboard-stat__icon">
                      <Icon size={22} />
                    </div>
                    <div>
                      <strong>{stat.value}</strong>
                      <span>{stat.label}</span>
                    </div>
                  </article>
                );
              })}
            </section>

            <section className="dashboard-recent">
              <div className="dashboard-section-header">
                <div>
                  <span className="dashboard-section-header__eyebrow">
                    Aktivitas Terbaru
                  </span>
                  <h2>Ide Warga Terbaru</h2>
                </div>
                <Link to="/ide" className="dashboard-view-all">
                  Lihat Semua Ide
                  <TrendingUp size={17} />
                </Link>
              </div>

              {recentIdeas.length === 0 ? (
                <div className="state-box">
                  <Inbox size={40} />
                  <h3>Belum Ada Ide</h3>
                  <p>Ide yang diajukan warga akan tampil di sini.</p>
                  <Link to="/ide/tambah" className="btn-primary">
                    <Plus size={18} />
                    Ajukan Ide
                  </Link>
                </div>
              ) : (
                <div className="ideas-grid dashboard-ideas-grid">
                  {recentIdeas.map((idea) => (
                    <div className="dashboard-idea-card" key={idea.id}>
                      <IdeaCard
                        idea={idea}
                        showLike
                        onLikeUpdated={handleLikeUpdated}
                      />
                      <span
                        className={`dashboard-status dashboard-status--${String(
                          idea.status
                        )
                          .toLowerCase()
                          .replaceAll(" ", "-")}`}
                      >
                        {idea.status}
                      </span>
                    </div>
                  ))}
                </div>
              )}
            </section>
          </>
        )}
      </div>
    </div>
  );
}