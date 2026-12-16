import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Calendar, ChevronRight, ThumbsUp } from 'lucide-react';
import api from '../services/api';
import { useAuth } from '../utils/auth';

function formatDate(dateStr) {
  if (!dateStr) return '-';
  return new Date(dateStr).toLocaleDateString('en-US', {
    month: 'long',
    day: 'numeric',
    year: 'numeric',
  });
}

export default function IdeaCard({ idea, showLike = true, onLikeUpdated }) {
  const { isAuthenticated } = useAuth();
  const navigate = useNavigate();
  const [liking, setLiking] = useState(false);

  const handleToggleLike = async () => {
    if (!isAuthenticated) {
      navigate('/login');
      return;
    }

    if (liking) return;
    setLiking(true);

    try {
      const res = idea.is_liked
        ? await api.delete(`/ideas/${idea.id}/like`)
        : await api.post(`/ideas/${idea.id}/like`);

      const updated = res.data?.data;
      if (onLikeUpdated && updated) {
        onLikeUpdated(idea.id, updated.likes_count, updated.is_liked);
      }
    } catch (err) {
      if (err.response?.status === 401) {
        navigate('/login');
      }
    } finally {
      setLiking(false);
    }
  };

  return (
    <article className="idea-card">
      <Link to={`/ide/${idea.id}`} className="idea-card__image-wrap">
        <img
          src={idea.image_url}
          alt={idea.title}
          className="idea-card__image"
          loading="lazy"
        />
      </Link>

      <div className="idea-card__body">
        <div className="idea-card__date">
          <Calendar size={14} />
          <span>{formatDate(idea.created_at)}</span>
        </div>

        <h3 className="idea-card__title">
          <Link to={`/ide/${idea.id}`}>{idea.title}</Link>
        </h3>

        <p className="idea-card__summary">{idea.summary}</p>

        <div className="idea-card__footer">
          <Link to={`/ide/${idea.id}`} className="idea-card__see-more">
            <span className="idea-card__see-more-icon">
              <ChevronRight size={14} />
            </span>
            <span>See more</span>
          </Link>

          {showLike && (
            <button
              type="button"
              onClick={handleToggleLike}
              disabled={liking}
              className={`like-btn ${idea.is_liked ? 'like-btn--active' : ''}`}
              aria-label={idea.is_liked ? 'Batal suka' : 'Suka ide ini'}
            >
              <ThumbsUp size={18} />
              <span>{idea.likes_count ?? 0}</span>
            </button>
          )}
        </div>
      </div>
    </article>
  );
}
