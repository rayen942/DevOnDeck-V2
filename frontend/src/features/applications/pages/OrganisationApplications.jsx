import { useEffect, useState } from 'react';
import { BriefcaseBusiness, CalendarDays, Loader2, RotateCw, UserRound } from 'lucide-react';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import Card from '../../../shared/components/ui/Card.jsx';
import {
  getOrganisationApplications,
  updateOrganisationApplicationStatus,
} from '../api/organisationApplicationsService.js';

const statusLabels = {
  PENDING: 'En attente',
  ACCEPTED: 'Acceptée',
  REJECTED: 'Refusée',
};

const statusClasses = {
  PENDING: 'bg-amber-100 text-amber-800',
  ACCEPTED: 'bg-green-100 text-green-800',
  REJECTED: 'bg-red-100 text-red-800',
};

function formatDate(value) {
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? value
    : new Intl.DateTimeFormat('fr-FR', { dateStyle: 'medium', timeStyle: 'short' }).format(date);
}

export default function OrganisationApplications() {
  const [applications, setApplications] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [reloadKey, setReloadKey] = useState(0);
  const [updatingId, setUpdatingId] = useState(null);
  const [actionError, setActionError] = useState('');
  const [successMessage, setSuccessMessage] = useState('');

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    setError('');

    getOrganisationApplications({ signal: controller.signal })
      .then((result) => {
        if (!Array.isArray(result)) {
          throw new Error('Le serveur a renvoyé une liste de candidatures invalide.');
        }
        if (!controller.signal.aborted) setApplications(result);
      })
      .catch((loadError) => {
        if (controller.signal.aborted || loadError?.name === 'AbortError') return;
        setError(loadError.message || 'Impossible de charger les candidatures.');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [reloadKey]);

  async function handleStatusChange(application, status) {
    setUpdatingId(application.id);
    setActionError('');
    setSuccessMessage('');
    try {
      const updatedApplication = await updateOrganisationApplicationStatus(application.id, status);
      if (!updatedApplication || !statusLabels[updatedApplication.status]) {
        throw new Error('Le serveur a renvoyé un statut de candidature invalide.');
      }
      setApplications((current) => current.map((item) => (
        item.id === application.id
          ? { ...item, status: updatedApplication.status }
          : item
      )));
      setSuccessMessage(
        `La candidature de ${application.developerFirstName} ${application.developerLastName} a été mise à jour.`
      );
    } catch (updateError) {
      setActionError(updateError.message || 'Impossible de mettre à jour cette candidature.');
    } finally {
      setUpdatingId(null);
    }
  }

  return (
    <div className="flex min-h-screen flex-col bg-canvas text-ink">
      <Header />
      <main className="mx-auto w-full max-w-[1128px] flex-1 px-4 py-10">
        <p className="text-sm font-semibold uppercase tracking-wide text-brand">Espace organisation</p>
        <h1 className="mt-1 text-3xl font-extrabold tracking-tight">Candidatures reçues</h1>
        <p className="mt-2 text-sm text-muted">
          Consultez les candidatures déposées sur vos offres et mettez à jour leur statut.
        </p>

        {successMessage && (
          <Card className="mt-6 border border-green-200 bg-green-50 p-4 text-sm font-medium text-green-800" role="status">
            {successMessage}
          </Card>
        )}

        {actionError && (
          <Card className="mt-6 border border-red-200 bg-red-50 p-4 text-sm font-medium text-red-700" role="alert">
            {actionError}
          </Card>
        )}

        {loading && (
          <Card className="mt-8 flex items-center justify-center gap-3 p-10" role="status">
            <Loader2 className="h-5 w-5 animate-spin text-brand" aria-hidden="true" />
            <span className="text-sm font-medium text-muted">Chargement des candidatures...</span>
          </Card>
        )}

        {!loading && error && (
          <Card className="mt-8 flex flex-col items-start gap-4 p-6" role="alert">
            <p className="text-sm font-medium text-red-700">{error}</p>
            <Button type="button" variant="outline" onClick={() => setReloadKey((key) => key + 1)}>
              <RotateCw className="h-4 w-4" aria-hidden="true" />
              Réessayer
            </Button>
          </Card>
        )}

        {!loading && !error && applications.length === 0 && (
          <Card className="mt-8 p-6 text-sm text-muted">
            Vous n’avez pas encore reçu de candidature pour vos offres.
          </Card>
        )}

        {!loading && !error && applications.length > 0 && (
          <section aria-label="Liste des candidatures reçues" className="mt-8 space-y-4">
            {applications.map((application) => (
              <Card key={application.id} className="p-5 sm:p-6">
                <div className="flex flex-col justify-between gap-5 md:flex-row md:items-start">
                  <div className="min-w-0 flex-1">
                    <div className="flex flex-wrap items-center gap-3">
                      <h2 className="text-lg font-bold text-ink">
                        {application.developerFirstName} {application.developerLastName}
                      </h2>
                      <span className={`rounded-full px-3 py-1 text-sm font-semibold ${
                        statusClasses[application.status] || 'bg-gray-100 text-gray-800'
                      }`}>
                        {statusLabels[application.status] || application.status}
                      </span>
                    </div>
                    <a
                      className="mt-1 inline-block text-sm font-medium text-brand hover:underline"
                      href={`mailto:${application.developerEmail}`}
                    >
                      {application.developerEmail}
                    </a>
                    <p className="mt-4 flex items-center gap-2 text-sm text-muted">
                      <BriefcaseBusiness className="h-4 w-4 text-brand" aria-hidden="true" />
                      {application.offer}
                    </p>
                    <p className="mt-2 flex items-center gap-2 text-xs text-muted">
                      <CalendarDays className="h-4 w-4" aria-hidden="true" />
                      Reçue le {formatDate(application.appliedAt)}
                    </p>
                  </div>

                  {application.status === 'PENDING' && (
                    <div className="flex shrink-0 flex-wrap gap-3">
                      <Button
                        type="button"
                        disabled={updatingId !== null}
                        loading={updatingId === application.id}
                        onClick={() => handleStatusChange(application, 'ACCEPTED')}
                      >
                        <UserRound className="h-4 w-4" aria-hidden="true" />
                        Accepter
                      </Button>
                      <Button
                        type="button"
                        variant="outline"
                        disabled={updatingId !== null}
                        onClick={() => handleStatusChange(application, 'REJECTED')}
                      >
                        Refuser
                      </Button>
                    </div>
                  )}
                </div>
              </Card>
            ))}
          </section>
        )}
      </main>
      <Footer />
    </div>
  );
}
