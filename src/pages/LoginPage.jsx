import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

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
          err.message ||
          'Connexion impossible. Vérifiez le serveur FastAPI et vos identifiants.'
      );
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="obs-login-bg d-flex align-items-center justify-content-center p-3">
      <div className="container" style={{ maxWidth: 460 }}>
        <div className="card obs-login-card p-4 p-md-5 bg-white">
          <div className="text-center mb-4">
            <div
              className="mx-auto rounded-4 d-flex align-items-center justify-content-center mb-3 shadow-sm"
              style={{
                width: 68,
                height: 68,
                background: 'linear-gradient(135deg, #125224, #248a3e)',
                color: '#fff',
              }}
            >
              <i className="bi bi-binoculars-fill fs-2"></i>
            </div>
            <h1 className="h4 fw-bold text-dark mb-1">Portail Web de Supervision</h1>
            <p className="text-muted small mb-0">
              Suivi des données d’élevage en milieu rural — Sénégal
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
                  <i className="bi bi-box-arrow-in-right"></i>
                  Accéder à l’espace Superviseur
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
  );
}
