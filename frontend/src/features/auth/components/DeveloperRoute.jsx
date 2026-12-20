import { Navigate } from 'react-router-dom';
import { getAuthSession } from '../api/authSession.js';

/** ST-35 à ST-45 : réserve une page aux développeurs connectés. */
export default function DeveloperRoute({ children }) {
  if (getAuthSession()?.role !== 'DEVELOPPEUR') {
    return <Navigate to="/developpeur/connexion" replace />;
  }
  return children;
}
