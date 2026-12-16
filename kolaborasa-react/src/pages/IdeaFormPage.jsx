import React, { useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import {
  AlertCircle,
  ArrowLeft,
  FileText,
  Image as ImageIcon,
  Save,
  Upload,
} from 'lucide-react';
import api from '../services/api';
import { useAuth } from '../utils/auth';

const MAX_IMAGE_BYTES = 2 * 1024 * 1024;
const MAX_PDF_BYTES = 5 * 1024 * 1024;

export default function IdeaFormPage() {
  const { id } = useParams();
  const isEdit = Boolean(id);
  const navigate = useNavigate();
  const { canEditIdea } = useAuth();

  const [categories, setCategories] = useState([]);
  const [loadingInitial, setLoadingInitial] = useState(isEdit);
  const [loadError, setLoadError] = useState('');

  const [title, setTitle] = useState('');
  const [categoryId, setCategoryId] = useState('');
  const [location, setLocation] = useState('');
  const [summary, setSummary] = useState('');
  const [imageFile, setImageFile] = useState(null);
  const [documentFile, setDocumentFile] = useState(null);

  const [existingImageUrl, setExistingImageUrl] = useState('');
  const [existingDocumentUrl, setExistingDocumentUrl] = useState('');
  const [imagePreview, setImagePreview] = useState('');

  const [errors, setErrors] = useState({});
  const [submitError, setSubmitError] = useState('');
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    api
      .get('/categories')
      .then((res) => setCategories(res.data?.data || []))
      .catch(() => setCategories([]));
  }, []);

  useEffect(() => {
    if (!isEdit) return;

    let cancelled = false;
    api
      .get(`/ideas/${id}`)
      .then((res) => {
        if (cancelled) return;
        const idea = res.data?.data;
        if (!idea) {
          setLoadError('Ide tidak ditemukan.');
          return;
        }
        if (!idea.can_edit && !canEditIdea(idea)) {
          setLoadError('Anda tidak memiliki izin untuk mengedit ide ini.');
          return;
        }

        setTitle(idea.title || '');
        setCategoryId(idea.category_id ? String(idea.category_id) : '');
        setLocation(idea.location || '');
        setSummary(idea.summary || '');
        setExistingImageUrl(idea.image_url || '');
        setExistingDocumentUrl(idea.document_url || '');
      })
      .catch((err) => {
        if (cancelled) return;
        setLoadError(
          err.response?.status === 404
            ? 'Ide tidak ditemukan.'
            : 'Gagal memuat data ide.'
        );
      })
      .finally(() => {
        if (!cancelled) setLoadingInitial(false);
      });

    return () => {
      cancelled = true;
    };
  }, [id, isEdit]);

  useEffect(() => {
    if (!imageFile) {
      setImagePreview('');
      return;
    }
    const url = URL.createObjectURL(imageFile);
    setImagePreview(url);
    return () => URL.revokeObjectURL(url);
  }, [imageFile]);

  const validate = () => {
    const nextErrors = {};

    if (!title.trim()) nextErrors.title = 'Judul ide wajib diisi.';
    if (!categoryId) nextErrors.category_id = 'Kategori wajib dipilih.';
    if (!location.trim()) nextErrors.location = 'Lokasi wajib diisi.';
    if (!summary.trim()) nextErrors.summary = 'Ringkasan ide wajib diisi.';

    if (!isEdit && !imageFile) {
      nextErrors.image = 'Gambar ide wajib diunggah (JPG/PNG, maks 2 MB).';
    } else if (imageFile) {
      if (!['image/jpeg', 'image/png'].includes(imageFile.type)) {
        nextErrors.image = 'Format gambar harus JPG atau PNG.';
      } else if (imageFile.size > MAX_IMAGE_BYTES) {
        nextErrors.image = 'Ukuran gambar maksimal 2 MB.';
      }
    }

    if (!isEdit && !documentFile) {
      nextErrors.document = 'Dokumen PDF wajib diunggah (maks 5 MB).';
    } else if (documentFile) {
      if (documentFile.type !== 'application/pdf') {
        nextErrors.document = 'Dokumen harus berformat PDF.';
      } else if (documentFile.size > MAX_PDF_BYTES) {
        nextErrors.document = 'Ukuran dokumen PDF maksimal 5 MB.';
      }
    }

    setErrors(nextErrors);
    return Object.keys(nextErrors).length === 0;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setSubmitError('');

    if (!validate()) return;

    const formData = new FormData();
    formData.append('title', title.trim());
    formData.append('category_id', categoryId);
    formData.append('location', location.trim());
    formData.append('summary', summary.trim());
    if (imageFile) formData.append('image', imageFile);
    if (documentFile) formData.append('document', documentFile);

    setSubmitting(true);
    try {
      let res;
      if (isEdit) {
        formData.append('_method', 'PUT');
        res = await api.post(`/ideas/${id}`, formData, {
          headers: { 'Content-Type': 'multipart/form-data' },
        });
      } else {
        res = await api.post('/ideas', formData, {
          headers: { 'Content-Type': 'multipart/form-data' },
        });
      }

      const savedId = res.data?.data?.id || id;
      navigate(`/ide/${savedId}`, { replace: true });
    } catch (err) {
      if (err.response?.status === 401) {
        navigate('/login');
        return;
      }

      const apiErrors = err.response?.data?.errors;
      if (apiErrors) {
        const mapped = {};
        Object.keys(apiErrors).forEach((key) => {
          mapped[key] = Array.isArray(apiErrors[key])
            ? apiErrors[key][0]
            : apiErrors[key];
        });
        setErrors(mapped);
      } else {
        setSubmitError(
          err.response?.data?.message || 'Gagal menyimpan ide. Coba lagi.'
        );
      }
    } finally {
      setSubmitting(false);
    }
  };

  if (loadingInitial) {
    return (
      <section className="form-page">
        <div className="container">
          <div className="form-card form-card--loading">Memuat data ide...</div>
        </div>
      </section>
    );
  }

  if (loadError) {
    return (
      <section className="form-page">
        <div className="container">
          <div className="state-box state-box--error">
            <AlertCircle size={36} />
            <h3>{loadError}</h3>
            <Link to="/ide" className="btn-primary">
              Kembali ke List Ide
            </Link>
          </div>
        </div>
      </section>
    );
  }

  return (
    <section className="form-page">
      <div className="container">
        <Link to={isEdit ? `/ide/${id}` : '/ide'} className="back-link">
          <ArrowLeft size={18} />
          <span>{isEdit ? 'Kembali ke Detail Ide' : 'Kembali ke List Ide'}</span>
        </Link>

        <div className="form-card">
          <div className="form-card__header">
            <h1>{isEdit ? 'Edit Ide' : 'Ajukan Ide Baru'}</h1>
            <p>
              {isEdit
                ? 'Perbarui informasi ide Anda. Biarkan file kosong jika tidak ingin mengganti file lama.'
                : 'Bagikan ide inovatif Anda untuk mewujudkan Smart City.'}
            </p>
          </div>

          {submitError && (
            <div className="form-alert" role="alert">
              <AlertCircle size={18} />
              <span>{submitError}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} noValidate className="idea-form">
            <div className="form-group">
              <label htmlFor="idea-title">
                Judul Ide <span className="required">*</span>
              </label>
              <input
                id="idea-title"
                type="text"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="Contoh: Sistem Parkir Pintar Berbasis Sensor"
                className={errors.title ? 'input-error' : ''}
              />
              {errors.title && <span className="field-error">{errors.title}</span>}
            </div>

            <div className="form-row">
              <div className="form-group">
                <label htmlFor="idea-category">
                  Kategori <span className="required">*</span>
                </label>
                <select
                  id="idea-category"
                  value={categoryId}
                  onChange={(e) => setCategoryId(e.target.value)}
                  className={errors.category_id ? 'input-error' : ''}
                >
                  <option value="">-- Pilih Kategori --</option>
                  {categories.map((cat) => (
                    <option key={cat.id} value={cat.id}>
                      {cat.name}
                    </option>
                  ))}
                </select>
                {errors.category_id && (
                  <span className="field-error">{errors.category_id}</span>
                )}
              </div>

              <div className="form-group">
                <label htmlFor="idea-location">
                  Lokasi <span className="required">*</span>
                </label>
                <input
                  id="idea-location"
                  type="text"
                  value={location}
                  onChange={(e) => setLocation(e.target.value)}
                  placeholder="Contoh: Kota Bandung"
                  className={errors.location ? 'input-error' : ''}
                />
                {errors.location && (
                  <span className="field-error">{errors.location}</span>
                )}
              </div>
            </div>

            <div className="form-group">
              <label htmlFor="idea-summary">
                Ringkasan Ide <span className="required">*</span>
              </label>
              <textarea
                id="idea-summary"
                rows={4}
                value={summary}
                onChange={(e) => setSummary(e.target.value)}
                placeholder="Tuliskan ringkasan singkat ide Anda (tampil di kartu ide)..."
                className={errors.summary ? 'input-error' : ''}
              />
              {errors.summary && (
                <span className="field-error">{errors.summary}</span>
              )}
            </div>

            <div className="form-row">
              <div className="form-group">
                <label htmlFor="idea-image">
                  Gambar Ide (JPG/PNG, maks 2 MB){' '}
                  {!isEdit && <span className="required">*</span>}
                </label>
                <label
                  htmlFor="idea-image"
                  className={`file-drop ${errors.image ? 'input-error' : ''}`}
                >
                  <ImageIcon size={20} />
                  <span>
                    {imageFile
                      ? imageFile.name
                      : isEdit
                        ? 'Pilih gambar baru (opsional)'
                        : 'Pilih file JPG/PNG'}
                  </span>
                  <Upload size={16} />
                </label>
                <input
                  id="idea-image"
                  type="file"
                  accept="image/jpeg,image/png"
                  className="sr-only"
                  onChange={(e) => setImageFile(e.target.files?.[0] || null)}
                />
                {(imagePreview || existingImageUrl) && (
                  <img
                    src={imagePreview || existingImageUrl}
                    alt="Pratinjau gambar ide"
                    className="form-image-preview"
                  />
                )}
                {errors.image && <span className="field-error">{errors.image}</span>}
              </div>

              <div className="form-group">
                <label htmlFor="idea-document">
                  Dokumen Proposal PDF (maks 5 MB){' '}
                  {!isEdit && <span className="required">*</span>}
                </label>
                <label
                  htmlFor="idea-document"
                  className={`file-drop ${errors.document ? 'input-error' : ''}`}
                >
                  <FileText size={20} />
                  <span>
                    {documentFile
                      ? documentFile.name
                      : isEdit
                        ? 'Pilih PDF baru (opsional)'
                        : 'Pilih file PDF'}
                  </span>
                  <Upload size={16} />
                </label>
                <input
                  id="idea-document"
                  type="file"
                  accept="application/pdf"
                  className="sr-only"
                  onChange={(e) => setDocumentFile(e.target.files?.[0] || null)}
                />
                {isEdit && existingDocumentUrl && !documentFile && (
                  <a
                    href={existingDocumentUrl}
                    target="_blank"
                    rel="noreferrer"
                    className="existing-doc-link"
                  >
                    Lihat dokumen PDF saat ini
                  </a>
                )}
                {errors.document && (
                  <span className="field-error">{errors.document}</span>
                )}
              </div>
            </div>

            <div className="form-actions">
              <Link to={isEdit ? `/ide/${id}` : '/ide'} className="btn-outline">
                Batal
              </Link>
              <button type="submit" className="btn-primary" disabled={submitting}>
                <Save size={17} />
                <span>
                  {submitting
                    ? 'Menyimpan...'
                    : isEdit
                      ? 'Simpan Perubahan'
                      : 'Ajukan Ide'}
                </span>
              </button>
            </div>
          </form>
        </div>
      </div>
    </section>
  );
}
