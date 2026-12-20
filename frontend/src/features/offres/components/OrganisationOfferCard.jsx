/** US 13 et US 14 : carte d'une offre de l'organisation avec confirmation de suppression. */
import { MapPin, Tag, Trash2 } from 'lucide-react';
import Button from '../../../shared/components/ui/Button.jsx';
import Card from '../../../shared/components/ui/Card.jsx';

/**
 * Affiche une offre et, si demandé, la confirmation avant sa suppression.
 * @param {object} props Offre, états d'action et rappels fournis par la page.
 */
export default function OrganisationOfferCard({
  offre,
  deletePending,
  deleting,
  busy,
  onRequestDelete,
  onDelete,
  onCancelDelete,
}) {
  const date = new Date(offre.createdAt).toLocaleDateString('fr-FR', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  });

  return (
    <li>
      <Card className="border-l-4 border-l-brand p-5 sm:p-6">
        <div className="flex items-start justify-between gap-4">
          <div className="min-w-0">
            <h3 className="break-words text-lg font-bold">{offre.title}</h3>
            <p className="mt-1 text-sm text-muted">Publiée le {date}</p>
          </div>
          {!deletePending && (
            <div className="flex shrink-0 items-center gap-1">
              <button
                type="button"
                disabled={busy}
                onClick={onRequestDelete}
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

        {/* Le premier clic demande confirmation ; DELETE n'est lancé qu'à validation. */}
        {deletePending && (
          <div role="alertdialog" aria-label="Confirmer la suppression" className="mt-5 rounded-xl border border-red-200 bg-red-50 p-4">
            <p className="text-sm font-medium text-red-800">
              Supprimer définitivement cette offre ? Cette action est irréversible.
            </p>
            <div className="mt-3 flex gap-3">
              <Button
                type="button"
                loading={deleting}
                onClick={onDelete}
                className="!bg-red-600 !px-5 !py-2 !text-sm hover:!bg-red-700"
              >
                Supprimer
              </Button>
              <Button
                type="button"
                variant="ghost"
                disabled={deleting}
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
  );
}
