import { createRoot } from 'react-dom/client';
import { AdminApp } from './AdminApp';
import * as verificationApi from './services/verificationApi';
import './styles/admin.css';

createRoot(document.getElementById('root')!).render(<AdminApp service={verificationApi} />);
