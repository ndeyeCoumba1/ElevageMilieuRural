import React from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import ProtectedRoute from './components/layout/ProtectedRoute';
import MainLayout from './components/layout/MainLayout';
import LoginPage from './pages/LoginPage';
import DashboardPage from './pages/DashboardPage';
import CarteFermesPage from './pages/CarteFermesPage';
import VeilleSanitairePage from './pages/VeilleSanitairePage';
import ProductionLaitPage from './pages/ProductionLaitPage';
import EleveursPage from './pages/EleveursPage';

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />

      <Route
        path="/"
        element={
          <ProtectedRoute>
            <MainLayout />
          </ProtectedRoute>
        }
      >
        <Route index element={<Navigate to="/dashboard" replace />} />
        <Route path="dashboard" element={<DashboardPage />} />
        <Route path="carte" element={<CarteFermesPage />} />
        <Route path="sante" element={<VeilleSanitairePage />} />
        <Route path="lait" element={<ProductionLaitPage />} />
        <Route path="eleveurs" element={<EleveursPage />} />
      </Route>

      <Route path="*" element={<Navigate to="/dashboard" replace />} />
    </Routes>
  );
}
