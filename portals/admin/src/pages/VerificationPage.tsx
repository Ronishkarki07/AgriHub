import { Header, SearchBox } from '../components/Layout';
import { RequestTable } from '../components/RequestTable';
import { statuses, type FarmerRequest, type Status } from '../models/FarmerRequest';

interface Props {
  requests: FarmerRequest[];
  query: string;
  setQuery: (value: string) => void;
  filter: Status;
  setFilter: (value: Status) => void;
  refresh: () => void;
}

export function VerificationPage({ requests, query, setQuery, filter, setFilter, refresh }: Props) {
  const term = query.trim().toLowerCase();
  const rows = requests.filter((farmer) => {
    const fields = [
      farmer.displayName,
      farmer.farm,
      farmer.district,
      farmer.card,
      farmer.code,
      farmer.email,
    ];
    return farmer.status === filter && fields.join(' ').toLowerCase().includes(term);
  });
  return (
    <>
      <Header title="Farmer Verification" refresh={refresh} />
      <main>
        <div className="toolbar">
          <div className="tabs" role="group" aria-label="Verification status">
            {statuses.map((status) => (
              <button key={status} aria-pressed={filter === status} onClick={() => setFilter(status)}>
                {status} ({requests.filter((r) => r.status === status).length})
              </button>
            ))}
          </div>
          <SearchBox value={query} onChange={setQuery} hint="Search farmer or Kisan Card…" />
        </div>
        <RequestTable
          rows={rows}
          empty={term ? 'No matching farmers.' : 'No ' + filter.toLowerCase() + ' requests.'}
        />
      </main>
    </>
  );
}
