import React from 'react';
import { NavLink } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import logoEmbleme from '../../assets/logo-embleme.png';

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
    <div className="d-flex flex-column h-100 position-relative">
      {/* Partie haute compacte */}
      <div className="px-3 pt-3 pb-2 position-relative" style={{ zIndex: 2 }}>
        {/* Logo & Titre */}
        <div className="d-flex align-items-center gap-3 px-2 pb-3 mb-2 border-bottom border-white border-opacity-25">
          <img
            src={logoEmbleme}
            alt="Élevage Rural Sénégal"
            className="rounded-4 shadow-sm bg-white"
            style={{ width: 46, height: 46, objectFit: 'cover', flexShrink: 0 }}
          />
          <div>
            <div className="fw-bold fs-6 lh-sm text-white">Élevage Rural Sénégal</div>
            <small className="text-white-50">Supervision</small>
          </div>
        </div>

        {/* Navigation */}
        <nav className="d-flex flex-column gap-1">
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
      </div>

      {/* Pied de barre latérale : Arbre + collines + drapeau au-dessus de la carte Superviseur */}
      <div className="mt-auto position-relative" style={{ paddingTop: 74 }}>
        <svg
          viewBox="0 0 265 200"
          preserveAspectRatio="none"
          className="w-100 h-100 d-block position-absolute top-0 start-0"
          style={{ pointerEvents: 'none', zIndex: 1 }}
          aria-hidden="true"
        >
          {/* Colline arrière vert clair */}
          <path
            d="M0,58 C55,44 115,60 175,68 C215,74 245,66 265,60 L265,200 L0,200 Z"
            fill="#689f2c"
            opacity="0.92"
          />

          {/* Drapeau du Sénégal ondulant bien visible au-dessus de la carte */}
          <path
            d="M150,62 C164,65 174,66 186,65 L186,93 C174,94 164,93 150,90 Z"
            fill="#157a2e"
          />
          <path
            d="M186,65 C200,64 212,59 224,57 L224,85 C212,87 200,92 186,93 Z"
            fill="#facc15"
          />
          <path
            d="M224,57 C238,54 252,53 265,56 L265,84 C252,81 238,82 224,85 Z"
            fill="#dc2626"
          />
          {/* Étoile verte du drapeau */}
          <polygon
            points="205,69 207,74.8 213,74.8 208.2,78.4 210,84.2 205,80.6 200,84.2 201.8,78.4 197,74.8 203,74.8"
            fill="#157a2e"
          />

          {/* Petits arbres lointains */}
          <g fill="#2d6a22" opacity="0.85">
            <rect x="48" y="45" width="3" height="9" rx="1" />
            <ellipse cx="49" cy="43" rx="10" ry="5" />
            <rect x="130" y="54" width="3" height="9" rx="1" />
            <ellipse cx="131" cy="52" rx="9" ry="4.5" />
          </g>

          {/* Grand acacia central bien visible */}
          <g>
            <path
              d="M87,82 C87,66 88,54 86,40 L94,40 C92,54 93,66 95,82 Z"
              fill="#3d7c28"
            />
            <path d="M88,48 L72,36 L75,34 L89,44 Z" fill="#3d7c28" />
            <path d="M92,47 L107,36 L104,34 L90,43 Z" fill="#3d7c28" />
            <ellipse cx="90" cy="28" rx="46" ry="13" fill="#5aa02c" />
            <ellipse cx="68" cy="31" rx="25" ry="9" fill="#4c8c24" />
            <ellipse cx="110" cy="30" rx="25" ry="9" fill="#6ab034" />
            <ellipse cx="90" cy="19" rx="30" ry="9.5" fill="#6fb737" />
          </g>

          {/* Colline avant vert foncé */}
          <path
            d="M0,88 C48,68 108,76 164,96 C206,110 238,104 265,90 L265,200 L0,200 Z"
            fill="#125523"
          />
          <path
            d="M0,104 C65,86 128,96 190,114 C220,122 244,120 265,110 L265,200 L0,200 Z"
            fill="#0e451c"
          />
        </svg>

        {/* Carte Profil Superviseur + Déconnexion en dessous de l'illustration */}
        <div className="px-3 pb-3 position-relative" style={{ zIndex: 2 }}>
          <div className="obs-sidebar-profile-card p-2 px-3">
            <div className="d-flex align-items-center gap-2 mb-2">
              <div className="obs-sidebar-avatar flex-shrink-0">
                <i className="bi bi-person-fill"></i>
              </div>
              <div className="overflow-hidden">
                <div className="fw-bold text-white text-truncate small">
                  {user?.nom || 'Superviseur'}
                </div>
                <div className="text-white-50" style={{ fontSize: '0.72rem' }}>
                  Superviseur
                </div>
              </div>
            </div>
            <button
              type="button"
              onClick={logout}
              className="btn obs-sidebar-logout-btn btn-sm w-100 d-flex align-items-center justify-content-center gap-2 fw-semibold"
            >
              <i className="bi bi-box-arrow-right"></i>
              Déconnexion
            </button>
          </div>
        </div>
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
