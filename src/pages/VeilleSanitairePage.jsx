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

export default function VeilleSanitairePage() {
  const [maladies, setMaladies] = useState([]);
  const [vaccins, setVaccins] = useState([]);
  const [overview, setOverview] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    (async () => {
      setLoading(true);
      try {
        const [mal, vac, ov] = await Promise.all([
          observatoireApi.getMaladies(),
          observatoireApi.getCouvertureVaccinale().catch(() => []),
          observatoireApi.getOverview(),
        ]);
        setMaladies(mal);
        setVaccins(vac);
        setOverview(ov);
      } catch (err) {
        setError(err.response?.data?.detail || 'Impossible de charger la veille sanitaire.');
      } finally {
        setLoading(false);
      }
    })();
  }, []);

  const totalMalades = maladies.reduce((acc, m) => acc + (m.malades || 0), 0);
  const tauxMorbidite =
    overview?.animaux > 0 ? ((totalMalades / overview.animaux) * 100).toFixed(1) : '0.0';

  return (
    <div>
      {error && <div className="alert alert-danger rounded-3">{error}</div>}

      <div className="row g-3 mb-4">
        <div className="col-12 col-md-4">
          <KpiCard
            title="Cas malades déclarés"
            value={totalMalades}
            subtitle="Sur l'ensemble des zones suivies"
            icon="bi-exclamation-octagon-fill"
            iconBg={totalMalades > 0 ? '#fdecea' : '#e6f4e8'}
            iconColor={totalMalades > 0 ? '#c62828' : '#176030'}
            valueColor={totalMalades > 0 ? '#c62828' : '#14361d'}
          />
        </div>
        <div className="col-12 col-md-4">
          <KpiCard
            title="Taux de morbidité"
            value={`${tauxMorbidite} %`}
            subtitle={`Sur ${overview?.animaux ?? 0} animaux recensés`}
            icon="bi-activity"
            iconBg="#fef3c7"
            iconColor="#d97706"
          />
        </div>
        <div className="col-12 col-md-4">
          <KpiCard
            title="Actes de vaccination"
            value={overview?.vaccinations ?? 0}
            subtitle="Prévention sanitaire enregistrée"
            icon="bi-shield-check"
            iconBg="#e0f2f1"
            iconColor="#00695c"
          />
        </div>
      </div>

      {loading ? (
        <div className="text-center py-5">
          <div className="spinner-border text-success" role="status"></div>
        </div>
      ) : (
        <div className="row g-3">
          {/* Tableau des foyers de maladies */}
          <div className="col-12 col-lg-7">
            <div className="obs-card p-3 p-md-4 h-100">
              <div className="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
                <div>
                  <h2 className="h6 fw-bold mb-0">Foyers de maladies par zone et espèce</h2>
                  <small className="text-muted">Classement décroissant par nombre de cas</small>
                </div>
                <ExportCsvButton
                  data={maladies}
                  filename="veille_sanitaire_maladies.csv"
                  columns={[
                    { key: 'zone', label: 'Zone' },
                    { key: 'type_animal', label: 'Espèce' },
                    { key: 'malades', label: 'Animaux malades' },
                  ]}
                />
              </div>

              {maladies.length === 0 ? (
                <div className="alert alert-success rounded-3 mb-0 d-flex align-items-center gap-2">
                  <i className="bi bi-check-circle-fill fs-5"></i>
                  <div>Aucun animal malade n’est signalé dans la base actuellement.</div>
                </div>
              ) : (
                <div className="table-responsive">
                  <table className="table obs-table align-middle mb-0">
                    <thead>
                      <tr>
                        <th>Zone</th>
                        <th>Espèce animale</th>
                        <th>Niveau</th>
                        <th className="text-end">Cas malades</th>
                      </tr>
                    </thead>
                    <tbody>
                      {maladies.map((row, idx) => {
                        const critique = row.malades >= 5;
                        return (
                          <tr key={`${row.zone}-${row.type_animal}-${idx}`}>
                            <td className="fw-bold">{row.zone}</td>
                            <td>{row.type_animal}</td>
                            <td>
                              <span
                                className={`badge rounded-pill ${
                                  critique
                                    ? 'bg-danger text-white'
                                    : 'bg-warning-subtle text-warning-emphasis'
                                }`}
                              >
                                {critique ? 'Alerte élevée' : 'À surveiller'}
                              </span>
                            </td>
                            <td className="text-end fw-bold text-danger">{row.malades}</td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          </div>

          {/* Graphique couverture vaccinale */}
          <div className="col-12 col-lg-5">
            <div className="obs-card p-3 p-md-4 h-100">
              <h2 className="h6 fw-bold mb-1">Vaccinations par type de vaccin</h2>
              <small className="text-muted d-block mb-3">
                Suivi des campagnes vétérinaires (PPR, PPCB, Fièvre aphteuse...)
              </small>
              {vaccins.length === 0 ? (
                <div className="text-center text-muted py-5 small">
                  Aucune vaccination synchronisée.
                </div>
              ) : (
                <div style={{ width: '100%', height: 290 }}>
                  <ResponsiveContainer>
                    <BarChart data={vaccins} layout="vertical" margin={{ left: 10, right: 20 }}>
                      <CartesianGrid strokeDasharray="3 3" stroke="#e9ecef" />
                      <XAxis type="number" allowDecimals={false} />
                      <YAxis dataKey="vaccin" type="category" width={130} tick={{ fontSize: 11 }} />
                      <Tooltip />
                      <Bar dataKey="doses" name="Doses" fill="#176030" radius={[0, 6, 6, 0]} />
                    </BarChart>
                  </ResponsiveContainer>
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
