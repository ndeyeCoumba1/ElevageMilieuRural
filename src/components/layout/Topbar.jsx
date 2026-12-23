import React from 'react';
import { useLocation } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import topbarFerme from '../../assets/topbar-ferme.jpg';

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
    <header className="obs-topbar">
      {/* Image panoramique sur toute la largeur du bandeau */}
      <img
        src={topbarFerme}
        alt="Ferme et animaux d'élevage"
        className="obs-topbar-img"
      />
      <div className="obs-topbar-fade" />

      <div className="position-relative d-flex align-items-center justify-content-between gap-3 w-100" style={{ zIndex: 2 }}>
        <div className="d-flex align-items-center gap-3 obs-topbar-text">
          <button
            className="btn btn-outline-success d-lg-none rounded-3 bg-white"
            type="button"
            data-bs-toggle="offcanvas"
            data-bs-target="#mobileSidebar"
            aria-controls="mobileSidebar"
          >
            <i className="bi bi-list fs-5"></i>
          </button>
          <div>
            <div className="d-flex flex-wrap align-items-center gap-2">
              <h1 className="h5 fw-bold mb-0" style={{ color: '#114b1e', textShadow: '0 1px 2px rgba(255,255,255,0.8)' }}>
                <span className="me-1" aria-hidden="true">👋</span>
                Bonjour, {user?.nom || 'Superviseur'} !
              </h1>
              <span className="badge rounded-pill badge-readonly px-2 py-1 d-none d-sm-inline-flex align-items-center gap-1 shadow-sm">
                <i className="bi bi-shield-check"></i>
                Espace Superviseur
              </span>
            </div>
            <small className="fw-semibold d-block mt-1" style={{ color: '#175428', textShadow: '0 1px 2px rgba(255,255,255,0.8)' }}>
              {meta.title} — <span className="fw-medium" style={{ color: '#24482d' }}>{meta.subtitle}</span>
            </small>
          </div>
        </div>
      </div>
    </header>
  );
}
