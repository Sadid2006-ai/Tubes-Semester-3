import React from 'react';
import { Link, useParams } from 'react-router-dom';

export default function PlaceholderPage({ title, description, showIdeaId = false }) {
  const { id } = useParams();

  return (
    <section className="placeholder-page">
      <div className="container">
        <div className="placeholder-card">
          <h1>{title}</h1>
          <p>
            {description}
            {showIdeaId && id ? ` (ID Ide: ${id})` : ''}
          </p>
          <Link to="/ide" className="btn-primary">
            Ke Daftar Ide
          </Link>
        </div>
      </div>
    </section>
  );
}
