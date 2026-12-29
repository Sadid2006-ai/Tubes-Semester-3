import React, { useEffect, useState } from 'react';
import { Link, useParams, useNavigate } from 'react-router-dom';
import { ArrowLeft, Heart, MessageCircle, Star } from 'lucide-react';
import api from '../services/api';
import { useAuth } from '../utils/auth';

function Komentar() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { isAuthenticated, user } = useAuth();

  const [komentar, setKomentar] = useState([]);
  const [isiKomentar, setIsiKomentar] = useState('');
  const [rating, setRating] = useState(5);
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [idea, setIdea] = useState(null);

  // Mengambil komentar dari backend
  const fetchKomentar = async () => {
    try {
      setLoading(true);

      const res = await api.get(`/komentar/ide/${id}`);
      setKomentar(res.data?.data || []);
    } catch (error) {
      console.error('Gagal mengambil komentar:', error);
      setKomentar([]);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchKomentar();

    api
      .get(`/ideas/${id}`)
      .then((res) => setIdea(res.data?.data || null))
      .catch(() => setIdea(null));
  }, [id]);

  // Mengirim komentar
  const handleSubmit = async (e) => {
    e.preventDefault();

    if (!isAuthenticated || !user?.id) {
      navigate('/login');
      return;
    }

    if (!isiKomentar.trim()) {
      alert('Komentar tidak boleh kosong.');
      return;
    }

    if (submitting) return;

    try {
      setSubmitting(true);

      await api.post('/komentar', {
        idea_id: Number(id),
        user_id: Number(user.id),
        content: isiKomentar,
        rating: Number(rating),
      });

      setIsiKomentar('');
      setRating(5);

      await fetchKomentar();

      alert('Komentar berhasil ditambahkan.');
    } catch (error) {
      console.error('Gagal mengirim komentar:', error);
      alert(
        error.response?.data?.message ||
        'Gagal mengirim komentar.'
      );
    } finally {
      setSubmitting(false);
    }
  };

  // Like dan unlike komentar
  const handleLike = async (commentId) => {
    if (!isAuthenticated || !user?.id) {
      navigate('/login');
      return;
    }

    try {
      await api.post(`/komentar/${commentId}/like`, {
        user_id: Number(user.id),
      });

      await fetchKomentar();
    } catch (error) {
      console.error('Gagal memberikan like:', error);
      alert(
        error.response?.data?.message ||
        'Gagal memberikan like.'
      );
    }
  };

  // Menampilkan rating bintang
  const renderStars = (nilai) => {
    const score = Number(nilai) || 0;
    return (
      <span className="komentar-rating-stars" aria-label={`Rating ${score} dari 5`}>
        {[1, 2, 3, 4, 5].map((star) => (
          <Star
            key={star}
            size={15}
            fill={star <= score ? 'currentColor' : 'none'}
            className={star <= score ? 'komentar-rating-star--active' : ''}
          />
        ))}
      </span>
    );
  };

  return (
    <div className="komentar-page">
      <section className="komentar-hero">
        <div className="komentar-hero__overlay" />
        <div className="container komentar-hero__content">
          <Link to={`/ide/${id}`} className="komentar-back">
            <ArrowLeft size={18} />
            Kembali ke Detail Ide
          </Link>
          <span className="komentar-hero__eyebrow">Forum Diskusi</span>
          <h1>{idea?.title || 'Diskusi Ide'}</h1>
          <p>Berikan tanggapan dan masukan terhadap ide yang dipublikasikan.</p>
        </div>
      </section>

      <main className="container komentar-layout">
        <section className="komentar-form-card" aria-labelledby="komentar-form-title">
          <div className="komentar-form-card__header">
            <div className="komentar-form-card__icon">
              <MessageCircle size={22} />
            </div>
            <div>
              <span>Tanggapan Warga</span>
              <h2 id="komentar-form-title">Tulis Komentar</h2>
            </div>
          </div>

          <form onSubmit={handleSubmit} className="komentar-form">
            <label htmlFor="komentar-content">Komentar</label>
            <textarea
              id="komentar-content"
              value={isiKomentar}
              onChange={(e) => setIsiKomentar(e.target.value)}
              placeholder="Tulis komentar Anda..."
              rows={5}
            />

            <div className="komentar-form__footer">
              <div className="rating-group">
                <label htmlFor="komentar-rating">Rating</label>
                <select
                  id="komentar-rating"
                  value={rating}
                  onChange={(e) => setRating(Number(e.target.value))}
                >
                  {[1, 2, 3, 4, 5].map((nilai) => (
                    <option key={nilai} value={nilai}>
                      {nilai} dari 5
                    </option>
                  ))}
                </select>
              </div>

              <button
                type="submit"
                className="btn-kirim"
                disabled={submitting}
              >
                {submitting ? 'Mengirim...' : 'Kirim Komentar'}
              </button>
            </div>
          </form>
        </section>

        <section className="komentar-list-section" aria-labelledby="komentar-list-title">
          <div className="komentar-list-header">
            <h2 id="komentar-list-title">Semua Komentar</h2>
            <span>{komentar.length} tanggapan</span>
          </div>

          <div className="komentar-list">
            {loading ? (
              <div className="komentar-empty-state">Memuat komentar...</div>
            ) : komentar.length === 0 ? (
              <div className="komentar-empty-state">
                <MessageCircle size={38} />
                <h3>Belum Ada Komentar</h3>
                <p>Jadilah yang pertama memberikan tanggapan untuk ide ini.</p>
              </div>
            ) : (
              komentar.map((item) => (
                <article className="komentar-card" key={item.id}>
                  <div className="komentar-card__header">
                    <div className="komentar-avatar">
                      {(item.user?.name || 'P').charAt(0).toUpperCase()}
                    </div>
                    <div className="komentar-card__identity">
                      <h3>{item.user?.name || 'Pengguna'}</h3>
                      {renderStars(item.rating)}
                    </div>
                  </div>

                  <p className="isi-komentar">{item.content}</p>

                  <button
                    type="button"
                    className="btn-like"
                    onClick={() => handleLike(item.id)}
                  >
                    <Heart size={16} />
                    <span>{item.likes_count || 0}</span>
                  </button>
                </article>
              ))
            )}
          </div>
        </section>
      </main>
    </div>
  );
}

export default Komentar;
