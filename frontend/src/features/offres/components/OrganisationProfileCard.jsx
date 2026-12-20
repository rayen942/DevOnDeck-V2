/** Composant de profil organisation affiché dans la gestion des offres (US 12 à 14). */
import { useCallback, useEffect, useState } from 'react';
import { Building2, Edit3, Globe, Mail, MapPin, Save, X } from 'lucide-react';
import Button from '../../../shared/components/ui/Button.jsx';
import Input from '../../../shared/components/ui/Input.jsx';
import { getOrganisationSession, updateOrganisationProfile } from '../api/organisationService.js';

const emptyForm = {
  raisonSociale: '',
  secteur: '',
  ville: '',
  siteWeb: '',
};

function validateWebsite(value) {
  if (!value.trim()) return '';
  try {
    const website = new URL(value.trim());
    if (!['http:', 'https:'].includes(website.protocol) || !website.hostname) {
      return 'Saisissez une URL complète commençant par http:// ou https://.';
    }
  } catch {
    return 'Saisissez une URL complète commençant par http:// ou https://.';
  }
  return '';
}

/**
 * Charge et permet d'éditer les coordonnées affichées au-dessus de la liste des offres.
 * @param {{ onNameLoaded?: (name: string) => void }} props
 */
export default function OrganisationProfileCard({ onNameLoaded }) {
  const [profile, setProfile] = useState(null);
  const [form, setForm] = useState(emptyForm);
  const [loading, setLoading] = useState(true);
  const [editing, setEditing] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [status, setStatus] = useState('');
  const [fieldErrors, setFieldErrors] = useState({});

  const loadProfile = useCallback(async (signal) => {
    setError('');
    try {
      const current = await getOrganisationSession({ signal });
      if (!signal?.aborted) {
        setProfile(current);
        onNameLoaded?.(current.raisonSociale);
        setForm({
          raisonSociale: current.raisonSociale || '',
          secteur: current.secteur || '',
          ville: current.ville || '',
          siteWeb: current.siteWeb || '',
        });
      }
    } catch (loadError) {
      if (!signal?.aborted) setError(loadError.message);
    } finally {
      if (!signal?.aborted) setLoading(false);
    }
  }, [onNameLoaded]);

  useEffect(() => {
    const controller = new AbortController();
    loadProfile(controller.signal);
    return () => controller.abort();
  }, [loadProfile]);

  const handleChange = (field) => (event) => {
    const value = event.target.value;
    setForm((current) => ({ ...current, [field]: value }));
    setFieldErrors((current) => ({ ...current, [field]: '' }));
  };

  const startEditing = () => {
    setForm({
      raisonSociale: profile.raisonSociale || '',
      secteur: profile.secteur || '',
      ville: profile.ville || '',
      siteWeb: profile.siteWeb || '',
    });
    setError('');
    setStatus('');
    setFieldErrors({});
    setEditing(true);
  };

  const hasChanges = profile && (
    form.raisonSociale.trim() !== profile.raisonSociale ||
    form.secteur.trim() !== profile.secteur ||
    form.ville.trim() !== profile.ville ||
    form.siteWeb.trim() !== (profile.siteWeb || '')
  );
  /** Valide les champs avant l'appel API afin de conserver les messages de champ existants. */
  const handleSave = async () => {
    const nextWebsiteError = validateWebsite(form.siteWeb);
    const nextFieldErrors = {
      raisonSociale: !form.raisonSociale.trim()
        ? 'La raison sociale est obligatoire.'
        : form.raisonSociale.trim().length > 200
          ? 'La raison sociale ne doit pas dépasser 200 caractères.'
          : '',
      secteur: !form.secteur.trim()
        ? 'Le secteur est obligatoire.'
        : form.secteur.trim().length > 100
          ? 'Le secteur ne doit pas dépasser 100 caractères.'
          : '',
      ville: !form.ville.trim()
        ? 'La ville est obligatoire.'
        : form.ville.trim().length > 100
          ? 'La ville ne doit pas dépasser 100 caractères.'
          : '',
      siteWeb: form.siteWeb.trim().length > 255
        ? 'Le site web ne doit pas dépasser 255 caractères.'
        : nextWebsiteError,
    };
    setFieldErrors(nextFieldErrors);
    if (Object.values(nextFieldErrors).some(Boolean)) return;

    setError('');
    setSaving(true);
    try {
      const updated = await updateOrganisationProfile({
        raisonSociale: form.raisonSociale.trim(),
        secteur: form.secteur.trim(),
        ville: form.ville.trim(),
        siteWeb: form.siteWeb.trim() || null,
      });
      setProfile(updated);
      onNameLoaded?.(updated.raisonSociale);
      setEditing(false);
      setStatus('Profil organisation mis à jour.');
    } catch (saveError) {
      setError(saveError.message);
    } finally {
      setSaving(false);
    }
  };

  if (loading) {
    return (
      <div className="mb-8 rounded-2xl border border-line bg-white p-6" aria-busy="true">
        <div className="h-5 w-48 animate-pulse rounded bg-line" />
        <div className="mt-4 h-10 w-full animate-pulse rounded bg-line" />
      </div>
    );
  }

  if (!profile) {
    return (
      <div role="alert" className="mb-8 rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-800">
        {error || 'Impossible de charger les informations de l’organisation.'}
      </div>
    );
  }

  return (
    <section className="mb-8 rounded-2xl border border-line bg-white p-6 shadow-sm sm:p-8">
      <div className="flex flex-wrap items-center justify-between gap-3 border-b border-line pb-4">
        <div>
          <h2 className="text-xl font-bold text-ink">Profil de l’organisation</h2>
          <p className="text-sm text-muted">Gérez les coordonnées associées à votre espace.</p>
        </div>
        {!editing && (
          <Button type="button" variant="ghost" onClick={startEditing} className="text-sm">
            <Edit3 className="h-4 w-4" aria-hidden="true" />
            Modifier
          </Button>
        )}
      </div>

      {status && <p role="status" className="mt-4 text-sm font-medium text-green-700">{status}</p>}
      {error && <p role="alert" className="mt-4 rounded-lg border border-red-200 bg-red-50 p-3 text-sm text-red-800">{error}</p>}

      {editing ? (
        <div className="mt-5 space-y-4">
          <Input
            id="organisation-profile-name"
            label="Raison sociale"
            icon={Building2}
            autoComplete="organization"
            value={form.raisonSociale}
            onChange={handleChange('raisonSociale')}
            error={fieldErrors.raisonSociale}
            maxLength={200}
            required
          />
          <div className="grid gap-4 sm:grid-cols-2">
            <Input
              id="organisation-profile-sector"
              label="Secteur d’activité"
              icon={Building2}
              value={form.secteur}
              onChange={handleChange('secteur')}
              error={fieldErrors.secteur}
              maxLength={100}
              required
            />
            <Input
              id="organisation-profile-city"
              label="Ville"
              icon={MapPin}
              autoComplete="address-level2"
              value={form.ville}
              onChange={handleChange('ville')}
              error={fieldErrors.ville}
              maxLength={100}
              required
            />
          </div>
          <Input
            id="organisation-profile-website"
            label="Site web (facultatif)"
            icon={Globe}
            type="url"
            placeholder="https://entreprise.com"
            value={form.siteWeb}
            onChange={handleChange('siteWeb')}
            error={fieldErrors.siteWeb}
            maxLength={255}
            autoComplete="url"
          />
          <p className="text-sm text-muted">Adresse e-mail du compte : <span className="font-medium text-ink">{profile.email}</span></p>
          <div className="flex justify-end gap-3 border-t border-line pt-4">
            <Button type="button" variant="ghost" onClick={() => setEditing(false)} className="text-sm">
              <X className="h-4 w-4" aria-hidden="true" />
              Annuler
            </Button>
            <Button
              type="button"
              variant="primary"
              loading={saving}
              disabled={!hasChanges || saving}
              onClick={handleSave}
              className="text-sm"
            >
              <Save className="h-4 w-4" aria-hidden="true" />
              Enregistrer
            </Button>
          </div>
        </div>
      ) : (
        <dl className="mt-5 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <div>
            <dt className="text-xs font-semibold text-muted">Raison sociale</dt>
            <dd className="mt-1 text-sm font-medium text-ink">{profile.raisonSociale}</dd>
          </div>
          <div>
            <dt className="text-xs font-semibold text-muted">Secteur</dt>
            <dd className="mt-1 text-sm font-medium text-ink">{profile.secteur}</dd>
          </div>
          <div>
            <dt className="text-xs font-semibold text-muted">Ville</dt>
            <dd className="mt-1 flex items-center gap-1.5 text-sm font-medium text-ink">
              <MapPin className="h-4 w-4 text-muted" aria-hidden="true" />
              {profile.ville}
            </dd>
          </div>
          <div>
            <dt className="text-xs font-semibold text-muted">Site web</dt>
            <dd className="mt-1 text-sm font-medium text-ink">
              {profile.siteWeb ? (
                <a href={profile.siteWeb} target="_blank" rel="noreferrer" className="inline-flex items-center gap-1 text-brand hover:underline">
                  <Globe className="h-4 w-4" aria-hidden="true" />
                  {profile.siteWeb}
                </a>
              ) : <span className="italic text-muted">Non renseigné</span>}
            </dd>
          </div>
          <div>
            <dt className="text-xs font-semibold text-muted">E-mail du compte</dt>
            <dd className="mt-1 flex items-center gap-1.5 break-all text-sm font-medium text-ink">
              <Mail className="h-4 w-4 flex-shrink-0 text-muted" aria-hidden="true" />
              {profile.email}
            </dd>
          </div>
        </dl>
      )}
    </section>
  );
}
