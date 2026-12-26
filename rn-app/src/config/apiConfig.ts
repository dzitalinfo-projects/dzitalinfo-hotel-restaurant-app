import axios from 'axios';
import AsyncStorage from '@react-native-async-storage/async-storage';

export const BASE_API_URL =
  'https://dzitalinfo-products.com/dzitalinfo-hotel-restaurant-system-api/api.php';
export const API_KEY = 'dzital_key';
export const API_PSWD = 'Hibujji@123';

export const apiClient = axios.create({
  baseURL: BASE_API_URL,
  timeout: 15000,
  headers: { 'Content-Type': 'application/json' },
});

apiClient.interceptors.request.use(async (config) => {
  const activeModule = (await AsyncStorage.getItem('app_module')) || 'rest';
  let modifiedUrl = config.url || '';

  if (typeof modifiedUrl === 'string' && (modifiedUrl.includes('api.php') || modifiedUrl === '')) {
    const separator = modifiedUrl.includes('?') ? '&' : '?';
    if (!modifiedUrl.includes('module=')) {
      modifiedUrl += `${separator}module=${activeModule}`;
    }
  }

  config.url = modifiedUrl;
  config.params = {
    key: API_KEY,
    pswd: API_PSWD,
    ...(config.params || {}),
  };
  return config;
});

export const ApiService = {
  login: (login_name: string, login_password: string) =>
    apiClient.post('', { login_name, login_password }, { params: { transac: 'check_login' } }),

  sendOtp: (mobile: string, branch: string) =>
    apiClient.post('', { mobile, branch }, { params: { transac: 'send_otp' } }),

  verifyOtp: (mobile: string, otp: string) =>
    apiClient.post('', { mobile, otp }, { params: { transac: 'verify_otp' } }),

  getBranches: () =>
    apiClient.get('', { params: { transac: 'get', table: 'branches', condition: 'status' } }),

  getGroups: (branch: string) =>
    apiClient.get('', { params: { transac: 'get', table: 'groups', condition: 'get_active_groups', branch } }),

  getItems: (branch: string) =>
    apiClient.get('', { params: { transac: 'get', table: 'items', condition: 'get_active_items', branch } }),

  getTables: (branch: string) =>
    apiClient.get('', { params: { transac: 'get', table: 'tables', condition: 'branch', branch } }),

  getOrders: (branch: string) =>
    apiClient.get('', { params: { transac: 'get', table: 'kot_orders', branch } }),

  placeOrder: (params: { order_ref: string; branch: string; username: string; room_no?: string }, items: any[]) =>
    apiClient.post('', items, { params: { transac: 'insert_kot', ...params } }),

  getDashboardTotals: (branch: string, from_date: string, to_date: string) =>
    apiClient.get('', { params: { transac: 'get_totals_to_dashboard', branch, from_date, to_date } }),
};
