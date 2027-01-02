import type { AdminUser } from '../models/AdminUser';
import type { Decision, DocumentKind, FarmerRequest } from '../models/FarmerRequest';

const baseUrl = '/api/admin';

async function request(path: string, options?: RequestInit) {
  const response = await fetch(baseUrl + path, {
    ...options,
    headers: { Accept: 'application/json', 'X-Requested-With': 'XMLHttpRequest', ...options?.headers },
  });
  if (response.status === 401 || response.redirected) {
    window.location.assign('/login');
    throw new Error('Please sign in again');
  }
  if (!response.ok) {
    throw new Error('Admin request failed');
  }
  return response;
}

export async function getUsers(): Promise<AdminUser[]> {
  const response = await request('/users');
  return response.json();
}

export async function deleteUser(code: string) {
  const token = await request('/token', { headers: { Accept: 'text/plain' } });
  await request('/users/' + encodeURIComponent(code), {
    method: 'DELETE',
    headers: { 'X-CSRF-TOKEN': await token.text() },
  });
}

export async function logout() {
  const token = await request('/token', { headers: { Accept: 'text/plain' } });
  const response = await fetch('/logout', {
    method: 'POST',
    headers: { 'X-CSRF-TOKEN': await token.text(), Accept: 'application/json' },
  });
  if (!response.ok) throw new Error('Logout failed');
  window.location.replace('/login?logout');
}

export async function getRequests(): Promise<FarmerRequest[]> {
  const response = await request('/requests');
  return response.json();
}

export function documentUrl(submission: string, kind: DocumentKind) {
  return baseUrl + '/documents/' + submission + '/' + kind;
}

export async function submitDecision(farmer: FarmerRequest, status: Decision, reason: string) {
  const tokenResponse = await request('/token', { headers: { Accept: 'text/plain' } });
  const token = await tokenResponse.text();
  await request('/requests/' + farmer.code, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'X-CSRF-TOKEN': token },
    body: JSON.stringify({ submission: farmer.submission, status, reason }),
  });
}
