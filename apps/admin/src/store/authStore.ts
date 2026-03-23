import { create } from 'zustand';
import { authApi } from '../lib/api';

interface LoginRequest {
  email: string;
  password: string;
}

interface AuthState {
  isAuthenticated: boolean;
  user: null | {
    email: string;
    uuid: string;
    role: string;
  };
  loading: boolean;
  error: string | null;
  login: (credentials: LoginRequest) => Promise<void>;
  logout: () => void;
  checkAuth: () => void;
}

export const useAuthStore = create<AuthState>((set) => ({
  isAuthenticated: false,
  user: null,
  loading: false,
  error: null,

  login: async (credentials) => {
    set({ loading: true, error: null });
    try {
      const response = await authApi.login(credentials);
      const { accessToken, refreshToken } = response.data.data;

      localStorage.setItem('accessToken', accessToken);
      localStorage.setItem('refreshToken', refreshToken);

      // Decode JWT to get user info (simple base64 decode, no validation)
      const payload = JSON.parse(atob(accessToken.split('.')[1]));

      set({
        isAuthenticated: true,
        user: {
          email: payload.email,
          uuid: payload.uuid,
          role: payload.role,
        },
        loading: false,
      });
    } catch (error: any) {
      set({
        error: error.response?.data?.message || 'Login failed',
        loading: false,
      });
      throw error;
    }
  },

  logout: () => {
    localStorage.removeItem('accessToken');
    localStorage.removeItem('refreshToken');
    set({ isAuthenticated: false, user: null });
  },

  checkAuth: () => {
    const token = localStorage.getItem('accessToken');
    if (token) {
      try {
        const payload = JSON.parse(atob(token.split('.')[1]));
        set({
          isAuthenticated: true,
          user: {
            email: payload.email,
            uuid: payload.uuid,
            role: payload.role,
          },
        });
      } catch {
        set({ isAuthenticated: false, user: null });
      }
    }
  },
}));
