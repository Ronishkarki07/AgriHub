export const statuses = ['Pending', 'Approved', 'Rejected'] as const;
export type Status = (typeof statuses)[number];
export type Decision = 'Approved' | 'Rejected';

export interface FarmerRequest {
  code: string;
  email: string;
  displayName: string;
  age: number | null;
  district: string | null;
  farm: string | null;
  card: string;
  submission: string;
  submittedAt: string;
  status: Status;
  reason: string | null;
}
