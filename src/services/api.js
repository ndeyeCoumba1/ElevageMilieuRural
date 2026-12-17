import axios from 'axios';

export const API_BASE_URL =
  import.meta.env.VITE_API_URL || 'http://localhost:8000';

const api = axios.create({
  baseURL: API_BASE_URL,
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Injection automatique du JWT dans chaque requête protégée
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('obs_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Si le token expire (401), nettoie la session
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401 && window.location.pathname !== '/login') {
      localStorage.removeItem('obs_token');
      localStorage.removeItem('obs_user');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

export const authApi = {
  login: async (telephone, pin) => {
    const { data } = await api.post('/auth/login', { telephone, pin });
    return data;
  },
};

export const observatoireApi = {
  getOverview: async () => (await api.get('/supervision/overview')).data,
  getParZone: async () => (await api.get('/supervision/par-zone')).data,
  getMaladies: async () => (await api.get('/supervision/maladies')).data,
  getCarte: async () => (await api.get('/supervision/carte')).data,
  getEleveurs: async () => (await api.get('/supervision/eleveurs')).data,
  getProductionLait: async () => (await api.get('/supervision/production-lait')).data,
  getRepartitionEspeces: async () => (await api.get('/supervision/repartition-especes')).data,
  getCouvertureVaccinale: async () => (await api.get('/supervision/couverture-vaccinale')).data,
};

export default api;
