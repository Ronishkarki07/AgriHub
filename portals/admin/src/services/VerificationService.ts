import type { AdminUser } from '../models/AdminUser';
import type { Decision, DocumentKind, FarmerRequest } from '../models/FarmerRequest';

export interface ReviewActions {
  documentUrl(submission: string, kind: DocumentKind): string;
  submitDecision(farmer: FarmerRequest, status: Decision, reason: string): Promise<void>;
}

export interface VerificationService extends ReviewActions {
  getUsers(): Promise<AdminUser[]>;
  deleteUser(code: string): Promise<void>;
  logout(): Promise<void>;
  getRequests(): Promise<FarmerRequest[]>;
}
