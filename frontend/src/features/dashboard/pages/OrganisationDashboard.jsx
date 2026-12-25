import { useEffect, useState } from 'react';
import { ArrowRight, BriefcaseBusiness, Loader2, MessageSquareText, UsersRound } from 'lucide-react';
import { Link } from 'react-router-dom';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import Button, { buttonClasses } from '../../../shared/components/ui/Button.jsx';
import Card from '../../../shared/components/ui/Card.jsx';
import { getDashboardStats } from '../api/dashboardService.js';
import { listOffres } from '../../offres/api/offresService.js';

const statCards = [
  {
    key: 'publishedOffers',
    label: 'Offres publiées',
    icon: BriefcaseBusiness,
    description: 'Offres gérées par votre organisation',
  },
  {
    key: 'applicationsReceived',
    label: 'Candidatures reçues',
    icon: UsersRound,
    description: 'Candidatures reçues sur vos offres',
  },
  {
    key: 'candidatesContacted',
    label: 'Candidats contactés',
    icon: UsersRound,
    description: 'Développeurs uniques contactés',
  },
  {
    key: 'messagesSent',
    label: 'Messages envoyés',
    icon: MessageSquareText,
    description: 'Messages envoyés depuis votre compte',
  },
];

export default function OrganisationDashboard() {
  const [stats, setStats] = useState(null);
  const [offers, setOffers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [reloadKey, setReloadKey] = useState(0);

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    setError('');

    Promise.all([
      getDashboardStats({ signal: controller.signal }),
      listOffres({ signal: controller.signal }),
    ])
      .then(([result, organisationOffers]) => {
        if (!controller.signal.aborted) setStats(result);
        if (!controller.signal.aborted) setOffers(organisationOffers);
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
        <p className="text-sm font-semibold uppercase tracking-wide text-brand">Espace organisation</p>
        <h1 className="mt-1 text-3xl font-extrabold tracking-tight">Tableau de bord</h1>
        <p className="mt-2 text-sm text-muted">
          Retrouvez vos indicateurs de recrutement et accédez rapidement à vos outils.
        </p>

        {loading && (
          <Card className="mt-8 flex items-center justify-center gap-3 p-10" role="status">
            <Loader2 className="h-5 w-5 animate-spin text-brand" aria-hidden="true" />
            <span className="text-sm font-medium text-muted">Chargement des statistiques...</span>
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
            <section aria-label="Statistiques de recrutement" className="mt-8 grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
              {statCards.map(({ key, label, icon: Icon, description }) => (
                <Card key={key} className="p-6">
                  <div className="flex items-start justify-between gap-4">
                    <div>
                      <p className="text-sm font-semibold text-muted">{label}</p>
                      <p className="mt-3 text-4xl font-extrabold text-ink">{stats[key]}</p>
                    </div>
                    <span className="rounded-xl bg-brand-soft p-3 text-brand">
                      <Icon className="h-6 w-6" aria-hidden="true" />
                    </span>
                  </div>
                  <p className="mt-4 text-xs text-muted">{description}</p>
                </Card>
              ))}
            </section>

            <section aria-labelledby="published-offers-title" className="mt-10">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <h2 id="published-offers-title" className="text-xl font-bold">
                  Mes offres publiées
                </h2>
                <Link to="/organisation/offres" className={buttonClasses('outline')}>
                  Gérer mes offres
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </Link>
              </div>
              {offers.length === 0 ? (
                <Card className="mt-4 p-6 text-sm text-muted">
                  Vous n’avez pas encore publié d’offre.
                </Card>
              ) : (
                <div className="mt-4 grid gap-4 sm:grid-cols-2">
                  {offers.map((offer) => (
                    <Card key={offer.id} className="p-5">
                      <h3 className="font-bold">{offer.title}</h3>
                      <p className="mt-2 text-sm text-muted">
                        {[offer.secteur, offer.ville].filter(Boolean).join(' · ') ||
                          'Informations complémentaires non renseignées'}
                      </p>
                    </Card>
                  ))}
                </div>
              )}
            </section>

            <section aria-labelledby="recruitment-actions-title" className="mt-10">
              <h2 id="recruitment-actions-title" className="text-xl font-bold">Raccourcis</h2>
              <div className="mt-4 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                <Card className="flex flex-col items-start gap-4 p-6">
                  <div>
                    <h3 className="font-bold">Publier une offre</h3>
                    <p className="mt-1 text-sm text-muted">Ajoutez une opportunité pour attirer des candidats.</p>
                  </div>
                  <Link to="/organisation/offres" className={buttonClasses('primary')}>
                    Gérer mes offres
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </Link>
                </Card>
                <Card className="flex flex-col items-start gap-4 p-6">
                  <div>
                    <h3 className="font-bold">Rechercher des développeurs</h3>
                    <p className="mt-1 text-sm text-muted">Parcourez les profils disponibles et contactez-les.</p>
                  </div>
                  <Link to="/organisation/developpeurs" className={buttonClasses('primary')}>
                    Rechercher des candidats
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </Link>
                </Card>
                <Card className="flex flex-col items-start gap-4 p-6">
                  <div>
                    <h3 className="font-bold">Gérer les candidatures</h3>
                    <p className="mt-1 text-sm text-muted">Consultez les profils intéressés par vos offres.</p>
                  </div>
                  <Link to="/organisation/candidatures" className={buttonClasses('primary')}>
                    Candidatures reçues
                    <ArrowRight className="h-4 w-4" aria-hidden="true" />
                  </Link>
                </Card>
              </div>
            </section>
          </>
        )}
      </main>
      <Footer />
    </div>
  );
}
