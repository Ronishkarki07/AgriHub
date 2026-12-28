import { useState } from 'react';
import { ExternalLink, FileImage } from 'lucide-react';

interface Props {
  title: string;
  url: string;
}

export function DocumentPreview({ title, url }: Props) {
  const [error, setError] = useState(false);
  return (
    <a
      href={url}
      target="_blank"
      rel="noopener noreferrer"
      className="document"
      aria-label={'Open full ' + title + ' image'}
    >
      {error ? <FileImage size={40} /> : <img alt="" src={url} onError={() => setError(true)} />}
      <span>
        {title} <ExternalLink size={14} />
      </span>
      {error && <small>Preview unavailable</small>}
    </a>
  );
}
