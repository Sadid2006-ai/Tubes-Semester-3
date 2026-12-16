import React from 'react';
import { FileText, Lightbulb, MapPin, Search } from 'lucide-react';

export default function SearchBar({
  location,
  onLocationChange,
  categoryId,
  onCategoryChange,
  categories = [],
  totalIdeas = 0,
  onSearch,
  title,
  subtitle,
}) {
  const handleSubmit = (e) => {
    e.preventDefault();
    if (onSearch) {
      onSearch();
    }
  };

  return (
    <div className="floating-search">
      {title && (
        <div className="floating-search__header">
          <h1 className="floating-search__title">
            {title.prefix} <span>{title.highlight}</span>
          </h1>
          {subtitle && <p className="floating-search__subtitle">{subtitle}</p>}
        </div>
      )}

      <form className="search-pill" onSubmit={handleSubmit}>
        <div className="search-pill__field">
          <MapPin size={20} className="search-pill__icon" />
          <div className="search-pill__content">
            <label htmlFor="search-location" className="search-pill__label">
              Location
            </label>
            <input
              id="search-location"
              type="text"
              className="search-pill__input"
              placeholder="Cari lokasi..."
              value={location}
              onChange={(e) => onLocationChange(e.target.value)}
            />
          </div>
        </div>

        <div className="search-pill__divider" />

        <div className="search-pill__field">
          <Lightbulb size={20} className="search-pill__icon" />
          <div className="search-pill__content">
            <span className="search-pill__label">Total Ide</span>
            <span className="search-pill__value">{totalIdeas} Ide</span>
          </div>
        </div>

        <div className="search-pill__divider" />

        <div className="search-pill__field">
          <FileText size={20} className="search-pill__icon" />
          <div className="search-pill__content">
            <label htmlFor="search-category" className="search-pill__label">
              Kategori
            </label>
            <select
              id="search-category"
              className="search-pill__select"
              value={categoryId}
              onChange={(e) => onCategoryChange(e.target.value)}
            >
              <option value="">Semua Kategori</option>
              {categories.map((cat) => (
                <option key={cat.id} value={cat.id}>
                  {cat.name}
                </option>
              ))}
            </select>
          </div>
        </div>

        <button type="submit" className="search-pill__submit" aria-label="Cari ide">
          <Search size={20} />
        </button>
      </form>
    </div>
  );
}
