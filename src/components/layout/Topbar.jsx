import React from 'react';
import { useLocation } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';

const pageTitles = {
  '/dashboard': {
    title: 'Tableau de bord national',
    subtitle: 'Vue consolidée des données collectées sur le terrain',
  },
  '/carte': {
    title: 'Cartographie des exploitations',
    subtitle: 'Localisation GPS des fermes synchronisées au Sénégal',
  },
  '/sante': {
    title: 'Veille sanitaire & Épidémiologie',
    subtitle: 'Suivi des foyers de maladies et couverture vaccinale',
  },
  '/lait': {
    title: 'Suivi de la production laitière',
    subtitle: 'Volumes de lait collectés et traites enregistrées par zone',
  },
  '/eleveurs': {
    title: 'Annuaire des éleveurs',
    subtitle: 'Liste des producteurs inscrits et zones d’implantation',
  },
};

export default function Topbar() {
  const { pathname } = useLocation();
  const { user } = useAuth();
  const meta = pageTitles[pathname] || pageTitles['/dashboard'];

  return (
    <header className="obs-topbar d-flex align-items-center justify-content-between gap-3">
      <div className="d-flex align-items-center gap-3">
        <button
          className="btn btn-outline-success d-lg-none rounded-3"
          type="button"
          data-bs-toggle="offcanvas"
          data-bs-target="#mobileSidebar"
          aria-controls="mobileSidebar"
        >
          <i className="bi bi-list fs-5"></i>
        </button>
        <div>
          <h1 className="h5 fw-bold mb-0 text-dark">{meta.title}</h1>
          <small className="text-muted d-none d-sm-block">{meta.subtitle}</small>
        </div>
      </div>

      <div className="d-flex align-items-center gap-2">
        <span className="badge rounded-pill badge-readonly px-3 py-2 d-none d-md-inline-flex align-items-center gap-1">
          <i className="bi bi-shield-check"></i>
          Espace Superviseur
        </span>
        <span className="badge rounded-pill bg-success-subtle text-success border border-success-subtle px-3 py-2 fw-semibold">
          <i className="bi bi-person-badge me-1"></i>
          {user?.nom || 'Superviseur'}
        </span>
      </div>
    </header>
  );
}
