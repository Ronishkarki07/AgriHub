import { useEffect, useRef, useState } from 'react';
import type { AdminUser } from '../models/AdminUser';

interface Props {
  user: AdminUser;
  onCancel: () => void;
  onConfirm: () => Promise<void>;
}

export function DeleteUserDialog({ user, onCancel, onConfirm }: Props) {
  const dialog = useRef<HTMLDialogElement>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    const element = dialog.current!;
    element.showModal();
    return () => element.close();
  }, []);

  async function confirm() {
    setBusy(true);
    setError('');
    try {
      await onConfirm();
    } catch {
      setError('Could not confirm deletion. Cancel and refresh the user list before trying again.');
      setBusy(false);
    }
  }

  return (
    <dialog
      className="card delete-dialog"
      ref={dialog}
      aria-labelledby="delete-title"
      aria-describedby="delete-description"
      onCancel={(event) => {
        event.preventDefault();
        if (!busy) onCancel();
      }}
    >
      <h2 id="delete-title">Delete {user.role === 'FARMER' ? 'farmer' : 'consumer'} account?</h2>
      <p id="delete-description">
        This permanently deletes the account for <strong>{user.email}</strong>
        {user.role === 'FARMER' && ', including all product listings and verification documents'}.
        This cannot be undone.
      </p>
      {error && <p role="alert">{error}</p>}
      <div className="line">
        <button className="outline" disabled={busy} onClick={onCancel}>Cancel</button>
        <button className="danger" disabled={busy} onClick={confirm}>
          {busy ? 'Deleting…' : 'Delete account'}
        </button>
      </div>
    </dialog>
  );
}
