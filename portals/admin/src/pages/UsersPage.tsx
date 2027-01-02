import { useState } from 'react';
import { Trash2 } from 'lucide-react';
import { DeleteUserDialog } from '../components/DeleteUserDialog';
import { Header, SearchBox, dateLabel } from '../components/Layout';
import { statuses, type FarmerRequest } from '../models/FarmerRequest';
import type { AdminUser } from '../models/AdminUser';

interface Props {
  users: AdminUser[];
  requests: FarmerRequest[];
  refresh: () => void;
  deleteUser: (code: string) => Promise<void>;
  role: string;
}

function roleName(user: AdminUser) {
  return user.role === 'FARMER' ? 'Farmer' : 'Consumer';
}

function statusFor(user: AdminUser, request?: FarmerRequest) {
  if (user.role === 'CONSUMER') return 'Registered';
  return request?.status ?? 'Unsubmitted';
}

export function UsersPage({ users, requests, refresh, role, deleteUser }: Props) {
  const [query, setQuery] = useState('');
  const [status, setStatus] = useState('');
  const [selected, setSelected] = useState<AdminUser | null>(null);
  const [message, setMessage] = useState('');
  const reviews = new Map(requests.map((r) => [r.code, r]));
  const term = query.trim().toLowerCase();
  const filtered = users.filter((user) => {
    const profile = [user.code, user.displayName, user.email, user.farm, user.district].join(' ');
    return (
      (!role || user.role === role) &&
      (!status || statusFor(user, reviews.get(user.code)) === status) &&
      profile.toLowerCase().includes(term)
    );
  });
  return (
    <>
      <Header
        title="User Management"
        refresh={refresh}
        pending={requests.filter((r) => r.status === 'Pending').length}
      />
      <main>
        <div className="card filters">
          <SearchBox value={query} onChange={setQuery} hint="Search users by name, email or code…" />
          <select
            aria-label="Filter by role"
            value={role}
            onChange={(e) => (location.hash = 'users/' + e.target.value)}
          >
            <option value="">All roles</option>
            <option value="FARMER">Farmer</option>
            <option value="CONSUMER">Consumer</option>
          </select>
          <select
            aria-label="Filter by status"
            value={status}
            onChange={(e) => setStatus(e.target.value)}
          >
            <option value="">All statuses</option>
            {[...statuses, 'Unsubmitted', 'Registered'].map((option) => (
              <option key={option}>{option}</option>
            ))}
          </select>
        </div>
        {message && <p role="status">{message}</p>}
        <section className="card table" aria-label="Registered users">
          <table>
            <thead>
              <tr>
                <th>User ID</th>
                <th>Name &amp; Email</th>
                <th>Role</th>
                <th>Status</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {filtered.map((user) => {
                const statusLabel = statusFor(user, reviews.get(user.code));
                return (
                  <tr key={user.code}>
                    <td>
                      <code>{user.code}</code>
                    </td>
                    <td>
                      <b>{user.displayName ?? '—'}</b>
                      <small>{user.email}</small>
                    </td>
                    <td>{roleName(user)}</td>
                    <td>
                      <span className={'badge ' + statusLabel}>{statusLabel}</span>
                    </td>
                    <td className="user-actions">
                      <a href={'#user/' + user.code}>View</a>
                      <button
                        aria-label={'Delete ' + user.email}
                        onClick={() => {
                          setMessage('');
                          setSelected(user);
                        }}
                      >
                        <Trash2 size={14} aria-hidden="true" /> Delete
                      </button>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
          {!filtered.length && <p className="empty">No matching users.</p>}
        </section>
        {selected && (
          <DeleteUserDialog
            user={selected}
            onCancel={() => setSelected(null)}
            onConfirm={async () => {
              await deleteUser(selected.code);
              setMessage('Deleted account for ' + selected.email + '.');
              setSelected(null);
            }}
          />
        )}
      </main>
    </>
  );
}

export function UserDetails({ user, request }: { user: AdminUser; request?: FarmerRequest }) {
  const status = statusFor(user, request);
  return (
    <>
      <Header title="User Details" back="#users">
        {request ? (
          <a className="outline" href={'#verification/' + user.code}>
            View verification
          </a>
        ) : (
          <span className="badge">{status}</span>
        )}
      </Header>
      <main className="details">
        <section className="card account">
          <div className="line">
            <span className="avatar">{(user.displayName || user.email)[0].toUpperCase()}</span>
            <div>
              <h2>{user.displayName || user.code}</h2>
              <p>{user.email}</p>
            </div>
            <span className={'badge ' + status}>{status}</span>
          </div>
          <dl className="facts">
            <div>
              <dt>Registration Date</dt>
              <dd>{dateLabel(user.registeredAt)}</dd>
            </div>
            <div>
              <dt>Account Role</dt>
              <dd>{roleName(user)}</dd>
            </div>
            {user.role === 'FARMER' && (
              <>
                <div>
                  <dt>Farm Name</dt>
                  <dd>{user.farm || '—'}</dd>
                </div>
                <div>
                  <dt>Farm Location</dt>
                  <dd>{user.district || '—'}</dd>
                </div>
                <div>
                  <dt>Kisan Card ID</dt>
                  <dd>
                    <code>{request?.card || '—'}</code>
                  </dd>
                </div>
              </>
            )}
            <div>
              <dt>Age</dt>
              <dd>{user.age || '—'}</dd>
            </div>
          </dl>
        </section>
        <section className="card activity">
          <h2>Account Activity</h2>
          {request && (
            <p>
              Verification {request.status.toLowerCase()}
              <small>Submitted {dateLabel(request.submittedAt)}</small>
            </p>
          )}
          <p>
            Account registered<small>{dateLabel(user.registeredAt)}</small>
          </p>
        </section>
      </main>
    </>
  );
}
