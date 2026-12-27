import { Loader2, MapPin, Tag, Trash2 } from 'lucide-react';
import Card from '../../../shared/components/ui/Card.jsx';
import Button from '../../../shared/components/ui/Button.jsx';

const formatDate = (iso) =>
  new Date(iso).toLocaleDateString('fr-FR', { day: 'numeric', month: 'long', year: 'numeric' });

export default function OfferListSection({
  offres,
  loadingList,
  listError,
  submitting,
  pendingDeleteId,
  deletingId,
  onRetry,
  onRequestDelete,
  onCancelDelete,
  onConfirmDelete,
}) {
  return (
    <section aria-labelledby="offres-list-title">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 id="offres-list-title" className="text-xl font-bold">
            Offres publiées
          </h2>
          <p className="mt-1 text-sm text-muted">Consultez et gérez vos annonces.</p>
        </div>
        {!loadingList && !listError && (
          <span
            className="rounded-full bg-brand-soft px-3 py-1 text-sm font-bold text-brand"
            aria-label={`${offres.length} offre(s)`}
          >
            {offres.length} {offres.length === 1 ? 'offre' : 'offres'}
          </span>
        )}
      </div>

      {listError && (
        <div
          role="alert"
          className="mt-4 flex flex-wrap items-center justify-between gap-3 rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700"
        >
          {listError}
          <button type="button" onClick={onRetry} className="font-semibold underline">
            Réessayer
          </button>
        </div>
      )}

      {loadingList ? (
        <p className="mt-6 flex items-center gap-2 text-muted" role="status">
          <Loader2 className="h-5 w-5 animate-spin" aria-hidden="true" />
          Chargement de vos offres…
        </p>
      ) : (
        !listError &&
        offres.length === 0 && (
          <Card className="mt-4 p-8 text-center text-muted">
            Vous n’avez pas encore publié d’offre. Utilisez le formulaire pour créer la première.
          </Card>
        )
      )}

      <ul className="mt-4 space-y-4">
        {offres.map((offre) => (
          <li key={offre.id}>
            <Card className="border-l-4 border-l-brand p-5 sm:p-6">
              <div className="flex items-start justify-between gap-4">
                <div className="min-w-0">
                  <h3 className="break-words text-lg font-bold">{offre.title}</h3>
                  <p className="mt-1 text-sm text-muted">
                    Publiée le {formatDate(offre.createdAt)}
                  </p>
                </div>
                {pendingDeleteId !== offre.id && (
                  <div className="flex shrink-0 items-center gap-1">
                    <button
                      type="button"
                      disabled={submitting || deletingId !== null}
                      onClick={() => onRequestDelete(offre.id)}
                      className="rounded-lg p-2 text-muted transition hover:bg-red-50 hover:text-red-600 disabled:cursor-not-allowed disabled:opacity-50"
                      aria-label={`Supprimer l’offre « ${offre.title} »`}
                    >
                      <Trash2 className="h-5 w-5" aria-hidden="true" />
                    </button>
                  </div>
                )}
              </div>

              <div className="mt-4 flex flex-wrap gap-2">
                {offre.secteur && (
                  <span className="inline-flex items-center gap-1.5 rounded-full border border-line bg-gray-50 px-3 py-1.5 text-sm font-medium text-ink">
                    <Tag className="h-4 w-4 text-brand" aria-hidden="true" />
                    {offre.secteur}
                  </span>
                )}
                <span className="inline-flex items-center gap-1.5 rounded-full border border-line bg-gray-50 px-3 py-1.5 text-sm font-medium text-ink">
                  <MapPin className="h-4 w-4 text-brand" aria-hidden="true" />
                  {offre.ville || 'Ville non précisée'}
                </span>
              </div>

              <p className="mt-3 line-clamp-3 whitespace-pre-line break-words text-ink/80">
                {offre.description}
              </p>

              <ul className="mt-4 flex flex-wrap gap-2" aria-label="Compétences recherchées">
                {offre.skills.map((skill) => (
                  <li
                    key={skill}
                    className="rounded-full border border-brand/10 bg-brand-soft px-3 py-1 text-sm font-semibold text-brand"
                  >
                    {skill}
                  </li>
                ))}
              </ul>

              {pendingDeleteId === offre.id && (
                <div
                  role="alertdialog"
                  aria-label="Confirmer la suppression"
                  className="mt-5 rounded-xl border border-red-200 bg-red-50 p-4"
                >
                  <p className="text-sm font-medium text-red-800">
                    Supprimer définitivement cette offre ? Cette action est irréversible.
                  </p>
                  <div className="mt-3 flex gap-3">
                    <Button
                      type="button"
                      loading={deletingId === offre.id}
                      onClick={() => onConfirmDelete(offre.id)}
                      className="!bg-red-600 !px-5 !py-2 !text-sm hover:!bg-red-700"
                    >
                      Supprimer
                    </Button>
                    <Button
                      type="button"
                      variant="ghost"
                      disabled={deletingId === offre.id}
                      onClick={onCancelDelete}
                      className="!px-5 !py-2 !text-sm"
                    >
                      Annuler
                    </Button>
                  </div>
                </div>
              )}
            </Card>
          </li>
        ))}
      </ul>
    </section>
  );
}
