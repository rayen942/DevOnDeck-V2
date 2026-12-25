import { useEffect, useState } from 'react';
import { ArrowRight, BriefcaseBusiness, Building2, Loader2, MapPin, RotateCw } from 'lucide-react';
import { Link } from 'react-router-dom';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import Button, { buttonClasses } from '../../../shared/components/ui/Button.jsx';
import Card from '../../../shared/components/ui/Card.jsx';
import { getApplications, applyToOffer } from '../../applications/api/applicationService.js';
import { getDeveloperOffers } from '../api/developerOffersService.js';

function formatDate(value) {
  const date = new Date(value);
  return Number.isNaN(date.getTime())
    ? ''
    : new Intl.DateTimeFormat('fr-FR', { dateStyle: 'medium' }).format(date);
}

export default function DeveloperOffers() {
  const [offers, setOffers] = useState([]);
  const [appliedOfferIds, setAppliedOfferIds] = useState(new Set());
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [reloadKey, setReloadKey] = useState(0);
  const [applyingOfferId, setApplyingOfferId] = useState(null);
  const [applyError, setApplyError] = useState('');
  const [successMessage, setSuccessMessage] = useState('');

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    setError('');

    Promise.all([
      getDeveloperOffers({ signal: controller.signal }),
      getApplications({ signal: controller.signal }),
    ])
      .then(([availableOffers, applications]) => {
        if (controller.signal.aborted) return;
        setOffers(availableOffers);
        setAppliedOfferIds(new Set(applications.map((application) => application.jobOfferId)));
      })
      .catch((loadError) => {
        if (controller.signal.aborted || loadError?.name === 'AbortError') return;
        setError(loadError.message || 'Impossible de charger les offres.');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [reloadKey]);

  async function handleApply(offer) {
    setApplyingOfferId(offer.id);
    setApplyError('');
    setSuccessMessage('');
    try {
      await applyToOffer(offer.id);
      setAppliedOfferIds((current) => new Set(current).add(offer.id));
      setSuccessMessage(`Votre candidature pour « ${offer.title} » a été envoyée.`);
    } catch (submitError) {
      setApplyError(submitError.message || 'Impossible d’envoyer votre candidature.');
    } finally {
      setApplyingOfferId(null);
    }
  }

  return (
    <div className="flex min-h-screen flex-col bg-canvas text-ink">
      <Header />
      <main className="mx-auto w-full max-w-[1128px] flex-1 px-4 py-10">
        <p className="text-sm font-semibold uppercase tracking-wide text-brand">Espace développeur</p>
        <h1 className="mt-1 text-3xl font-extrabold tracking-tight">Offres d’emploi</h1>
        <p className="mt-2 text-sm text-muted">
          Parcourez les offres publiées par les organisations et postulez en quelques clics.
        </p>

        {successMessage && (
          <Card className="mt-6 border border-green-200 bg-green-50 p-4 text-sm font-medium text-green-800" role="status">
            {successMessage}{' '}
            <Link to="/developpeur/candidatures" className="underline">
              Voir mes candidatures
            </Link>
          </Card>
        )}

        {applyError && (
          <Card className="mt-6 border border-red-200 bg-red-50 p-4 text-sm font-medium text-red-700" role="alert">
            {applyError}
          </Card>
        )}

        {loading && (
          <Card className="mt-8 flex items-center justify-center gap-3 p-10" role="status">
            <Loader2 className="h-5 w-5 animate-spin text-brand" aria-hidden="true" />
            <span className="text-sm font-medium text-muted">Chargement des offres...</span>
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

        {!loading && !error && offers.length === 0 && (
          <Card className="mt-8 p-6 text-sm text-muted">
            Aucune offre n’est publiée pour le moment. Revenez bientôt pour découvrir de nouvelles opportunités.
          </Card>
        )}

        {!loading && !error && offers.length > 0 && (
          <section aria-label="Offres disponibles" className="mt-8 space-y-4">
            {offers.map((offer) => {
              const isApplied = appliedOfferIds.has(offer.id);
              const date = formatDate(offer.createdAt);
              return (
                <Card key={offer.id} className="p-5 sm:p-6">
                  <div className="flex flex-col justify-between gap-5 sm:flex-row sm:items-start">
                    <div className="min-w-0 flex-1">
                      <h2 className="text-xl font-bold text-ink">{offer.title}</h2>
                      <div className="mt-2 flex flex-wrap gap-x-5 gap-y-2 text-sm text-muted">
                        <span className="inline-flex items-center gap-1.5">
                          <Building2 className="h-4 w-4 text-brand" aria-hidden="true" />
                          {offer.organisation}
                        </span>
                        {offer.ville && (
                          <span className="inline-flex items-center gap-1.5">
                            <MapPin className="h-4 w-4 text-brand" aria-hidden="true" />
                            {offer.ville}
                          </span>
                        )}
                        {date && <span>Publiée le {date}</span>}
                      </div>
                      {offer.secteur && <p className="mt-2 text-sm font-medium text-muted">{offer.secteur}</p>}
                      <p className="mt-4 whitespace-pre-wrap text-sm leading-6 text-muted">{offer.description}</p>
                      <ul className="mt-4 flex flex-wrap gap-2" aria-label="Compétences recherchées">
                        {offer.skills.map((skill) => (
                          <li
                            key={skill}
                            className="rounded-full bg-brand-soft px-3 py-1 text-xs font-semibold text-brand"
                          >
                            {skill}
                          </li>
                        ))}
                      </ul>
                    </div>
                    <div className="shrink-0">
                      <Button
                        type="button"
                        disabled={isApplied || applyingOfferId !== null}
                        loading={applyingOfferId === offer.id}
                        onClick={() => handleApply(offer)}
                      >
                        {isApplied ? 'Déjà candidaté' : 'Postuler'}
                        {!isApplied && applyingOfferId !== offer.id && (
                          <ArrowRight className="h-4 w-4" aria-hidden="true" />
                        )}
                      </Button>
                    </div>
                  </div>
                </Card>
              );
            })}
          </section>
        )}

        {!loading && !error && (
          <Link
            to="/developpeur/candidatures"
            className={`${buttonClasses('outline')} mt-6`}
          >
            Suivre mes candidatures
            <ArrowRight className="h-4 w-4" aria-hidden="true" />
          </Link>
        )}
      </main>
      <Footer />
    </div>
  );
}
