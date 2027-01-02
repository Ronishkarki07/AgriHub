import { useEffect, useState } from 'react';
import { Header, Sidebar } from './components/Layout';
import { statuses, type FarmerRequest, type Status } from './models/FarmerRequest';
import type { AdminUser } from './models/AdminUser';
import type { VerificationService } from './services/VerificationService';
import { VerificationPage } from './pages/VerificationPage';
import { ReviewPage } from './pages/ReviewPage';
import { DashboardPage, NotificationsPage } from './pages/DashboardPage';
import { UsersPage, UserDetails } from './pages/UsersPage';

export function AdminApp({ service }: { service: VerificationService }) {
  const [route, setRoute] = useState(location.hash);
  const [section, id = ''] = route.slice(1).split('/');
  const page = section || 'verification';
  const [requests, setRequests] = useState<FarmerRequest[]>([]);
  const [users, setUsers] = useState<AdminUser[]>([]);
  const [query, setQuery] = useState('');
  const [filter, setFilter] = useState<Status>('Pending');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [revision, setRevision] = useState(0);
  const showUsers = ['dashboard', 'user', 'users'].includes(page);
  const refresh = () => setRevision((value) => value + 1);

  useEffect(() => {
    function navigate() {
      setRoute(location.hash);
      window.scrollTo(0, 0);
    }
    window.addEventListener('hashchange', navigate);
    return () => window.removeEventListener('hashchange', navigate);
  }, []);

  useEffect(() => {
    if (page === 'verification' && id === 'Pending') {
      setFilter('Pending');
      setQuery('');
    }
  }, [page, id]);

  useEffect(() => {
    let active = true;
    async function load() {
      setLoading(true);
      setError('');
      try {
        const rows = await service.getRequests();
        const members = showUsers ? await service.getUsers() : [];
        if (!active) return;
        setRequests(rows);
        setUsers(members.sort((a, b) => (b.registeredAt || '').localeCompare(a.registeredAt || '')));
      } catch {
        if (active) setError('Unable to load the admin panel. Retry or sign in again.');
      } finally {
        if (active) setLoading(false);
      }
    }
    void load();
    return () => {
      active = false;
    };
  }, [service, showUsers, revision]);

  async function logout() {
    try {
      await service.logout();
    } catch {
      setError('Logout failed. Check your connection and try again.');
    }
  }

  async function deleteUser(code: string) {
    await service.deleteUser(code);
    setUsers((rows) => rows.filter((user) => user.code !== code));
    setRequests((rows) => rows.filter((request) => request.code !== code));
  }

  function onDecision(result: Status) {
    setQuery('');
    setFilter(result);
    location.hash = 'verification';
    refresh();
  }

  function renderPage() {
    if (loading || error)
      return (
        <>
          <Header title="AgriHub Admin Panel" />
          <main>
            {error ? (
              <div role="alert">
                {error} <button onClick={refresh}>Retry</button> · <a href="/login">Sign in</a>
              </div>
            ) : (
              <p role="status">Loading…</p>
            )}
          </main>
        </>
      );
    const request = requests.find((row) => row.code === id);
    if (page === 'dashboard')
      return <DashboardPage users={users} requests={requests} refresh={refresh} />;
    if (page === 'notifications') return <NotificationsPage requests={requests} refresh={refresh} />;
    if (page === 'users')
      return (
        <UsersPage users={users} requests={requests} refresh={refresh} role={id} deleteUser={deleteUser} />
      );
    if (page === 'user') {
      const user = users.find((row) => row.code === id);
      if (user) return <UserDetails user={user} request={request} />;
    }
    if (page === 'verification' && request) {
      return (
        <ReviewPage
          key={request.submission}
          farmer={request}
          actions={service}
          onDecision={onDecision}
        />
      );
    }
    if (id && !statuses.some((s) => s === id)) {
      return (
        <>
          <Header title="Record unavailable" back="#verification" />
          <main>Return to the list and refresh.</main>
        </>
      );
    }
    return (
      <VerificationPage
        requests={requests}
        query={query}
        setQuery={setQuery}
        filter={filter}
        setFilter={setFilter}
        refresh={refresh}
      />
    );
  }

  return (
    <>
      <Sidebar active={page === 'user' ? 'users' : page} logout={logout} />
      <div className="workspace">{renderPage()}</div>
    </>
  );
}
