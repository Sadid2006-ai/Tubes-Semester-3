import React, { useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import {
  AlertCircle,
  ArrowLeft,
  Calendar,
  Download,
  ExternalLink,
  FileText,
  MapPin,
  MessageSquare,
  Pencil,
  ThumbsUp,
  Trash2,
  User,
} from 'lucide-react';
import api from '../services/api';
import { useAuth } from '../utils/auth';

const STATUS_CLASS = {
  Diajukan: 'status-badge--submitted',
  Diproses: 'status-badge--process',
  Diterima: 'status-badge--accepted',
  'Realisasi Ide': 'status-badge--realization',
  Selesai: 'status-badge--done',
};

function formatDate(dateStr) {
  if (!dateStr) return '-';
  return new Date(dateStr).toLocaleDateString('id-ID', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  });
}

export default function IdeaDetailPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { isAuthenticated, user, canEditIdea, canDeleteIdea } = useAuth();

  const [idea, setIdea] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [liking, setLiking] = useState(false);
  const [deleting, setDeleting] = useState(false);
  const [showDeleteConfirm, setShowDeleteConfirm] = useState(false);
  const [showPdfPreview, setShowPdfPreview] = useState(false);

  const loadDetail = async () => {
    setLoading(true);
    setError('');
    try {
      const res = await api.get(`/ideas/${id}`);
      setIdea(res.data?.data || null);
    } catch (err) {
      setError(
        err.response?.status === 404
          ? 'Ide tidak ditemukan.'
          : 'Gagal memuat detail ide.'
      );
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadDetail();
  }, [id, user?.id]);

  const handleToggleLike = async () => {
    if (!isAuthenticated) {
      navigate('/login');
      return;
    }
    if (!idea || liking) return;

    setLiking(true);
    try {
      const res = idea.is_liked
        ? await api.delete(`/ideas/${idea.id}/like`)
        : await api.post(`/ideas/${idea.id}/like`);

      const updated = res.data?.data;
      if (updated) {
        setIdea((prev) => ({
          ...prev,
          likes_count: updated.likes_count,
          is_liked: updated.is_liked,
        }));
      }
    } catch (err) {
      if (err.response?.status === 401) {
        navigate('/login');
      }
    } finally {
      setLiking(false);
    }
  };

  const handleDelete = async () => {
    if (!idea || deleting) return;
    setDeleting(true);
    try {
      await api.delete(`/ideas/${idea.id}`);
      navigate('/ide', { replace: true });
    } catch (err) {
      setError(err.response?.data?.message || 'Gagal menghapus ide.');
      setShowDeleteConfirm(false);
    } finally {
      setDeleting(false);
    }
  };

  if (loading) {
    return (
      <section className="detail-page">
        <div className="container">
          <div className="detail-card detail-card--loading">Memuat detail ide...</div>
        </div>
      </section>
    );
  }

  if (error || !idea) {
    return (
      <section className="detail-page">
        <div className="container">
          <div className="state-box state-box--error">
            <AlertCircle size={36} />
            <h3>{error || 'Ide tidak ditemukan'}</h3>
            <Link to="/ide" className="btn-primary">
              Kembali ke List Ide
            </Link>
          </div>
        </div>
      </section>
    );
  }

  const allowEdit = Boolean(idea.can_edit || canEditIdea(idea));
  const allowDelete = Boolean(idea.can_delete || canDeleteIdea(idea));

  return (
    <section className="detail-page">
      <div className="container">
        <Link to="/ide" className="back-link">
          <ArrowLeft size={18} />
          <span>Kembali ke List Ide</span>
        </Link>

        <article className="detail-card">
          <div className="detail-card__image-wrap">
            <img src={idea.image_url} alt={idea.title} className="detail-card__image" />
          </div>

          <div className="detail-card__content">
            <div className="detail-card__badges">
              <span className={`status-badge ${STATUS_CLASS[idea.status] || ''}`}>
                {idea.status}
              </span>
              {idea.category && (
                <span className="category-badge">{idea.category.name}</span>
              )}
            </div>

            <h1 className="detail-card__title">{idea.title}</h1>

            <div className="detail-card__meta">
              <span>
                <MapPin size={16} />
                {idea.location}
              </span>
              <span>
                <Calendar size={16} />
                {formatDate(idea.created_at)}
              </span>
              {idea.author && (
                <span>
                  <User size={16} />
                  {idea.author.name}
                </span>
              )}
            </div>

            <div className="detail-card__summary">
              <h2>Ringkasan Ide</h2>
              <p>{idea.summary}</p>
            </div>

            <div className="detail-card__pdf-box">
              <div className="detail-card__pdf-info">
                <FileText size={22} />
                <div>
                  <strong>Dokumen Proposal Ide (PDF)</strong>
                  <span>Lihat langsung atau unduh dokumen lengkap</span>
                </div>
              </div>
              <div className="detail-card__pdf-actions">
                <button
                  type="button"
                  className="btn-outline"
                  onClick={() => setShowPdfPreview((prev) => !prev)}
                >
                  {showPdfPreview ? 'Tutup Pratinjau' : 'Lihat PDF'}
                </button>
                <a
                  href={idea.document_url}
                  target="_blank"
                  rel="noreferrer"
                  className="btn-outline"
                >
                  <ExternalLink size={16} />
                  <span>Buka Tab Baru</span>
                </a>
                <a
                  href={`${idea.document_url}?download=1`}
                  className="btn-primary"
                >
                  <Download size={16} />
                  <span>Unduh PDF</span>
                </a>
              </div>
            </div>

            {showPdfPreview && (
              <div className="detail-card__pdf-viewer">
                <iframe
                  src={idea.document_url}
                  title={`Dokumen ${idea.title}`}
                  width="100%"
                  height="480"
                />
              </div>
            )}

            <div className="detail-card__actions">
              <div className="detail-card__actions-left">
                <button
                  type="button"
                  onClick={handleToggleLike}
                  disabled={liking}
                  className={`like-pill ${idea.is_liked ? 'like-pill--active' : ''}`}
                >
                  <ThumbsUp size={18} />
                  <span>{idea.is_liked ? 'Disukai' : 'Suka'}</span>
                  <span className="like-pill__count">{idea.likes_count ?? 0}</span>
                </button>

                <Link to={`/ide/${idea.id}/komentar`} className="btn-outline">
                  <MessageSquare size={17} />
                  <span>Komentar</span>
                </Link>
              </div>

              {(allowEdit || allowDelete) && (
                <div className="detail-card__actions-right">
                  {allowEdit && (
                    <Link to={`/ide/${idea.id}/edit`} className="btn-outline">
                      <Pencil size={16} />
                      <span>Edit</span>
                    </Link>
                  )}
                  {allowDelete && (
                    <button
                      type="button"
                      className="btn-danger"
                      onClick={() => setShowDeleteConfirm(true)}
                    >
                      <Trash2 size={16} />
                      <span>Hapus</span>
                    </button>
                  )}
                </div>
              )}
            </div>
          </div>
        </article>
      </div>

      {showDeleteConfirm && (
        <div className="modal-backdrop" role="dialog" aria-modal="true">
          <div className="modal-box">
            <h3>Hapus Ide?</h3>
            <p>
              Ide <strong>"{idea.title}"</strong> beserta gambar, dokumen PDF, dan
              data like-nya akan dihapus permanen.
            </p>
            <div className="modal-box__actions">
              <button
                type="button"
                className="btn-outline"
                disabled={deleting}
                onClick={() => setShowDeleteConfirm(false)}
              >
                Batal
              </button>
              <button
                type="button"
                className="btn-danger"
                disabled={deleting}
                onClick={handleDelete}
              >
                {deleting ? 'Menghapus...' : 'Ya, Hapus'}
              </button>
            </div>
          </div>
        </div>
      )}
    </section>
  );
}
