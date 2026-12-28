import { useState, type ReactNode } from 'react';
import {
  ArrowLeft,
  Bell,
  Boxes,
  ChartNoAxesCombined,
  CircleDollarSign,
  Flag,
  LayoutDashboard,
  LogOut,
  Menu,
  MessageSquareWarning,
  RefreshCw,
  Search,
  ShieldCheck,
  ShoppingBag,
  Users,
  X,
} from 'lucide-react';

const sections = [
  { id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard },
  { id: 'users', label: 'Users', icon: Users },
  { id: 'verification', label: 'Farmer Verification', icon: ShieldCheck },
  { id: '', label: 'Products', icon: Boxes },
  { id: '', label: 'Orders', icon: ShoppingBag },
  { id: '', label: 'Payments', icon: CircleDollarSign },
  { id: '', label: 'Commission', icon: ChartNoAxesCombined },
  { id: '', label: 'Reported Products', icon: Flag },
  { id: '', label: 'Complaints', icon: MessageSquareWarning },
  { id: 'notifications', label: 'Notifications', icon: Bell },
];

export function Sidebar({ active, logout }: { active: string; logout: () => void }) {
  const [open, setOpen] = useState(false);
  return (
    <aside className={open ? 'open' : ''}>
      <a className="brand" href="#dashboard" onClick={() => setOpen(false)}>
        <span className="mark">
          <img src="/admin-assets/icons/logo16.svg" alt="" />
        </span>
        <span>
          AgriHub<small>Admin Panel</small>
        </span>
      </a>
      <button
        className="menu icon"
        aria-expanded={open}
        aria-label="Menu"
        onClick={() => setOpen(!open)}
      >
        {open ? <X /> : <Menu />}
      </button>
      <nav aria-label="Admin navigation">
        {sections.map(({ id, label, icon: Icon }) =>
          id ? (
            <a
              key={id}
              href={'#' + id}
              aria-current={active === id ? 'page' : undefined}
              onClick={() => setOpen(false)}
            >
              <Icon size={18} />
              {label}
            </a>
          ) : (
            <button key={label} disabled title="Not available in this build">
              <Icon size={18} />
              {label}
            </button>
          ),
        )}
      </nav>
      <button className="logout" onClick={logout}>
        <LogOut size={18} />
        Logout
      </button>
    </aside>
  );
}

interface HeaderProps {
  title: string;
  back?: string;
  refresh?: () => void;
  pending?: number;
  children?: ReactNode;
}

export function Header({ title, back, pending, refresh, children }: HeaderProps) {
  return (
    <header className="topbar">
      <div className="line">
        {back && (
          <a className="icon" href={back} aria-label="Go back">
            <ArrowLeft size={20} />
          </a>
        )}
        <h1>{title}</h1>
      </div>
      <div className="line">
        {refresh && (
          <button className="icon" onClick={refresh} aria-label="Refresh" title="Refresh">
            <RefreshCw size={17} />
          </button>
        )}
        {pending !== undefined && (
          <a
            className="icon"
            href="#notifications"
            aria-label={'Notifications, ' + pending + ' pending'}
          >
            <Bell size={20} />
            {pending > 0 && <b className="count">{pending}</b>}
          </a>
        )}
        {children ?? (
          <div className="line identity">
            <span className="avatar">AD</span>
            <b>Administrator</b>
          </div>
        )}
      </div>
    </header>
  );
}

export function SearchBox({
  value,
  onChange,
  hint,
}: {
  value: string;
  onChange: (query: string) => void;
  hint: string;
}) {
  return (
    <label className="input search">
      <Search size={20} />
      <input
        type="search"
        aria-label={hint}
        placeholder={hint}
        value={value}
        onChange={(e) => onChange(e.target.value)}
      />
    </label>
  );
}

export function dateLabel(value: string | null) {
  return value
    ? new Date(value).toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' })
    : '—';
}
