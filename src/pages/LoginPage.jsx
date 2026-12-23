import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import loginBg from '../assets/login-troupeau.jpg';

export default function LoginPage() {
  const navigate = useNavigate();
  const { login } = useAuth();

  const [telephone, setTelephone] = useState('');
  const [pin, setPin] = useState('');
  const [showPin, setShowPin] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      await login(telephone, pin);
      navigate('/dashboard', { replace: true });
    } catch (err) {
      const apiDetail = err.response?.data?.detail;
      setError(
        apiDetail ||
          (!err.response
            ? 'Serveur Backend inaccessible sur le port 8000. Vérifiez que FastAPI (uvicorn) est démarré.'
            : err.message) ||
          'Connexion impossible. Vérifiez le serveur FastAPI et vos identifiants.'
      );
    } finally {
      setLoading(false);
    }
  };

  return (
    <div
      className="obs-login-bg d-flex align-items-center justify-content-center p-3 p-md-4"
      style={{
        backgroundImage: `linear-gradient(135deg, rgba(14, 61, 30, 0.86), rgba(23, 96, 48, 0.82)), url(${loginBg})`,
        backgroundSize: 'cover',
        backgroundPosition: 'center',
      }}
    >
      <div className="container" style={{ maxWidth: 940 }}>
        <div className="card obs-login-card overflow-hidden bg-white">
          <div className="row g-0">
            {/* Panneau visuel pastoral à gauche */}
            <div
              className="col-12 col-md-6 position-relative d-flex flex-column justify-content-between p-3 p-md-4 obs-login-visual"
              style={{
                backgroundImage: `linear-gradient(180deg, rgba(10, 42, 20, 0.22) 0%, rgba(10, 42, 20, 0.08) 42%, rgba(8, 36, 16, 0.88) 100%), url(${loginBg})`,
                backgroundSize: 'cover',
                backgroundPosition: 'center',
              }}
            >
              <div>
                <span className="badge rounded-pill px-3 py-2 fw-semibold obs-login-pill">
                  <i className="bi bi-geo-alt-fill me-1"></i>
                  Plateforme Nationale • Sénégal
                </span>
              </div>

              <div className="obs-brand-overlay px-2 pt-4 pb-1 text-center mt-5">
                <div className="obs-brand-title">ÉLEVAGE RURAL</div>

                <div className="d-flex align-items-center justify-content-center gap-2 my-1">
                  <span className="obs-brand-line-green"></span>
                  <span className="obs-brand-country">AU SÉNÉGAL</span>
                  <span className="obs-brand-line-red"></span>
                </div>

                <div className="obs-brand-slogan d-flex align-items-center justify-content-center gap-2 mt-2 mb-3">
                  <i className="bi bi-leaf-fill" style={{ color: '#6ee787' }}></i>
                  <span>ÉLEVER AUJOURD&apos;HUI, NOURRIR DEMAIN</span>
                  <i className="bi bi-leaf-fill" style={{ color: '#6ee787' }}></i>
                </div>

                <div className="row g-2 pt-2 text-start obs-brand-divider">
                  <div className="col-4 d-flex align-items-center gap-1">
                    <span className="obs-pillar-icon bg-success text-white flex-shrink-0">
                      <i className="bi bi-tree-fill"></i>
                    </span>
                    <div className="lh-1">
                      <div className="obs-pillar-title">TRADITION</div>
                      <div className="obs-pillar-sub">Nos racines</div>
                    </div>
                  </div>
                  <div className="col-4 d-flex align-items-center gap-1">
                    <span className="obs-pillar-icon bg-warning text-white flex-shrink-0">
                      <i className="bi bi-flower2"></i>
                    </span>
                    <div className="lh-1">
                      <div className="obs-pillar-title">DURABILITÉ</div>
                      <div className="obs-pillar-sub">Nos ressources</div>
                    </div>
                  </div>
                  <div className="col-4 d-flex align-items-center gap-1">
                    <span className="obs-pillar-icon bg-danger text-white flex-shrink-0">
                      <i className="bi bi-people-fill"></i>
                    </span>
                    <div className="lh-1">
                      <div className="obs-pillar-title">PROSPÉRITÉ</div>
                      <div className="obs-pillar-sub">Notre avenir</div>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            {/* Formulaire de connexion à droite */}
            <div className="col-12 col-md-6 p-4 p-md-5 d-flex flex-column justify-content-center">
              <div className="text-center mb-4">
                <div
                  className="mx-auto rounded-4 d-flex align-items-center justify-content-center mb-3 shadow-sm"
                  style={{
                    width: 64,
                    height: 64,
                    background: 'linear-gradient(135deg, #125224, #248a3e)',
                    color: '#fff',
                  }}
                >
                  <i className="bi bi-binoculars-fill fs-2"></i>
                </div>
                <h1 className="h4 fw-bold text-dark mb-1">Portail Web de Supervision</h1>
                <p className="text-muted small mb-0">
                  Connectez-vous pour accéder aux tableaux analytiques
                </p>
              </div>

              {error && (
                <div className="alert alert-danger d-flex align-items-center gap-2 rounded-3 py-2 small">
                  <i className="bi bi-exclamation-triangle-fill fs-5"></i>
                  <div>{error}</div>
                </div>
              )}

              <form onSubmit={handleSubmit}>
                <div className="mb-3">
                  <label className="form-label fw-semibold small text-dark">
                    Numéro de téléphone
                  </label>
                  <div className="input-group">
                    <span className="input-group-text bg-light border-end-0">
                      <i className="bi bi-telephone-fill text-success"></i>
                    </span>
                    <input
                      type="tel"
                      className="form-control border-start-0 ps-0"
                      placeholder="Ex : 770000000"
                      value={telephone}
                      onChange={(e) => setTelephone(e.target.value)}
                      required
                    />
                  </div>
                </div>

                <div className="mb-4">
                  <label className="form-label fw-semibold small text-dark">
                    Code PIN (6 chiffres)
                  </label>
                  <div className="input-group">
                    <span className="input-group-text bg-light border-end-0">
                      <i className="bi bi-shield-lock-fill text-success"></i>
                    </span>
                    <input
                      type={showPin ? 'text' : 'password'}
                      className="form-control border-start-0 border-end-0 ps-0"
                      placeholder="••••••"
                      maxLength={6}
                      value={pin}
                      onChange={(e) => setPin(e.target.value.replace(/\D/g, ''))}
                      required
                    />
                    <button
                      type="button"
                      className="input-group-text bg-light border-start-0"
                      onClick={() => setShowPin((s) => !s)}
                    >
                      <i className={`bi ${showPin ? 'bi-eye-slash' : 'bi-eye'} text-muted`}></i>
                    </button>
                  </div>
                </div>

                <button
                  type="submit"
                  disabled={loading}
                  className="btn btn-pastoral w-100 py-2 fs-6 d-flex align-items-center justify-content-center gap-2"
                >
                  {loading ? (
                    <>
                      <span className="spinner-border spinner-border-sm" role="status"></span>
                      Connexion en cours...
                    </>
                  ) : (
                    <>
                      <span>Se connecter</span>
                      <i className="bi bi-arrow-right fs-5 obs-moving-arrow"></i>
                    </>
                  )}
                </button>
              </form>

              <div className="mt-4 pt-3 border-top text-center">
                <span className="badge badge-readonly rounded-pill px-3 py-2">
                  <i className="bi bi-shield-check me-1"></i>
                  Accès réservé au rôle Superviseur
                </span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
