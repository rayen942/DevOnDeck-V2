import { Navigate } from 'react-router-dom';
import { getAuthSession } from '../api/authSession.js';

export default function DeveloperRoute({ children }) {
  if (getAuthSession()?.role !== 'DEVELOPPEUR') {
    return <Navigate to="/developpeur/connexion" replace />;
  }
  return children;
}
