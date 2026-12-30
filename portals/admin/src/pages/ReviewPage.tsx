import { useState } from 'react';
import { Header, dateLabel } from '../components/Layout';
import { DocumentPreview } from '../components/DocumentPreview';
import type { Decision, FarmerRequest } from '../models/FarmerRequest';
import type { ReviewActions } from '../services/VerificationService';

interface Props {
  farmer: FarmerRequest;
  actions: ReviewActions;
  onDecision: (status: Decision) => void;
}

export function ReviewPage({ farmer, actions, onDecision }: Props) {
  const [reason, setReason] = useState('');
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const bothSides = farmer.documentCount === 3;

  async function decide(status: Decision) {
    if (status === 'Rejected' && !reason.trim()) {
      setError('Enter a reason for rejection.');
      return;
    }
    setBusy(true);
    setError('');
    try {
      await actions.submitDecision(farmer, status, status === 'Rejected' ? reason.trim() : '');
      onDecision(status);
    } catch {
      setError('Could not confirm the decision. Refresh the list and reopen this request.');
      setBusy(false);
    }
  }

  return (
    <>
      <Header title={'Farmer Verification · ' + farmer.displayName} back="#verification">
        <span className={'badge ' + farmer.status}>
          {farmer.status === 'Pending' ? 'Under Review' : farmer.status}
        </span>
      </Header>
      <main className="details">
        <div className="stack">
          <dl className="card facts">
            <div>
              <dt>Farmer Name</dt>
              <dd>
                <b>{farmer.displayName}</b>
              </dd>
            </div>
            <div>
              <dt>Email &amp; Age</dt>
              <dd>
                {farmer.email}
                {farmer.age && ' · ' + farmer.age + ' years'}
              </dd>
            </div>
            <div>
              <dt>Farm Name</dt>
              <dd>
                <b>{farmer.farm || '—'}</b>
              </dd>
            </div>
            <div>
              <dt>Farm Location</dt>
              <dd>{farmer.district || '—'}</dd>
            </div>
            <div>
              <dt>Kisan Card Number</dt>
              <dd>
                <code>{farmer.card}</code>
              </dd>
            </div>
            <div>
              <dt>Submitted Date</dt>
              <dd>{dateLabel(farmer.submittedAt)}</dd>
            </div>
          </dl>
          <section className="card documents">
            <h2>Submitted Document Preview</h2>
            <div className="previews">
              <DocumentPreview
                title="Kisan Card"
                url={actions.documentUrl(farmer.submission, 'kisan')}
              />
              <DocumentPreview
                title={bothSides ? 'Citizenship front' : 'Citizenship (single image)'}
                url={actions.documentUrl(farmer.submission, 'citizenshipFront')}
              />
              {bothSides && (
                <DocumentPreview
                  title="Citizenship back"
                  url={actions.documentUrl(farmer.submission, 'citizenshipBack')}
                />
              )}
            </div>
          </section>
        </div>
        <section className="card decision">
          <h2>Verification Decision</h2>
          {farmer.status === 'Pending' ? (
            <>
              <p>
                {bothSides
                  ? 'Check the Kisan Card and both sides of the citizenship certificate before approving.'
                  : 'One citizenship image is missing. Reject this submission and ask the farmer to upload both sides.'}
              </p>
              <label>
                Rejection Reason (required if rejecting)
                <textarea
                  maxLength={500}
                  placeholder="e.g., Kisan Card number does not match citizenship record…"
                  disabled={busy}
                  value={reason}
                  onChange={(event) => {
                    setReason(event.target.value);
                    setError('');
                  }}
                />
              </label>
              {error && <p role="alert">{error}</p>}
              <div className="actions">
                <button className="primary" disabled={busy || !bothSides} onClick={() => decide('Approved')}>
                  Approve Verification
                </button>
                <button className="danger" disabled={busy} onClick={() => decide('Rejected')}>
                  Reject Verification
                </button>
              </div>
            </>
          ) : (
            <>
              <p>Verification {farmer.status.toLowerCase()}.</p>
              {farmer.reason && <p className="reason">{farmer.reason}</p>}
              <a href="#verification">Back to verifications</a>
            </>
          )}
        </section>
      </main>
    </>
  );
}
