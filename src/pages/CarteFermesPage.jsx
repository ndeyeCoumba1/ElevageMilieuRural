import React, { useEffect, useMemo, useState } from 'react';
import { MapContainer, TileLayer, Marker, Popup } from 'react-leaflet';
import L from 'leaflet';
import { observatoireApi } from '../services/api';

const SENEGAL_CENTER = [14.4974, -14.4524];

const farmPinIcon = L.divIcon({
  className: 'custom-farm-pin',
  html: `<div style="
    width: 34px; height: 34px; border-radius: 50%;
    background: #176030; color: #fff; border: 3px solid #fff;
    display: flex; align-items: center; justify-content: center;
    box-shadow: 0 4px 10px rgba(0,0,0,0.3); font-size: 16px;">
    <i class="bi bi-house-heart-fill"></i>
  </div>`,
  iconSize: [34, 34],
  iconAnchor: [17, 17],
  popupAnchor: [0, -18],
});

export default function CarteFermesPage() {
  const [fermes, setFermes] = useState([]);
  const [selectedType, setSelectedType] = useState('Tous');
  const [selectedZone, setSelectedZone] = useState('Toutes');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    (async () => {
      setLoading(true);
      try {
        const data = await observatoireApi.getCarte();
        setFermes(data);
      } catch (err) {
        setError(err.response?.data?.detail || 'Erreur lors du chargement de la carte.');
      } finally {
        setLoading(false);
      }
    })();
  }, []);

  const types = useMemo(() => {
    const set = new Set(fermes.map((f) => f.type_ferme).filter(Boolean));
    return ['Tous', ...Array.from(set)];
  }, [fermes]);

  const zones = useMemo(() => {
    const set = new Set(fermes.map((f) => f.zone || 'Non précisée'));
    return ['Toutes', ...Array.from(set)];
  }, [fermes]);

  const filtered = useMemo(() => {
    return fermes.filter((f) => {
      const okType = selectedType === 'Tous' || f.type_ferme === selectedType;
      const z = f.zone || 'Non précisée';
      const okZone = selectedZone === 'Toutes' || z === selectedZone;
      return okType && okZone && f.latitude != null && f.longitude != null;
    });
  }, [fermes, selectedType, selectedZone]);

  return (
    <div>
      {/* Filtres */}
      <div className="obs-card p-3 mb-3">
        <div className="row g-3 align-items-end">
          <div className="col-12 col-md-4">
            <label className="form-label small fw-bold text-muted mb-1">Type d’élevage</label>
            <select
              className="form-select rounded-3"
              value={selectedType}
              onChange={(e) => setSelectedType(e.target.value)}
            >
              {types.map((t) => (
                <option key={t} value={t}>
                  {t}
                </option>
              ))}
            </select>
          </div>

          <div className="col-12 col-md-4">
            <label className="form-label small fw-bold text-muted mb-1">Zone / Région</label>
            <select
              className="form-select rounded-3"
              value={selectedZone}
              onChange={(e) => setSelectedZone(e.target.value)}
            >
              {zones.map((z) => (
                <option key={z} value={z}>
                  {z}
                </option>
              ))}
            </select>
          </div>

          <div className="col-12 col-md-4 text-md-end">
            <span className="badge bg-success-subtle text-success border border-success-subtle px-3 py-2 fs-6 rounded-pill">
              <i className="bi bi-geo-alt-fill me-1"></i>
              {filtered.length} ferme(s) géolocalisée(s)
            </span>
          </div>
        </div>
      </div>

      {error && <div className="alert alert-danger rounded-3">{error}</div>}

      {/* Carte Leaflet */}
      <div className="obs-card p-3">
        {loading ? (
          <div className="text-center py-5">
            <div className="spinner-border text-success" role="status"></div>
          </div>
        ) : (
          <MapContainer center={SENEGAL_CENTER} zoom={7} scrollWheelZoom>
            <TileLayer
              attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
              url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
            />
            {filtered.map((ferme) => (
              <Marker
                key={ferme.id}
                position={[ferme.latitude, ferme.longitude]}
                icon={farmPinIcon}
              >
                <Popup>
                  <div className="fw-bold text-success mb-1">{ferme.nom_ferme}</div>
                  <div className="small">
                    <strong>Éleveur :</strong> {ferme.eleveur}
                  </div>
                  <div className="small">
                    <strong>Type :</strong> {ferme.type_ferme || 'Non précisé'}
                  </div>
                  <div className="small">
                    <strong>Zone :</strong> {ferme.zone || 'Non précisée'}
                  </div>
                  <div className="small text-muted mt-1">
                    GPS : {ferme.latitude.toFixed(4)}, {ferme.longitude.toFixed(4)}
                  </div>
                </Popup>
              </Marker>
            ))}
          </MapContainer>
        )}
      </div>
    </div>
  );
}
