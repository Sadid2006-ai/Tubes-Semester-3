import React from 'react';
import Navbar from './Navbar';
import Footer from './Footer';
import DevAccountSwitcher from './DevAccountSwitcher';

export default function Layout({ children }) {
  return (
    <div className="app-shell">
      <Navbar />
      <main className="app-main">{children}</main>
      <Footer />
      <DevAccountSwitcher />
    </div>
  );
}
