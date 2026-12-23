import React, { useEffect, useMemo, useState } from 'react';
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
} from 'recharts';
import { supervisionApi } from '../services/api';
import KpiCard from '../components/ui/KpiCard';
import ExportCsvButton from '../components/ui/ExportCsvButton';

const REGIONS_SENEGAL = [
  'Dakar',
  'Diourbel',
  'Fatick',
  'Kaffrine',
  'Kaolack',
  'Kédougou',
  'Kolda',
  'Louga',
  'Matam',
  'Saint-Louis',
  'Sédhiou',
  'Tambacounda',
  'Thiès',
  'Ziguinchor',
];

export default function ProductionLaitPage() {
  const [zonesLait, setZonesLait] = useState([]);
  const [overview, setOverview] = useState(null);
  const [toutesRegions, setToutesRegions] = useState(true);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    (async () => {
      setLoading(true);
      try {
        const [lait, ov] = await Promise.all([
          supervisionApi.getProductionLait(),
          supervisionApi.getOverview(),
        ]);
        setZonesLait(lait);
        setOverview(ov);
      } catch (err) {
        setError(err.response?.data?.detail || 'Erreur lors du chargement de la production laitière.');
      } finally {
        setLoading(false);
      }
    })();
  }, []);

  const totalTraites = zonesLait.reduce((sum, z) => sum + (z.nb_traites || 0), 0);
  const totalLitres = overview?.litres_lait_total ?? 0;

  const chartData = useMemo(() => {
    if (!toutesRegions) return zonesLait;
    const map = new Map(zonesLait.map((z) => [z.zone, z]));
    const rows = REGIONS_SENEGAL.map(
      (reg) => map.get(reg) || { zone: reg, nb_traites: 0, total_litres: 0 }
    );
    // Ajoute d'éventuelles zones hors liste officielle
    for (const z of zonesLait) {
      if (!REGIONS_SENEGAL.includes(z.zone)) {
        rows.push(z);
      }
    }
    return rows;
  }, [zonesLait, toutesRegions]);

  return (
    <div>
      {error && <div className="alert alert-danger rounded-3">{error}</div>}

      <div className="row g-3 mb-4">
        <div className="col-12 col-md-4">
          <KpiCard
            title="Volume total collecté"
            value={`${totalLitres} L`}
            subtitle="Production laitière consolidée"
            icon="bi-droplet-fill"
            iconBg="#e1f5fe"
            iconColor="#0277bd"
            valueColor="#01579b"
          />
        </div>
        <div className="col-12 col-md-4">
          <KpiCard
            title="Fermes laitières actives"
            value={overview?.fermes_laitieres ?? 0}
            subtitle={`Sur ${overview?.fermes ?? 0} exploitation(s)`}
            icon="bi-house-check-fill"
            iconBg="#e6f4e8"
            iconColor="#176030"
          />
        </div>
        <div className="col-12 col-md-4">
          <KpiCard
            title="Traites enregistrées"
            value={totalTraites}
            subtitle="Matin, Soir et Journée"
            icon="bi-clipboard2-check-fill"
            iconBg="#fef3c7"
            iconColor="#d97706"
          />
        </div>
      </div>

      {loading ? (
        <div className="text-center py-5">
          <div className="spinner-border text-primary" role="status"></div>
        </div>
      ) : (
        <div className="row g-3">
          <div className="col-12 col-lg-7">
            <div className="obs-card p-3 p-md-4 h-100">
              <div className="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-3">
                <div>
                  <h2 className="h6 fw-bold mb-1">Production de lait par région du Sénégal (Litres)</h2>
                  <small className="text-muted d-block">
                    Volumes collectés selon la localisation des fermes
                  </small>
                </div>
                <div className="btn-group btn-group-sm" role="group">
                  <button
                    type="button"
                    className={`btn ${toutesRegions ? 'btn-primary' : 'btn-outline-primary'}`}
                    onClick={() => setToutesRegions(true)}
                  >
                    14 régions
                  </button>
                  <button
                    type="button"
                    className={`btn ${!toutesRegions ? 'btn-primary' : 'btn-outline-primary'}`}
                    onClick={() => setToutesRegions(false)}
                  >
                    Actives ({zonesLait.length})
                  </button>
                </div>
              </div>
              {chartData.length === 0 ? (
                <div className="text-center text-muted py-5 small">
                  Aucune traite de lait synchronisée pour le moment.
                </div>
              ) : (
                <div style={{ width: '100%', height: 330 }}>
                  <ResponsiveContainer>
                    <BarChart data={chartData} margin={{ top: 10, right: 16, left: -8, bottom: 20 }}>
                      <CartesianGrid strokeDasharray="3 3" stroke="#e9ecef" />
                      <XAxis
                        dataKey="zone"
                        interval={0}
                        angle={-35}
                        textAnchor="end"
                        height={68}
                        tick={{ fontSize: 11 }}
                      />
                      <YAxis tick={{ fontSize: 12 }} />
                      <Tooltip formatter={(val) => [`${val} L`, 'Volume']} />
                      <Bar
                        dataKey="total_litres"
                        name="Litres collectés"
                        fill="#0277bd"
                        radius={[6, 6, 0, 0]}
                      />
                    </BarChart>
                  </ResponsiveContainer>
                </div>
              )}
            </div>
          </div>

          <div className="col-12 col-lg-5">
            <div className="obs-card p-3 p-md-4 h-100">
              <div className="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
                <div>
                  <h2 className="h6 fw-bold mb-0">Détail par région</h2>
                  <small className="text-muted">Traites et volumes cumulés</small>
                </div>
                <ExportCsvButton
                  data={zonesLait}
                  filename="production_lait_par_region.csv"
                  columns={[
                    { key: 'zone', label: 'Région' },
                    { key: 'nb_traites', label: 'Nombre de traites' },
                    { key: 'total_litres', label: 'Total (Litres)' },
                  ]}
                />
              </div>

              {zonesLait.length === 0 ? (
                <div className="alert alert-info rounded-3 mb-0 small">
                  Activez la traite sur une ferme dans l’application mobile puis synchronisez pour voir apparaître les données laitières ici.
                </div>
              ) : (
                <div className="table-responsive">
                  <table className="table obs-table align-middle mb-0">
                    <thead>
                      <tr>
                        <th>Région</th>
                        <th className="text-center">Traites</th>
                        <th className="text-end">Total (L)</th>
                      </tr>
                    </thead>
                    <tbody>
                      {zonesLait.map((row, idx) => (
                        <tr key={`${row.zone}-${idx}`}>
                          <td className="fw-bold">{row.zone}</td>
                          <td className="text-center">{row.nb_traites}</td>
                          <td className="text-end fw-bold text-primary">
                            {Number(row.total_litres).toFixed(1)} L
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
      )}
    </div>
  );
}
