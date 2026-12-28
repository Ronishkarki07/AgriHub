export interface AdminUser {
  code: string;
  displayName: string | null;
  email: string;
  role: 'FARMER' | 'CONSUMER';
  age: number | null;
  farm: string | null;
  district: string | null;
  registeredAt: string | null;
}
