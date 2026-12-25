import { useEffect, useState } from 'react';
import { BriefcaseBusiness, Loader2, RotateCw } from 'lucide-react';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import Card from '../../../shared/components/ui/Card.jsx';
import { getApplications } from '../api/applicationService.js';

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

export default function SuiviCandidatures() {
  const [applications, setApplications] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [reloadKey, setReloadKey] = useState(0);

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    setError('');

    getApplications({ signal: controller.signal })
      .then((result) => {
        if (!controller.signal.aborted) setApplications(result);
      })
      .catch((loadError) => {
        if (controller.signal.aborted || loadError?.name === 'AbortError') return;
        setError(loadError.message || 'Impossible de charger vos candidatures.');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [reloadKey]);

  return (
    <div className="flex min-h-screen flex-col bg-canvas text-ink">
      <Header />
      <main className="mx-auto w-full max-w-[1128px] flex-1 px-4 py-10">
        <p className="text-sm font-semibold uppercase tracking-wide text-brand">Espace développeur</p>
        <h1 className="mt-1 text-3xl font-extrabold tracking-tight text-ink">
          Suivi de mes candidatures
        </h1>
        <p className="mt-2 text-sm text-muted">
          Consultez les offres auxquelles vous avez postulé et les réponses des organisations.
        </p>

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
            Vous n’avez pas encore postulé à une offre.
          </Card>
        )}

        {!loading && !error && applications.length > 0 && (
          <section aria-label="Liste de mes candidatures" className="mt-8 space-y-4">
            {applications.map((application) => (
              <Card key={application.id} className="p-5">
                <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-start">
                  <div className="flex min-w-0 items-start gap-3">
                    <BriefcaseBusiness className="mt-1 h-5 w-5 shrink-0 text-brand" aria-hidden="true" />
                    <div className="min-w-0">
                      <h2 className="font-bold text-ink">{application.offer}</h2>
                      <p className="mt-1 text-sm text-muted">{application.organisation}</p>
                      <time
                        className="mt-2 block text-xs text-muted"
                        dateTime={application.appliedAt}
                      >
                        Candidature envoyée le {formatDate(application.appliedAt)}
                      </time>
                    </div>
                  </div>
                  <span
                    className={`inline-flex w-fit shrink-0 items-center rounded-full px-3 py-1 text-sm font-semibold ${
                      statusClasses[application.status] || 'bg-gray-100 text-gray-800'
                    }`}
                  >
                    {statusLabels[application.status] || application.status}
                  </span>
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
