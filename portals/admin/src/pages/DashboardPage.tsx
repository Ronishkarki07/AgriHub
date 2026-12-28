import { Bell, ShieldCheck } from 'lucide-react';
import { Header, dateLabel } from '../components/Layout';
import type { FarmerRequest } from '../models/FarmerRequest';
import type { AdminUser } from '../models/AdminUser';

interface Props {
  users: AdminUser[];
  requests: FarmerRequest[];
  refresh: () => void;
}

export function DashboardPage({ users, requests, refresh }: Props) {
  const pending = requests.filter((r) => r.status === 'Pending');
  const farmers = users.filter((user) => user.role === 'FARMER').length;
  const cards = [
    { label: 'Total Registered Users', value: users.length, link: '#users' },
    { label: 'Total Farmers', value: farmers, link: '#users/FARMER' },
    { label: 'Total Consumers', value: users.length - farmers, link: '#users/CONSUMER' },
    { label: 'Pending Farmer Verifications', value: pending.length, link: '#verification/Pending' },
    { label: 'Active Product Listings' },
    { label: 'Total Orders' },
    { label: 'Reported Products' },
    { label: 'Pending Complaints' },
  ];
  return (
    <>
      <Header title="Admin Dashboard" pending={pending.length} refresh={refresh} />
      <main className="dashboard">
        <div className="stats">
          {cards.map((card) =>
            card.link ? (
              <a key={card.label} className="card stat" href={card.link}>
                {card.label}
                <strong>{card.value}</strong>
              </a>
            ) : (
              <div key={card.label} className="card stat" title="Not available in this build">
                {card.label}
                <strong>—</strong>
              </div>
            ),
          )}
        </div>
        <div className="card notice split">
          <div className="line">
            <Bell size={20} />
            {pending.length
              ? pending.length +
                (pending.length === 1
                  ? ' farmer is awaiting verification.'
                  : ' farmers are awaiting verification.')
              : 'No pending farmer verification requests.'}
          </div>
          <a href="#notifications">View notifications</a>
        </div>
        <div className="overview">
          <section className="card">
            <div className="split">
              <h2>Recent Farmer Verifications</h2>
              <a href="#verification">View all</a>
            </div>
            {requests.slice(0, 2).map((farmer) => (
              <a key={farmer.code} href={'#verification/' + farmer.code} className="item split">
                <div>
                  {farmer.displayName}
                  <small>{farmer.farm || farmer.email}</small>
                </div>
                <span className={'badge ' + farmer.status}>{farmer.status}</span>
              </a>
            ))}
            {!requests.length && <p className="empty">No requests yet.</p>}
          </section>
          <section className="card">
            <div className="split">
              <h2>Recent Registrations</h2>
              <a href="#users">View all</a>
            </div>
            {users.slice(0, 2).map((user) => (
              <a key={user.code} href={'#user/' + user.code} className="item split">
                <div>
                  {user.displayName || user.code}
                  <small>{user.email}</small>
                </div>
                <span className="badge">{user.role === 'FARMER' ? 'Farmer' : 'Consumer'}</span>
              </a>
            ))}
            {!users.length && <p className="empty">No registrations yet.</p>}
          </section>
          {['Recent Orders', 'Recent Complaints'].map((label) => (
            <section key={label} className="card">
              <h2>{label}</h2>
              <p className="empty">Not available in this build.</p>
            </section>
          ))}
        </div>
      </main>
    </>
  );
}

export function NotificationsPage({ requests, refresh }: Omit<Props, 'users'>) {
  return (
    <>
      <Header title="Admin Notifications">
        <button className="outline" onClick={refresh}>
          Refresh
        </button>
      </Header>
      <main className="notifications">
        {requests.map((request) => (
          <a className="card split" href={'#verification/' + request.code} key={request.code}>
            <div className="line">
              <ShieldCheck size={20} />
              <div>
                <h2>
                  {request.displayName} · Verification {request.status.toLowerCase()}
                </h2>
                <small>Submitted {dateLabel(request.submittedAt)}</small>
              </div>
            </div>
            <span>View</span>
          </a>
        ))}
        {!requests.length && <p className="empty">No verification notifications.</p>}
      </main>
    </>
  );
}
