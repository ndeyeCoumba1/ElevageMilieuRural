import React, { useEffect, useState } from 'react';
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
} from 'recharts';
import { observatoireApi } from '../services/api';
import KpiCard from '../components/ui/KpiCard';
import ExportCsvButton from '../components/ui/ExportCsvButton';

export default function ProductionLaitPage() {
  const [zonesLait, setZonesLait] = useState([]);
  const [overview, setOverview] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    (async () => {
      setLoading(true);
      try {
        const [lait, ov] = await Promise.all([
          observatoireApi.getProductionLait(),
          observatoireApi.getOverview(),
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
              <h2 className="h6 fw-bold mb-1">Production de lait par zone (Litres)</h2>
              <small className="text-muted d-block mb-3">
                Comparaison des volumes collectés dans les zones agro-pastorales
              </small>
              {zonesLait.length === 0 ? (
                <div className="text-center text-muted py-5 small">
                  Aucune traite de lait synchronisée pour le moment.
                </div>
              ) : (
                <div style={{ width: '100%', height: 300 }}>
                  <ResponsiveContainer>
                    <BarChart data={zonesLait} margin={{ top: 10, right: 16, left: -8, bottom: 5 }}>
                      <CartesianGrid strokeDasharray="3 3" stroke="#e9ecef" />
                      <XAxis dataKey="zone" tick={{ fontSize: 12 }} />
                      <YAxis tick={{ fontSize: 12 }} />
                      <Tooltip formatter={(val) => [`${val} L`, 'Volume']} />
                      <Bar
                        dataKey="total_litres"
                        name="Litres collectés"
                        fill="#0277bd"
                        radius={[8, 8, 0, 0]}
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
                  <h2 className="h6 fw-bold mb-0">Détail par zone</h2>
                  <small className="text-muted">Traites et volumes cumulés</small>
                </div>
                <ExportCsvButton
                  data={zonesLait}
                  filename="production_lait_par_zone.csv"
                  columns={[
                    { key: 'zone', label: 'Zone' },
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
                        <th>Zone</th>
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
