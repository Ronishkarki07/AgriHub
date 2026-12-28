import type { FarmerRequest } from '../models/FarmerRequest';

export function RequestTable({ rows, empty }: { rows: FarmerRequest[]; empty: string }) {
  return (
    <section className="card table" aria-label="Farmer verification requests">
      <table className="requests">
        <thead>
          <tr>
            <th>Farmer</th>
            <th>Farm &amp; Location</th>
            <th>Kisan Card</th>
            <th>Status</th>
            <th>Action</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((farmer) => (
            <tr key={farmer.code}>
              <td>
                <b>{farmer.displayName || farmer.email}</b>
              </td>
              <td>{[farmer.farm, farmer.district].filter(Boolean).join(' · ') || '—'}</td>
              <td>
                <code>{farmer.card}</code>
              </td>
              <td>
                <span className={'badge ' + farmer.status}>{farmer.status}</span>
              </td>
              <td>
                <a href={'#verification/' + farmer.code}>
                  {farmer.status === 'Pending' ? 'Review Documents' : 'View'}
                </a>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
      {!rows.length && (
        <p role="status" className="empty">
          {empty}
        </p>
      )}
    </section>
  );
}
