import { Briefcase, Code2, Mail, MapPin, User } from 'lucide-react';
import Card from '../../../shared/components/ui/Card.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import MatchBadge from './MatchBadge.jsx';

export default function DeveloperCard({ developer, onContact }) {
  const fullName = [developer?.prenom, developer?.nom].filter(Boolean).join(' ').trim();
  const languages = Array.isArray(developer?.languages) ? developer.languages : [];
  const hasMatchPercent = typeof developer?.matchPercent === 'number';

  return (
    <Card className="flex h-full flex-col justify-between p-6 transition hover:border-brand/40">
      <div>
        <div className="flex items-start justify-between gap-3">
          <div className="flex min-w-0 items-start gap-3">
            <div
              className="flex h-11 w-11 shrink-0 items-center justify-center rounded-full bg-brand-soft text-brand"
              aria-hidden="true"
            >
              <User className="h-5 w-5" />
            </div>
            <div className="min-w-0">
              <h2 className="truncate text-lg font-bold text-ink">
                {fullName || 'Développeur'}
              </h2>
              <p className="mt-0.5 flex items-center gap-1.5 text-sm font-medium text-brand">
                <Briefcase className="h-4 w-4 shrink-0" aria-hidden="true" />
                <span className="truncate">{developer?.title || 'Développeur'}</span>
              </p>
            </div>
          </div>
          {hasMatchPercent && <MatchBadge percent={developer.matchPercent} />}
        </div>

        {(developer?.city || typeof developer?.experienceYears === 'number') && (
          <div className="mt-4 flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-muted">
            {developer?.city && (
              <span className="inline-flex items-center gap-1">
                <MapPin className="h-3.5 w-3.5" aria-hidden="true" />
                {developer.city}
              </span>
            )}
            {typeof developer?.experienceYears === 'number' && (
              <span>
                {developer.experienceYears} {developer.experienceYears > 1 ? 'ans' : 'an'} d’expérience
              </span>
            )}
          </div>
        )}
      </div>

      <div className="mt-5 border-t border-line pt-4">
        <p className="mb-2 flex items-center gap-1.5 text-xs font-semibold uppercase tracking-wide text-muted">
          <Code2 className="h-3.5 w-3.5" aria-hidden="true" />
          Langages principaux
        </p>
        {languages.length > 0 ? (
          <div className="flex flex-wrap gap-2">
            {languages.map((language) => (
              <span
                key={language}
                className="rounded-full bg-brand-soft px-3 py-1 text-xs font-semibold text-brand"
              >
                {language}
              </span>
            ))}
          </div>
        ) : (
          <p className="text-xs italic text-muted">Aucun langage renseigné</p>
        )}
        {onContact && (
          <Button
            type="button"
            variant="outline"
            onClick={() => onContact(developer)}
            className="mt-5 w-full !px-4 !py-2 !text-sm"
          >
            <Mail className="h-4 w-4" aria-hidden="true" />
            Contacter le candidat
          </Button>
        )}
      </div>
    </Card>
  );
}
