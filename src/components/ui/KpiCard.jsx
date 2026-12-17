import React from 'react';

export default function KpiCard({
  title,
  value,
  subtitle,
  icon,
  iconBg = '#e6f4e8',
  iconColor = '#176030',
  valueColor = '#14361d',
}) {
  return (
    <div className="obs-card obs-card-hover p-3 h-100">
      <div className="d-flex align-items-start justify-content-between gap-2">
        <div>
          <div className="text-muted small fw-semibold mb-1">{title}</div>
          <div className="fs-3 fw-bold lh-1 mb-1" style={{ color: valueColor }}>
            {value}
          </div>
          {subtitle && (
            <div className="small text-muted" style={{ fontSize: '0.78rem' }}>
              {subtitle}
            </div>
          )}
        </div>
        <div
          className="obs-kpi-icon flex-shrink-0"
          style={{ backgroundColor: iconBg, color: iconColor }}
        >
          <i className={`bi ${icon}`}></i>
        </div>
      </div>
    </div>
  );
}
