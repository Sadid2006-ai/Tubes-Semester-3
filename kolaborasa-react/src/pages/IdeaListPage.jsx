import React, { useCallback, useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { AlertCircle, ChevronLeft, ChevronRight, Inbox, Plus } from 'lucide-react';
import api from '../services/api';
import { useAuth } from '../utils/auth';
import SearchBar from '../components/SearchBar';
import IdeaCard from '../components/IdeaCard';

export default function IdeaListPage() {
  const [searchParams, setSearchParams] = useSearchParams();
  const { user } = useAuth();

  const [locationInput, setLocationInput] = useState(searchParams.get('location') || '');
  const [categoryInput, setCategoryInput] = useState(searchParams.get('category_id') || '');
  const [categories, setCategories] = useState([]);

  const [ideas, setIdeas] = useState([]);
  const [meta, setMeta] = useState({ current_page: 1, last_page: 1, total: 0 });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const activeLocation = searchParams.get('location') || '';
  const activeCategory = searchParams.get('category_id') || '';
  const activePage = Number(searchParams.get('page') || 1);

  useEffect(() => {
    setLocationInput(activeLocation);
    setCategoryInput(activeCategory);
  }, [activeLocation, activeCategory]);

  useEffect(() => {
    api
      .get('/categories')
      .then((res) => setCategories(res.data?.data || []))
      .catch(() => setCategories([]));
  }, []);

  const fetchIdeas = useCallback(async () => {
    setLoading(true);
    setError('');

    try {
      const params = { page: activePage, per_page: 9 };
      if (activeLocation) params.location = activeLocation;
      if (activeCategory) params.category_id = activeCategory;

      const res = await api.get('/ideas', { params });
      setIdeas(res.data?.data || []);
      setMeta(res.data?.meta || { current_page: 1, last_page: 1, total: 0 });
    } catch {
      setError('Gagal memuat daftar ide. Pastikan server API sedang berjalan.');
    } finally {
      setLoading(false);
    }
  }, [activeLocation, activeCategory, activePage, user?.id]);

  useEffect(() => {
    fetchIdeas();
  }, [fetchIdeas]);

  const applyFilter = (nextLocation = locationInput, nextCategory = categoryInput) => {
    const next = new URLSearchParams();
    if (nextLocation.trim()) next.set('location', nextLocation.trim());
    if (nextCategory) next.set('category_id', nextCategory);
    next.set('page', '1');
    setSearchParams(next);
  };

  const handleCategoryChange = (val) => {
    setCategoryInput(val);
    applyFilter(locationInput, val);
  };

  const handlePageChange = (page) => {
    if (page < 1 || page > meta.last_page) return;
    const next = new URLSearchParams(searchParams);
    next.set('page', String(page));
    setSearchParams(next);
    window.scrollTo({ top: 240, behavior: 'smooth' });
  };

  const handleLikeUpdated = (ideaId, likesCount, isLiked) => {
    setIdeas((prev) =>
      prev.map((item) =>
        item.id === ideaId
          ? { ...item, likes_count: likesCount, is_liked: isLiked }
          : item
      )
    );
  };

  const resetFilters = () => {
    setLocationInput('');
    setCategoryInput('');
    setSearchParams({});
  };

  return (
    <div className="list-page">
      <section className="hero-banner hero-banner--compact">
        <div className="hero-banner__overlay" />
      </section>

      <div className="container">
        <div className="floating-search-wrap floating-search-wrap--compact">
          <SearchBar
            location={locationInput}
            onLocationChange={setLocationInput}
            categoryId={categoryInput}
            onCategoryChange={handleCategoryChange}
            categories={categories}
            totalIdeas={meta.total}
            onSearch={() => applyFilter()}
          />
        </div>

        <div className="list-header">
          <h1 className="list-header__title">List Ide</h1>
          <Link
            to="/ide/tambah"
            className="add-idea-btn"
            aria-label="Tambah ide baru"
            title="Ajukan Ide Baru"
          >
            <Plus size={24} />
          </Link>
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
            <button type="button" className="btn-primary" onClick={fetchIdeas}>
              Coba Lagi
            </button>
          </div>
        ) : ideas.length === 0 ? (
          <div className="state-box">
            <Inbox size={40} />
            <h3>Belum Ada Ide Ditemukan</h3>
            <p>
              {activeLocation || activeCategory
                ? 'Coba ubah atau reset filter pencarian Anda.'
                : 'Jadilah warga pertama yang membagikan ide untuk kemajuan kota!'}
            </p>
            <div className="state-box__actions">
              {(activeLocation || activeCategory) && (
                <button type="button" className="btn-outline" onClick={resetFilters}>
                  Reset Filter
                </button>
              )}
              <Link to="/ide/tambah" className="btn-primary">
                Ajukan Ide Baru
              </Link>
            </div>
          </div>
        ) : (
          <>
            <div className="ideas-grid">
              {ideas.map((idea) => (
                <IdeaCard
                  key={idea.id}
                  idea={idea}
                  showLike
                  onLikeUpdated={handleLikeUpdated}
                />
              ))}
            </div>

            {meta.last_page > 1 && (
              <nav className="pagination" aria-label="Navigasi halaman">
                <button
                  type="button"
                  className="pagination__btn"
                  disabled={meta.current_page <= 1}
                  onClick={() => handlePageChange(meta.current_page - 1)}
                  aria-label="Halaman sebelumnya"
                >
                  <ChevronLeft size={18} />
                </button>

                {Array.from({ length: meta.last_page }, (_, idx) => idx + 1).map((page) => (
                  <button
                    key={page}
                    type="button"
                    className={`pagination__btn ${
                      page === meta.current_page ? 'pagination__btn--active' : ''
                    }`}
                    onClick={() => handlePageChange(page)}
                  >
                    {page}
                  </button>
                ))}

                <button
                  type="button"
                  className="pagination__btn"
                  disabled={meta.current_page >= meta.last_page}
                  onClick={() => handlePageChange(meta.current_page + 1)}
                  aria-label="Halaman berikutnya"
                >
                  <ChevronRight size={18} />
                </button>
              </nav>
            )}
          </>
        )}
      </div>
    </div>
  );
}
