import { useEffect, useState } from 'react';
import { ArrowRight, Bell, BriefcaseBusiness, Loader2, MessageSquareText, UserRound } from 'lucide-react';
import { Link } from 'react-router-dom';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import Button, { buttonClasses } from '../../../shared/components/ui/Button.jsx';
import Card from '../../../shared/components/ui/Card.jsx';
import { getDashboardStats } from '../api/dashboardService.js';

export default function DeveloperDashboard() {
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [reloadKey, setReloadKey] = useState(0);
  const completion = stats?.profileCompletionPercentage ?? 0;

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    setError('');

    getDashboardStats({ signal: controller.signal })
      .then((result) => {
        if (!controller.signal.aborted) setStats(result);
      })
      .catch((loadError) => {
        if (controller.signal.aborted || loadError?.name === 'AbortError') return;
        setError(loadError.message || 'Impossible de charger le tableau de bord.');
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
        <h1 className="mt-1 text-3xl font-extrabold tracking-tight">Mon tableau de bord</h1>
        <p className="mt-2 text-sm text-muted">
          Suivez votre profil et retrouvez rapidement vos messages et candidatures.
        </p>

        {loading && (
          <Card className="mt-8 flex items-center justify-center gap-3 p-10" role="status">
            <Loader2 className="h-5 w-5 animate-spin text-brand" aria-hidden="true" />
            <span className="text-sm font-medium text-muted">Chargement du tableau de bord...</span>
          </Card>
        )}

        {!loading && error && (
          <Card className="mt-8 flex flex-col items-start gap-4 p-6" role="alert">
            <p className="text-sm font-medium text-red-700">{error}</p>
            <Button type="button" variant="outline" onClick={() => setReloadKey((key) => key + 1)}>
              Réessayer
            </Button>
          </Card>
        )}

        {!loading && !error && stats && (
          <>
            <Card className="mt-8 p-6">
              <div className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
                <div>
                  <h2 className="text-xl font-bold">
                    {stats.firstName} {stats.lastName}
                  </h2>
                  <p className="mt-1 text-sm text-muted">{stats.email}</p>
                  <p className="mt-3 text-sm font-semibold text-brand">
                    {stats.title || 'Titre professionnel à renseigner'}
                  </p>
                  {stats.city && <p className="mt-1 text-sm text-muted">{stats.city}</p>}
                </div>
                <Link to="/developpeur/profil" className={buttonClasses('outline')}>
                  Consulter et modifier mon profil
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </Link>
              </div>
            </Card>

            <section aria-label="Statistiques de mon compte" className="mt-5 grid gap-5 md:grid-cols-2">
              <Card className="p-6">
                <div className="flex items-center justify-between gap-4">
                  <div>
                    <p className="text-sm font-semibold text-muted">Complétion du profil</p>
                    <p className="mt-2 text-4xl font-extrabold text-ink">{completion} %</p>
                  </div>
                  <UserRound className="h-8 w-8 text-brand" aria-hidden="true" />
                </div>
                <div
                  className="mt-5 h-3 w-full overflow-hidden rounded-full bg-gray-200"
                  role="progressbar"
                  aria-label="Complétion du profil"
                  aria-valuemin={0}
                  aria-valuemax={100}
                  aria-valuenow={completion}
                >
                  <div
                    className="h-full rounded-full bg-brand transition-all duration-300"
                    style={{ width: `${completion}%` }}
                  />
                </div>
                <p className="mt-3 text-xs text-muted">
                  Complétez vos informations, compétences et expériences pour améliorer votre profil.
                </p>
              </Card>

              <Card className="p-6">
                <div className="flex items-center justify-between gap-4">
                  <div>
                    <p className="text-sm font-semibold text-muted">Messages non lus</p>
                    <p className="mt-2 text-4xl font-extrabold text-ink">{stats.unreadMessages}</p>
                  </div>
                  <Bell className="h-8 w-8 text-brand" aria-hidden="true" />
                </div>
                <p className="mt-5 text-xs text-muted">
                  Les messages reçus des organisations apparaissent dans votre boîte de réception.
                </p>
              </Card>
            </section>

            <section aria-labelledby="developer-actions-title" className="mt-10">
              <h2 id="developer-actions-title" className="text-xl font-bold">Raccourcis</h2>
              <div className="mt-4 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                <Card className="flex flex-col items-start gap-4 p-6">
                  <div>
                    <h3 className="font-bold">Mettre à jour mon profil</h3>
                    <p className="mt-1 text-sm text-muted">Ajoutez vos compétences, expériences et coordonnées.</p>
                  </div>
                  <Link to="/developpeur/profil" className={buttonClasses('primary')}>
                    Modifier mon profil
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </Link>
                </Card>
                <Card className="flex flex-col items-start gap-4 p-6">
                  <div>
                    <h3 className="font-bold">Messages et candidatures</h3>
                    <p className="mt-1 text-sm text-muted">Consultez les organisations qui vous ont contacté.</p>
                  </div>
                  <Link to="/developpeur/messages" className={buttonClasses('primary')}>
                    <MessageSquareText className="h-4 w-4" aria-hidden="true" />
                    Ouvrir mes messages
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </Link>
                </Card>
                <Card className="flex flex-col items-start gap-4 p-6">
                  <div>
                    <h3 className="font-bold">Trouver une opportunité</h3>
                    <p className="mt-1 text-sm text-muted">Parcourez les offres publiées par les organisations.</p>
                  </div>
                  <Link to="/developpeur/offres" className={buttonClasses('primary')}>
                    <BriefcaseBusiness className="h-4 w-4" aria-hidden="true" />
                    Parcourir les offres
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </Link>
                </Card>
              </div>
              <Link
                to="/developpeur/candidatures"
                className="mt-4 inline-flex items-center gap-2 text-sm font-semibold text-brand hover:text-brand-dark"
              >
                Suivre mes candidatures
                <ArrowRight className="h-4 w-4" aria-hidden="true" />
              </Link>
            </section>
          </>
        )}
      </main>
      <Footer />
    </div>
  );
}
