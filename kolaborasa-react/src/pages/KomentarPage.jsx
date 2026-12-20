
import React, { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import '../styles/komentar.css';
import Navbar from '../components/Navbar';
import Footer from '../components/Footer';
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

  // Mengambil data komentar
  const fetchKomentar = async () => {
    setLoading(true);

    try {
      const res = await api.get(`/komentar/ide/${id}`);
      setKomentar(res.data?.data || []);
    } catch (error) {
      console.error('Gagal mengambil komentar:', error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchKomentar();
  }, [id]);

  // Menambahkan komentar
  const handleSubmit = async (e) => {
    e.preventDefault();

    if (!isAuthenticated) {
      navigate('/login');
      return;
    }

    if (!isiKomentar.trim()) {
      alert('Komentar tidak boleh kosong');
      return;
    }

    if (submitting) return;

    setSubmitting(true);

    try {
      await api.post('/komentar', {
        id_ide: Number(id),
        id_user: user.id,
        isi_komentar: isiKomentar,
        rating: Number(rating),
      });

      setIsiKomentar('');
      setRating(5);

      await fetchKomentar();

    } catch (error) {
      console.error('Gagal mengirim komentar:', error);
      alert(error.response?.data?.message || 'Gagal mengirim komentar');
    } finally {
      setSubmitting(false);
    }
  };

  // Memberikan like
  const handleLike = async (idKomentar) => {
    if (!isAuthenticated) {
      navigate('/login');
      return;
    }

    try {
      await api.post(`/komentar/${idKomentar}/like`);
      await fetchKomentar();
    } catch (error) {
      console.error('Gagal memberikan like:', error);
    }
  };

  const renderStars = (nilai) => {
    return '★'.repeat(Number(nilai) || 0);
  };

  return (
    <div className="komentar-page">
      <Navbar />

      <div className="komentar-header">
        <h1>Forum Diskusi</h1>
        <p>
          Berikan tanggapan dan masukan
          terhadap ide yang dipublikasikan.
        </p>
      </div>

      <div className="komentar-form-container">
        <h2>Tulis Komentar</h2>

        <form onSubmit={handleSubmit}>
          <textarea
            value={isiKomentar}
            onChange={(e) => setIsiKomentar(e.target.value)}
            placeholder="Tulis komentar Anda..."
          />

          <div className="rating-group">
            <label>Rating :</label>

            <select
              value={rating}
              onChange={(e) => setRating(Number(e.target.value))}
            >
              {[1, 2, 3, 4, 5].map((nilai) => (
                <option key={nilai} value={nilai}>
                  {nilai} ⭐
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
        </form>
      </div>

      <div className="komentar-list">
        {loading ? (
          <div className="empty-state">Memuat komentar...</div>
        ) : komentar.length === 0 ? (
          <div className="empty-state">
            Belum ada komentar.
          </div>
        ) : (
          komentar.map((item) => (
            <div
              className="komentar-card"
              key={item.id_komentar}
            >
              <div className="komentar-top">
                <h3>{item.nama}</h3>

                <span className="rating-star">
                  {renderStars(item.rating)}
                </span>
              </div>

              <p className="isi-komentar">
                {item.isi_komentar}
              </p>

              <button
                className="btn-like"
                onClick={() => handleLike(item.id_komentar)}
              >
                ❤️ {item.jumlah_like}
              </button>
            </div>
          ))
        )}
      </div>

      <Footer />
    </div>
  );
}

export default Komentar;
