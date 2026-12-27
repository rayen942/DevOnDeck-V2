import { Navigate } from 'react-router-dom';
import { isOrganisationLoggedIn } from '../api/authSession.js';

/** Réserve une page aux organisations connectées. */
export default function OrganisationRoute({ children }) {
  if (!isOrganisationLoggedIn()) {
    return <Navigate to="/organisation/connexion" replace />;
  }
  return children;
}
