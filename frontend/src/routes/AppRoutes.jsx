import { Navigate, Route, Routes } from 'react-router-dom';
import LoginDeveloppeur from '../features/auth/pages/LoginDeveloppeur.jsx';
import SignupDeveloppeur from '../features/auth/pages/SignupDeveloppeur.jsx';
import LoginOrganisation from '../features/auth/pages/LoginOrganisation.jsx';
import SignupOrganisation from '../features/auth/pages/SignupOrganisation.jsx';
import Home from '../features/home/pages/Home.jsx';
import ProfilDeveloppeur from '../pages/profil/ProfilDeveloppeur.jsx';
import ProfilCreation from '../pages/profil/ProfilCreation.jsx';
import MessagesEtNotifications from '../features/messages/pages/MessagesEtNotifications.jsx';
import SuiviCandidatures from '../features/applications/pages/SuiviCandidatures.jsx';
import OrganisationApplications from '../features/applications/pages/OrganisationApplications.jsx';
import OrganisationDashboard from '../features/dashboard/pages/OrganisationDashboard.jsx';
import DeveloperDashboard from '../features/dashboard/pages/DeveloperDashboard.jsx';
import OffresOrganisation from '../features/offres/pages/OffresOrganisation.jsx';
import DeveloperOffers from '../features/offres/pages/DeveloperOffers.jsx';
import DeveloppeursDisponibles from '../pages/organisation/DeveloppeursDisponibles.jsx';
import OrganisationRoute from '../features/auth/components/OrganisationRoute.jsx';
import DeveloperRoute from '../features/auth/components/DeveloperRoute.jsx';

export default function AppRoutes() {
  return (
    <Routes>
      <Route path="/" element={<Home />} />
      <Route path="/developpeur/connexion" element={<LoginDeveloppeur />} />
      <Route path="/developpeur/inscription" element={<SignupDeveloppeur />} />
      <Route
        path="/developpeur/profil"
        element={<DeveloperRoute><ProfilDeveloppeur /></DeveloperRoute>}
      />
      <Route
        path="/developpeur/profil/creation"
        element={<DeveloperRoute><ProfilCreation /></DeveloperRoute>}
      />
      <Route
        path="/developpeur/messages"
        element={<DeveloperRoute><MessagesEtNotifications /></DeveloperRoute>}
      />
      <Route
        path="/developpeur/candidatures"
        element={<DeveloperRoute><SuiviCandidatures /></DeveloperRoute>}
      />
      <Route
        path="/developpeur/dashboard"
        element={<DeveloperRoute><DeveloperDashboard /></DeveloperRoute>}
      />
      <Route
        path="/developpeur/offres"
        element={<DeveloperRoute><DeveloperOffers /></DeveloperRoute>}
      />
      {/* ST-27 à ST-34 : routes de connexion et d’inscription de l’organisation. */}
      <Route path="/organisation/connexion" element={<LoginOrganisation />} />
      <Route path="/organisation/inscription" element={<SignupOrganisation />} />
      <Route
        path="/organisation/offres"
        element={
          <OrganisationRoute>
            <OffresOrganisation />
          </OrganisationRoute>
        }
      />
      <Route
        path="/organisation/developpeurs"
        element={
          <OrganisationRoute>
            <DeveloppeursDisponibles />
          </OrganisationRoute>
        }
      />
      <Route
        path="/organisation/candidatures"
        element={
          <OrganisationRoute>
            <OrganisationApplications />
          </OrganisationRoute>
        }
      />
      <Route
        path="/organisation/dashboard"
        element={
          <OrganisationRoute>
            <OrganisationDashboard />
          </OrganisationRoute>
        }
      />
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
