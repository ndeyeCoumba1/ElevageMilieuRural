import React from 'react';
import { NavLink } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';

const navItems = [
  { to: '/dashboard', icon: 'bi-speedometer2', label: 'Tableau de bord' },
  { to: '/carte', icon: 'bi-geo-alt-fill', label: 'Carte des fermes' },
  { to: '/sante', icon: 'bi-heart-pulse-fill', label: 'Veille sanitaire' },
  { to: '/lait', icon: 'bi-droplet-fill', label: 'Production de lait' },
  { to: '/eleveurs', icon: 'bi-people-fill', label: 'Annuaire éleveurs' },
];

export function SidebarContent({ onNavigate }) {
  const { user, logout } = useAuth();

  return (
    <div className="d-flex flex-column h-100 p-3">
      {/* Logo & Titre */}
      <div className="d-flex align-items-center gap-3 px-2 py-3 mb-3 border-bottom border-white border-opacity-25">
        <div
          className="rounded-4 d-flex align-items-center justify-content-center bg-white text-success shadow-sm"
          style={{ width: 46, height: 46, flexShrink: 0 }}
        >
          <i className="bi bi-binoculars-fill fs-4"></i>
        </div>
        <div>
          <div className="fw-bold fs-6 lh-sm text-white">Supervision Élevage</div>
          <small className="text-white-50">Milieu Rural • Sénégal</small>
        </div>
      </div>

      {/* Navigation */}
      <nav className="d-flex flex-column gap-2 flex-grow-1">
        {navItems.map((item) => (
          <NavLink
            key={item.to}
            to={item.to}
            onClick={onNavigate}
            className={({ isActive }) => `obs-nav-link ${isActive ? 'active' : ''}`}
          >
            <i className={`bi ${item.icon} fs-5`}></i>
            <span>{item.label}</span>
          </NavLink>
        ))}
      </nav>

      {/* Carte Profil Observateur + Déconnexion */}
      <div className="mt-4 pt-3 border-top border-white border-opacity-25">
        <div className="d-flex align-items-center gap-2 px-2 mb-3">
          <div
            className="rounded-circle bg-white bg-opacity-25 d-flex align-items-center justify-content-center text-white fw-bold"
            style={{ width: 38, height: 38, flexShrink: 0 }}
          >
            {(user?.nom || 'S').charAt(0).toUpperCase()}
          </div>
          <div className="overflow-hidden">
            <div className="fw-semibold text-white text-truncate small">
              {user?.nom || 'Superviseur'}
            </div>
            <span className="badge bg-light text-success" style={{ fontSize: '0.7rem' }}>
              SUPERVISEUR
            </span>
          </div>
        </div>
        <button
          type="button"
          onClick={logout}
          className="btn btn-outline-light btn-sm w-100 rounded-3 d-flex align-items-center justify-content-center gap-2 fw-semibold"
        >
          <i className="bi bi-box-arrow-right"></i>
          Se déconnecter
        </button>
      </div>
    </div>
  );
}

export default function Sidebar() {
  return (
    <aside className="obs-sidebar">
      <SidebarContent />
    </aside>
  );
}
