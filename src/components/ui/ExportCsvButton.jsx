import React from 'react';

export default function ExportCsvButton({
  data,
  columns,
  filename = 'export_supervision.csv',
  label = 'Exporter CSV',
}) {
  const handleExport = () => {
    if (!data || data.length === 0) return;

    const header = columns.map((c) => `"${c.label}"`).join(';');
    const rows = data.map((row) =>
      columns
        .map((c) => {
          const val = row[c.key] ?? '';
          return `"${String(val).replace(/"/g, '""')}"`;
        })
        .join(';')
    );

    const csvContent = '\uFEFF' + [header, ...rows].join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = filename;
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    URL.revokeObjectURL(url);
  };

  return (
    <button
      type="button"
      onClick={handleExport}
      disabled={!data || data.length === 0}
      className="btn btn-outline-success btn-sm rounded-3 fw-semibold d-inline-flex align-items-center gap-2"
    >
      <i className="bi bi-download"></i>
      {label}
    </button>
  );
}
