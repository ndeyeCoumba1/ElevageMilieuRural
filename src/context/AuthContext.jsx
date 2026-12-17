import React, { createContext, useContext, useState } from 'react';
import { authApi } from '../services/api';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => {
    try {
      const saved = localStorage.getItem('obs_user');
      return saved ? JSON.parse(saved) : null;
    } catch {
      return null;
    }
  });

  const [token, setToken] = useState(() => localStorage.getItem('obs_token'));

  const login = async (telephone, pin) => {
    const data = await authApi.login(telephone.trim(), pin.trim());

    if (data.role !== 'superviseur') {
      throw new Error(
        "Accès réservé au profil Superviseur. Les éleveurs utilisent l'application mobile."
      );
    }

    const userInfo = {
      id: data.user_id,
      nom: data.nom_utilisateur,
      role: data.role,
      telephone: telephone.trim(),
    };

    localStorage.setItem('obs_token', data.access_token);
    localStorage.setItem('obs_user', JSON.stringify(userInfo));
    setToken(data.access_token);
    setUser(userInfo);
    return userInfo;
  };

  const logout = () => {
    localStorage.removeItem('obs_token');
    localStorage.removeItem('obs_user');
    setToken(null);
    setUser(null);
  };

  return (
    <AuthContext.Provider
      value={{
        user,
        token,
        isAuthenticated: Boolean(token && user && user.role === 'superviseur'),
        login,
        logout,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  return useContext(AuthContext);
}
