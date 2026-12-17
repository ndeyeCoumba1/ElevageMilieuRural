import React from 'react';
import { Outlet } from 'react-router-dom';
import Sidebar, { SidebarContent } from './Sidebar';
import Topbar from './Topbar';

export default function MainLayout() {
  return (
    <div>
      <Sidebar />

      <div
        className="offcanvas offcanvas-start text-bg-success d-lg-none"
        tabIndex="-1"
        id="mobileSidebar"
        aria-labelledby="mobileSidebarLabel"
        style={{
          width: 270,
          background: 'linear-gradient(180deg, #125224 0%, #176030 100%)',
        }}
      >
        <div className="offcanvas-header pb-0">
          <h5 className="offcanvas-title visually-hidden" id="mobileSidebarLabel">
            Menu
          </h5>
          <button
            type="button"
            className="btn-close btn-close-white ms-auto"
            data-bs-dismiss="offcanvas"
            aria-label="Fermer"
          ></button>
        </div>
        <div className="offcanvas-body p-0">
          <SidebarContent />
        </div>
      </div>

      <div className="obs-main-wrapper">
        <Topbar />
        <main className="p-3 p-md-4 flex-grow-1">
          <Outlet />
        </main>
        <footer className="text-center text-muted small py-3 border-top bg-white">
          Plateforme de suivi de l’élevage en milieu rural au Sénégal • Portail Web de Supervision
        </footer>
      </div>
    </div>
  );
}
