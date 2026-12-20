import { Navigate } from 'react-router-dom';
import { isOrganisationLoggedIn } from '../api/authSession.js';

/** Protège les parcours organisation des US 12 à 14 et redirige les autres rôles. */
export default function OrganisationRoute({ children }) {
  if (!isOrganisationLoggedIn()) {
    return <Navigate to="/organisation/connexion" replace />;
  }
  return children;
}
