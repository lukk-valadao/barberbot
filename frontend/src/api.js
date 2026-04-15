// Configurações Globais do Frontend
export const API_URL = window.location.origin;

// A chave é injetada no build via variável de ambiente do Vite (VITE_API_KEY)
// Nunca hardcode secrets no código-fonte.
// Em produção, implemente um sistema de login com JWT.
export const ADMIN_API_KEY = import.meta.env.VITE_API_KEY || '';

export const fetchWithAuth = async (url, options = {}) => {
  if (!ADMIN_API_KEY) {
    console.error('VITE_API_KEY não configurada. Verifique o .env ou variáveis de build.');
  }

  const headers = {
    ...options.headers,
    'x-api-key': ADMIN_API_KEY,
  };

  const response = await fetch(url, { ...options, headers });
  
  if (response.status === 401) {
    console.error('Falha na autenticação: API Key inválida ou ausente.');
  }

  return response;
};
