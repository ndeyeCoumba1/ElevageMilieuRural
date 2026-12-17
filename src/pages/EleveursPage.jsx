import React, { useEffect, useMemo, useState } from 'react';
import { observatoireApi } from '../services/api';
import ExportCsvButton from '../components/ui/ExportCsvButton';

export default function EleveursPage() {
  const [eleveurs, setEleveurs] = useState([]);
  const [search, setSearch] = useState('');
  const [selectedZone, setSelectedZone] = useState('Toutes');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    (async () => {
      setLoading(true);
      try {
        const data = await observatoireApi.getEleveurs();
        setEleveurs(data);
      } catch (err) {
        setError(err.response?.data?.detail || 'Impossible de charger la liste des éleveurs.');
      } finally {
        setLoading(false);
      }
    })();
  }, []);

  const zones = useMemo(() => {
    const set = new Set(eleveurs.map((e) => e.zone || 'Non précisée'));
    return ['Toutes', ...Array.from(set)];
  }, [eleveurs]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return eleveurs.filter((e) => {
      const z = e.zone || 'Non précisée';
      const matchZone = selectedZone === 'Toutes' || z === selectedZone;
      const matchSearch =
        !q ||
        (e.nom_utilisateur || '').toLowerCase().includes(q) ||
        (e.telephone || '').toLowerCase().includes(q) ||
        z.toLowerCase().includes(q);
      return matchZone && matchSearch;
    });
  }, [eleveurs, search, selectedZone]);

  const formatDate = (iso) => {
    if (!iso) return '—';
    try {
      return new Date(iso).toLocaleDateString('fr-FR', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric',
      });
    } catch {
      return iso;
    }
  };

  return (
    <div>
      {error && <div className="alert alert-danger rounded-3">{error}</div>}

      <div className="obs-card p-3 p-md-4">
        {/* Barre recherche + filtre + export */}
        <div className="row g-3 align-items-center mb-4">
          <div className="col-12 col-md-5">
            <div className="input-group">
              <span className="input-group-text bg-light border-end-0">
                <i className="bi bi-search text-success"></i>
              </span>
              <input
                type="text"
                className="form-control border-start-0"
                placeholder="Rechercher par nom, téléphone ou zone..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
              />
            </div>
          </div>

          <div className="col-12 col-md-4">
            <select
              className="form-select rounded-3"
              value={selectedZone}
              onChange={(e) => setSelectedZone(e.target.value)}
            >
              {zones.map((z) => (
                <option key={z} value={z}>
                  Zone : {z}
                </option>
              ))}
            </select>
          </div>

          <div className="col-12 col-md-3 text-md-end">
            <ExportCsvButton
              data={filtered}
              filename="annuaire_eleveurs.csv"
              columns={[
                { key: 'nom_utilisateur', label: 'Nom complet' },
                { key: 'telephone', label: 'Téléphone' },
                { key: 'zone', label: 'Zone' },
                { key: 'date_creation', label: 'Date inscription' },
              ]}
            />
          </div>
        </div>

        {loading ? (
          <div className="text-center py-5">
            <div className="spinner-border text-success" role="status"></div>
          </div>
        ) : filtered.length === 0 ? (
          <div className="text-center text-muted py-5">
            <i className="bi bi-people fs-1 d-block mb-2"></i>
            Aucun éleveur trouvé pour ces critères.
          </div>
        ) : (
          <div className="table-responsive">
            <table className="table table-hover obs-table align-middle mb-0">
              <thead>
                <tr>
                  <th>Éleveur</th>
                  <th>Téléphone</th>
                  <th>Zone</th>
                  <th className="text-end">Inscrit le</th>
                </tr>
              </thead>
              <tbody>
                {filtered.map((el) => (
                  <tr key={el.id}>
                    <td>
                      <div className="d-flex align-items-center gap-2">
                        <div
                          className="rounded-circle bg-success-subtle text-success fw-bold d-flex align-items-center justify-content-center"
                          style={{ width: 34, height: 34, flexShrink: 0 }}
                        >
                          {(el.nom_utilisateur || 'E').charAt(0).toUpperCase()}
                        </div>
                        <span className="fw-bold">{el.nom_utilisateur}</span>
                      </div>
                    </td>
                    <td>
                      <i className="bi bi-telephone text-success me-1"></i>
                      {el.telephone}
                    </td>
                    <td>
                      <span className="badge bg-light text-dark border rounded-pill px-3">
                        {el.zone || 'Non précisée'}
                      </span>
                    </td>
                    <td className="text-end text-muted small">
                      {formatDate(el.date_creation)}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
