import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell,
} from 'recharts';
import { observatoireApi } from '../services/api';
import KpiCard from '../components/ui/KpiCard';

const PIE_COLORS = ['#176030', '#2e9e4f', '#0277bd', '#f39c12', '#7e57c2', '#607d8b'];

export default function DashboardPage() {
  const [overview, setOverview] = useState(null);
  const [parZone, setParZone] = useState([]);
  const [especes, setEspeces] = useState([]);
  const [vaccins, setVaccins] = useState([]);
  const [maladies, setMaladies] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const loadData = async () => {
    setLoading(true);
    setError('');
    try {
      const [ov, zones, esp, vac, mal] = await Promise.all([
        observatoireApi.getOverview(),
        observatoireApi.getParZone(),
        observatoireApi.getRepartitionEspeces().catch(() => []),
        observatoireApi.getCouvertureVaccinale().catch(() => []),
        observatoireApi.getMaladies(),
      ]);
      setOverview(ov);
      setParZone(zones);
      setEspeces(esp);
      setVaccins(vac);
      setMaladies(mal);
    } catch (err) {
      setError(
        err.response?.data?.detail ||
          "Impossible de charger les indicateurs. Vérifiez que le Backend FastAPI tourne sur le port 8000."
      );
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadData();
  }, []);

  if (loading) {
    return (
      <div className="d-flex justify-content-center align-items-center py-5">
        <div className="text-center">
          <div className="spinner-border text-success mb-2" role="status"></div>
          <div className="text-muted small fw-semibold">
            Chargement des statistiques nationales...
          </div>
        </div>
      </div>
    );
  }

  return (
    <div>
      {/* En-tête d'actions */}
      <div className="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
          <h2 className="h5 fw-bold mb-1">Synthèse nationale du cheptel</h2>
          <p className="text-muted small mb-0">
            Données agrégées automatiquement après synchronisation mobile
          </p>
        </div>
        <button
          type="button"
          onClick={loadData}
          className="btn btn-outline-success btn-sm rounded-3 fw-semibold d-inline-flex align-items-center gap-2"
        >
          <i className="bi bi-arrow-clockwise"></i>
          Actualiser
        </button>
      </div>

      {error && (
        <div className="alert alert-warning d-flex align-items-center gap-2 rounded-3 mb-4">
          <i className="bi bi-wifi-off fs-5"></i>
          <div>{error}</div>
        </div>
      )}

      {/* 8 Cartes KPI */}
      <div className="row g-3 mb-4">
        <div className="col-12 col-sm-6 col-xl-3">
          <KpiCard
            title="Éleveurs inscrits"
            value={overview?.eleveurs ?? 0}
            subtitle="Comptes actifs sur mobile"
            icon="bi-people-fill"
            iconBg="#e6f4e8"
            iconColor="#176030"
          />
        </div>
        <div className="col-12 col-sm-6 col-xl-3">
          <KpiCard
            title="Exploitations (Fermes)"
            value={overview?.fermes ?? 0}
            subtitle={`Dont ${overview?.fermes_laitieres ?? 0} ferme(s) laitière(s)`}
            icon="bi-house-heart-fill"
            iconBg="#e8f5e9"
            iconColor="#2e7d32"
          />
        </div>
        <div className="col-12 col-sm-6 col-xl-3">
          <KpiCard
            title="Cheptel recensé"
            value={overview?.animaux ?? 0}
            subtitle="Animaux identifiés par boucle"
            icon="bi-tags-fill"
            iconBg="#eef7e6"
            iconColor="#388e3c"
          />
        </div>
        <div className="col-12 col-sm-6 col-xl-3">
          <KpiCard
            title="Animaux malades"
            value={overview?.animaux_malades ?? 0}
            subtitle={
              (overview?.animaux_malades ?? 0) > 0
                ? 'Vigilance sanitaire requise'
                : 'Aucune alerte active'
            }
            icon="bi-heart-pulse-fill"
            iconBg={(overview?.animaux_malades ?? 0) > 0 ? '#fdecea' : '#e6f4e8'}
            iconColor={(overview?.animaux_malades ?? 0) > 0 ? '#c62828' : '#176030'}
            valueColor={(overview?.animaux_malades ?? 0) > 0 ? '#c62828' : '#14361d'}
          />
        </div>

        <div className="col-12 col-sm-6 col-xl-3">
          <KpiCard
            title="Naissances déclarées"
            value={overview?.naissances ?? 0}
            subtitle="Mises bas enregistrées"
            icon="bi-stars"
            iconBg="#fef3c7"
            iconColor="#d97706"
          />
        </div>
        <div className="col-12 col-sm-6 col-xl-3">
          <KpiCard
            title="Actes de vaccination"
            value={overview?.vaccinations ?? 0}
            subtitle="PPR, PPCB, Pasteurellose..."
            icon="bi-shield-plus"
            iconBg="#e0f2f1"
            iconColor="#00695c"
          />
        </div>
        <div className="col-12 col-sm-6 col-xl-3">
          <KpiCard
            title="Production de lait"
            value={`${overview?.litres_lait_total ?? 0} L`}
            subtitle="Volume cumulé synchronisé"
            icon="bi-droplet-fill"
            iconBg="#e1f5fe"
            iconColor="#0277bd"
            valueColor="#01579b"
          />
        </div>
        <div className="col-12 col-sm-6 col-xl-3">
          <KpiCard
            title="Zones couvertes"
            value={parZone.length}
            subtitle="Zones agro-pastorales actives"
            icon="bi-geo-alt-fill"
            iconBg="#ede7f6"
            iconColor="#5e35b1"
          />
        </div>
      </div>

      {/* Graphiques Ligne 1 : Activité par zone & Répartition par espèce */}
      <div className="row g-3 mb-4">
        <div className="col-12 col-lg-8">
          <div className="obs-card p-3 p-md-4 h-100">
            <div className="d-flex justify-content-between align-items-center mb-3">
              <div>
                <h3 className="h6 fw-bold mb-0">Répartition du cheptel par zone</h3>
                <small className="text-muted">Éleveurs, fermes et animaux recensés</small>
              </div>
              <Link to="/carte" className="btn btn-sm btn-light border rounded-3">
                Voir la carte <i className="bi bi-arrow-right ms-1"></i>
              </Link>
            </div>
            {parZone.length === 0 ? (
              <div className="text-center text-muted py-5 small">
                Aucune donnée territoriale synchronisée pour le moment.
              </div>
            ) : (
              <div style={{ width: '100%', height: 300 }}>
                <ResponsiveContainer>
                  <BarChart data={parZone} margin={{ top: 10, right: 16, left: -12, bottom: 5 }}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#e9ecef" />
                    <XAxis dataKey="zone" tick={{ fontSize: 12 }} />
                    <YAxis allowDecimals={false} tick={{ fontSize: 12 }} />
                    <Tooltip />
                    <Legend />
                    <Bar dataKey="eleveurs" name="Éleveurs" fill="#176030" radius={[6, 6, 0, 0]} />
                    <Bar dataKey="fermes" name="Fermes" fill="#4caf50" radius={[6, 6, 0, 0]} />
                    <Bar dataKey="animaux" name="Animaux" fill="#0277bd" radius={[6, 6, 0, 0]} />
                  </BarChart>
                </ResponsiveContainer>
              </div>
            )}
          </div>
        </div>

        <div className="col-12 col-lg-4">
          <div className="obs-card p-3 p-md-4 h-100">
            <h3 className="h6 fw-bold mb-0">Cheptel par espèce</h3>
            <small className="text-muted d-block mb-3">
              Bovins, Ovins, Caprins, Volailles
            </small>
            {especes.length === 0 ? (
              <div className="text-center text-muted py-5 small">
                Aucun animal recensé.
              </div>
            ) : (
              <div style={{ width: '100%', height: 280 }}>
                <ResponsiveContainer>
                  <PieChart>
                    <Pie
                      data={especes}
                      dataKey="effectif"
                      nameKey="espece"
                      cx="50%"
                      cy="50%"
                      innerRadius={52}
                      outerRadius={88}
                      paddingAngle={3}
                      label
                    >
                      {especes.map((entry, idx) => (
                        <Cell key={entry.espece} fill={PIE_COLORS[idx % PIE_COLORS.length]} />
                      ))}
                    </Pie>
                    <Tooltip />
                    <Legend />
                  </PieChart>
                </ResponsiveContainer>
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Graphiques Ligne 2 : Vaccinations & Alertes sanitaires */}
      <div className="row g-3">
        <div className="col-12 col-lg-6">
          <div className="obs-card p-3 p-md-4 h-100">
            <div className="d-flex justify-content-between align-items-center mb-3">
              <div>
                <h3 className="h6 fw-bold mb-0">Couverture vaccinale</h3>
                <small className="text-muted">Nombre d’injections par type de vaccin</small>
              </div>
              <span className="badge bg-success-subtle text-success rounded-pill px-3">
                {vaccins.length} vaccin(s)
              </span>
            </div>
            {vaccins.length === 0 ? (
              <div className="text-center text-muted py-5 small">
                Aucune vaccination enregistrée.
              </div>
            ) : (
              <div style={{ width: '100%', height: 250 }}>
                <ResponsiveContainer>
                  <BarChart data={vaccins} layout="vertical" margin={{ left: 10, right: 20 }}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#e9ecef" />
                    <XAxis type="number" allowDecimals={false} />
                    <YAxis dataKey="vaccin" type="category" width={130} tick={{ fontSize: 11 }} />
                    <Tooltip />
                    <Bar dataKey="doses" name="Doses administrées" fill="#00838f" radius={[0, 6, 6, 0]} />
                  </BarChart>
                </ResponsiveContainer>
              </div>
            )}
          </div>
        </div>

        <div className="col-12 col-lg-6">
          <div className="obs-card p-3 p-md-4 h-100">
            <div className="d-flex justify-content-between align-items-center mb-3">
              <div>
                <h3 className="h6 fw-bold mb-0">Alertes sanitaires par zone</h3>
                <small className="text-muted">Animaux déclarés malades sur le terrain</small>
              </div>
              <Link to="/sante" className="btn btn-sm btn-outline-danger rounded-3">
                Détails santé
              </Link>
            </div>
            {maladies.length === 0 ? (
              <div className="alert alert-success rounded-3 mb-0 d-flex align-items-center gap-2">
                <i className="bi bi-check-circle-fill fs-5"></i>
                <div>Situation sanitaire stable : aucun animal malade signalé.</div>
              </div>
            ) : (
              <div className="table-responsive">
                <table className="table table-sm obs-table align-middle mb-0">
                  <thead>
                    <tr>
                      <th>Zone</th>
                      <th>Espèce</th>
                      <th className="text-end">Cas malades</th>
                    </tr>
                  </thead>
                  <tbody>
                    {maladies.slice(0, 6).map((m, idx) => (
                      <tr key={`${m.zone}-${m.type_animal}-${idx}`}>
                        <td className="fw-semibold">{m.zone}</td>
                        <td>{m.type_animal}</td>
                        <td className="text-end">
                          <span className="badge bg-danger-subtle text-danger rounded-pill px-3">
                            {m.malades} cas
                          </span>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
