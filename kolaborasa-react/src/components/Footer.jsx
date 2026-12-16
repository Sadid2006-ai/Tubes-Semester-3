import React from 'react';
import { Link } from 'react-router-dom';

export default function Footer() {
  return (
    <footer className="footer">
      <div className="container">
        <div className="footer__grid">
          <div>
            <h3 className="footer__title">Support</h3>
            <ul className="footer__list">
              <li><Link to="/ide" className="footer__item">Help Center</Link></li>
              <li><Link to="/ide" className="footer__item">Safety information</Link></li>
              <li><Link to="/ide" className="footer__item">Panduan Pengajuan</Link></li>
            </ul>
          </div>

          <div>
            <h3 className="footer__title">Company</h3>
            <ul className="footer__list">
              <li><Link to="/" className="footer__item">About us</Link></li>
              <li><Link to="/" className="footer__item">Privacy policy</Link></li>
              <li><Link to="/ide" className="footer__item">Community blog</Link></li>
              <li><Link to="/" className="footer__item">Terms of service</Link></li>
            </ul>
          </div>

          <div>
            <h3 className="footer__title">Contact</h3>
            <ul className="footer__list">
              <li><Link to="/" className="footer__item">FAQ</Link></li>
              <li><Link to="/" className="footer__item">Get in touch</Link></li>
              <li><Link to="/" className="footer__item">Partnerships</Link></li>
            </ul>
          </div>

          <div>
            <h3 className="footer__title">Social</h3>
            <div className="footer__socials">
              <a href="#facebook" className="footer__social-btn" aria-label="Facebook">f</a>
              <a href="#twitter" className="footer__social-btn" aria-label="Twitter">X</a>
              <a href="#tiktok" className="footer__social-btn" aria-label="TikTok">♪</a>
              <a href="#youtube" className="footer__social-btn" aria-label="YouTube">▶</a>
            </div>
          </div>
        </div>

        <div className="footer__bottom">
          <span>© Copyright Kolaborasa 2026</span>
          <div className="footer__badges" aria-label="Mitra Smart City">
            <span className="footer__badge">SMART CITY</span>
            <span className="footer__badge">KOLABORASA</span>
            <span className="footer__badge">OPEN IDEA</span>
          </div>
        </div>
      </div>
    </footer>
  );
}
