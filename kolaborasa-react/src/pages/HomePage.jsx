import React, { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { AlertCircle, ArrowRight, ChevronLeft, ChevronRight, Inbox } from 'lucide-react';
import api from '../services/api';
import { useAuth } from '../utils/auth';
import SearchBar from '../components/SearchBar';
import IdeaCard from '../components/IdeaCard';

export default function HomePage() {
  const navigate = useNavigate();
  const { user } = useAuth();

  const [location, setLocation] = useState('');
  const [categoryId, setCategoryId] = useState('');
  const [categories, setCategories] = useState([]);
  const [totalIdeas, setTotalIdeas] = useState(0);
  const [latestIdeas, setLatestIdeas] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [reloadKey, setReloadKey] = useState(0);
  const [slideIndex, setSlideIndex] = useState(0);

  useEffect(() => {
    let cancelled = false;

    Promise.all([
      api.get('/categories'),
      api.get('/ideas/latest', { params: { limit: 9 } }),
      api.get('/ideas', { params: { per_page: 1 } }),
    ])
      .then(([catRes, latestRes, countRes]) => {
        if (cancelled) return;
        setError('');
        setCategories(catRes.data?.data || []);
        setLatestIdeas(latestRes.data?.data || []);
        setTotalIdeas(countRes.data?.meta?.total ?? 0);
      })
      .catch(() => {
        if (cancelled) return;
        setError('Gagal memuat data terbaru. Pastikan server API sedang berjalan.');
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });

    return () => {
      cancelled = true;
    };
  }, [reloadKey, user?.id]);

  const handleRetry = () => {
    setError('');
    setLoading(true);
    setReloadKey((prev) => prev + 1);
  };

  const handleLikeUpdated = (ideaId, likesCount, isLiked) => {
    setLatestIdeas((prev) =>
      prev.map((item) =>
        item.id === ideaId
          ? { ...item, likes_count: likesCount, is_liked: isLiked }
          : item
      )
    );
  };

  const handleSearch = (nextCategory = categoryId) => {
    const params = new URLSearchParams();
    if (location.trim()) params.set('location', location.trim());
    if (nextCategory) params.set('category_id', nextCategory);
    const qs = params.toString();
    navigate(qs ? `/ide?${qs}` : '/ide');
  };

  const featuredIdea = latestIdeas[0] || null;
  const pageSize = 3;
  const totalSlides = Math.max(1, Math.ceil(latestIdeas.length / pageSize));
  const safeSlideIndex = Math.min(slideIndex, totalSlides - 1);
  const visibleIdeas = latestIdeas.slice(
    safeSlideIndex * pageSize,
    safeSlideIndex * pageSize + pageSize
  );

  return (
    <div className="home-page">
      {/* Hero Section */}
      <section className="hero-banner">
        <div className="hero-banner__overlay" />
      </section>

      {/* Floating Search Card */}
      <div className="container">
        <div className="floating-search-wrap">
          <SearchBar
            title={{ prefix: 'Selamat Datang di', highlight: 'Kolaborasa' }}
            subtitle="Bagikan ide mu untuk memajukan kota mu"
            location={location}
            onLocationChange={setLocation}
            categoryId={categoryId}
            onCategoryChange={(val) => {
              setCategoryId(val);
              handleSearch(val);
            }}
            categories={categories}
            totalIdeas={totalIdeas}
            onSearch={() => handleSearch()}
          />
        </div>
      </div>

      {/* Banner Inovasi Terbaru (dari ide terbaru di database) */}
      <section className="innovation-banner">
        <div className="innovation-banner__overlay" />
        <div className="container innovation-banner__inner">
          <h2 className="innovation-banner__heading">INOVASI TERBARU</h2>

          <div className="innovation-spotlight">
            <div className="innovation-spotlight__text">
              <h3>
                {featuredIdea
                  ? featuredIdea.title
                  : 'Berbagai Ide Inovatif untuk Mewujudkan Smart City'}
              </h3>
              <p>
                {featuredIdea
                  ? featuredIdea.summary
                  : 'Sejumlah warga menuangkan ide-ide inovatif yang dapat mendukung pengembangan konsep Smart City di Indonesia demi menjawab tantangan perkotaan.'}
              </p>
            </div>

            <Link
              to={featuredIdea ? `/ide/${featuredIdea.id}` : '/ide'}
              className="innovation-spotlight__thumb-wrap"
            >
              <img
                src={featuredIdea ? featuredIdea.image_url : '/images/hero-city.jpg'}
                alt={featuredIdea ? featuredIdea.title : 'Smart City Kolaborasa'}
                className="innovation-spotlight__thumb"
              />
            </Link>
          </div>

          <Link to="/ide" className="innovation-banner__cta">
            <span>Lihat semua</span>
            <ArrowRight size={16} />
          </Link>
        </div>
      </section>

      {/* Carousel Ide Terbaru */}
      <section className="latest-section">
        <div className="container">
          <div className="latest-section__header">
            <h2 className="latest-section__title">Ide Terbaru</h2>

            <div className="carousel-controls">
              <button
                type="button"
                className="carousel-btn"
                aria-label="Slide sebelumnya"
                disabled={safeSlideIndex === 0}
                onClick={() => setSlideIndex((prev) => Math.max(0, prev - 1))}
              >
                <ChevronLeft size={18} />
              </button>
              <button
                type="button"
                className="carousel-btn"
                aria-label="Slide berikutnya"
                disabled={safeSlideIndex >= totalSlides - 1}
                onClick={() =>
                  setSlideIndex((prev) => Math.min(totalSlides - 1, prev + 1))
                }
              >
                <ChevronRight size={18} />
              </button>
            </div>
          </div>

          {loading ? (
            <div className="ideas-grid">
              {[1, 2, 3].map((n) => (
                <div key={n} className="idea-skeleton">
                  <div className="idea-skeleton__img" />
                  <div className="idea-skeleton__line idea-skeleton__line--sm" />
                  <div className="idea-skeleton__line idea-skeleton__line--lg" />
                  <div className="idea-skeleton__line idea-skeleton__line--md" />
                </div>
              ))}
            </div>
          ) : error ? (
            <div className="state-box state-box--error">
              <AlertCircle size={36} />
              <h3>Terjadi Kesalahan</h3>
              <p>{error}</p>
              <button type="button" className="btn-primary" onClick={handleRetry}>
                Coba Lagi
              </button>
            </div>
          ) : visibleIdeas.length === 0 ? (
            <div className="state-box">
              <Inbox size={40} />
              <h3>Belum Ada Ide Terbaru</h3>
              <p>Ayo bagikan ide pertamamu untuk memajukan kota!</p>
              <Link to="/ide/tambah" className="btn-primary">
                Ajukan Ide Baru
              </Link>
            </div>
          ) : (
            <>
              <div className="ideas-grid">
                {visibleIdeas.map((idea) => (
                  <IdeaCard
                    key={idea.id}
                    idea={idea}
                    showLike
                    onLikeUpdated={handleLikeUpdated}
                  />
                ))}
              </div>

              {totalSlides > 1 && (
                <div className="carousel-dots" aria-label="Indikator slide">
                  {Array.from({ length: totalSlides }, (_, idx) => (
                    <button
                      key={idx}
                      type="button"
                      className={`carousel-dot ${
                        idx === safeSlideIndex ? 'carousel-dot--active' : ''
                      }`}
                      aria-label={`Slide ${idx + 1}`}
                      onClick={() => setSlideIndex(idx)}
                    />
                  ))}
                </div>
              )}
            </>
          )}
        </div>
      </section>
    </div>
  );
}
