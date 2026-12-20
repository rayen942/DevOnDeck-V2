import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Building2, CheckCircle2, Globe, Mail, MapPin } from 'lucide-react';
import AuthLayout from '../../../shared/components/layout/AuthLayout.jsx';
import Input from '../../../shared/components/ui/Input.jsx';
import Select from '../../../shared/components/ui/Select.jsx';
import PasswordInput from '../../../shared/components/ui/PasswordInput.jsx';
import Button, { buttonClasses } from '../../../shared/components/ui/Button.jsx';
import {
  loginOrganisation,
  persistAuthSession,
  signupOrganisation,
} from '../api/authService.js';
import { ORGANISATION_SECTORS, TUNISIAN_CITIES } from '../../../shared/data/organisationOptions.js';
import { isEmail, passwordLabel, passwordScore } from '../../../shared/utils/validators.js';

const initialForm = {
  raisonSociale: '',
  secteur: '',
  ville: '',
  siteWeb: '',
  email: '',
  password: '',
  confirmation: '',
  terms: false,
};

const strengthStyles = {
  Faible: { bar: 'bg-red-500', text: 'text-red-600', width: 'w-1/4' },
  Moyen: { bar: 'bg-orange-500', text: 'text-orange-700', width: 'w-2/4' },
  Fort: { bar: 'bg-green-600', text: 'text-green-700', width: 'w-full' },
};

function validateOrganisationSignup({ raisonSociale, secteur, email, password, confirmation, terms }) {
  const errors = {};
  if (!raisonSociale.trim()) errors.raisonSociale = 'La raison sociale est obligatoire.';
  if (!secteur.trim()) errors.secteur = 'Le secteur d’activité est obligatoire.';
  if (!isEmail(email)) errors.email = 'Saisissez une adresse e-mail valide.';
  if (password.length < 8) errors.password = 'Le mot de passe doit contenir au moins 8 caractères.';
  if (confirmation !== password) errors.confirmation = 'Les mots de passe ne correspondent pas.';
  if (!terms) errors.terms = 'Vous devez accepter les conditions pour continuer.';
  return errors;
}

export default function SignupOrganisation() {
  const navigate = useNavigate();
  const [form, setForm] = useState(initialForm);
  const [errors, setErrors] = useState({});
  const [serverError, setServerError] = useState('');
  const [autoLoginError, setAutoLoginError] = useState('');
  const [loading, setLoading] = useState(false);
  const [accountCreated, setAccountCreated] = useState(false);

  const update = (field) => (e) => {
    const value = e.target.type === 'checkbox' ? e.target.checked : e.target.value;
    setForm((current) => ({ ...current, [field]: value }));
    setErrors((current) => {
      const next = { ...current };
      delete next[field];
      if (field === 'password') delete next.confirmation;
      return next;
    });
    setServerError('');
  };

  const score = passwordScore(form.password);
  const label = passwordLabel(score);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setServerError('');
    const next = validateOrganisationSignup(form);
    setErrors(next);
    if (Object.keys(next).length > 0) return;

    setLoading(true);
    try {
      await signupOrganisation(form);
      try {
        const session = await loginOrganisation({ email: form.email, password: form.password });
        persistAuthSession(session, false);
        navigate('/organisation/offres', { replace: true });
      } catch (error) {
        setAutoLoginError(error.message);
        setAccountCreated(true);
      }
    } catch (err) {
      setServerError(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <AuthLayout
      mainClassName="signup-organisation-background"
      cardClassName="signup-developer-card"
    >
      {accountCreated ? (
        <div className="py-6 text-center" role="status">
          <CheckCircle2 className="mx-auto h-14 w-14 text-green-600" aria-hidden="true" />
          <h1 className="mt-4 text-2xl font-extrabold">Organisation créée</h1>
          <p className="mt-2 text-muted">
            Votre organisation a été créée, mais la connexion automatique a échoué.
          </p>
          <p role="alert" className="mt-2 text-sm text-red-600">{autoLoginError}</p>
          <Link to="/organisation/connexion" className={buttonClasses('primary', 'mt-6 w-full')}>
            Se connecter
          </Link>
        </div>
      ) : (
        <>
          <div className="mb-5 flex h-12 w-12 items-center justify-center rounded-xl bg-brand-soft text-brand">
            <Building2 className="h-6 w-6" aria-hidden="true" />
          </div>
          <h1 className="text-3xl font-extrabold tracking-tight">Créez votre espace organisation</h1>
          <p className="mt-2 text-muted">Renseignez les informations essentielles.</p>

          <form onSubmit={handleSubmit} noValidate className="mt-8 space-y-5">
            {serverError && (
              <p role="alert" className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700">
                {serverError}
              </p>
            )}

            <Input
              id="organisation-raison-sociale"
              label="Raison sociale"
              icon={Building2}
              autoComplete="organization"
              placeholder="Nom de l’organisation"
              value={form.raisonSociale}
              onChange={update('raisonSociale')}
              error={errors.raisonSociale}
            />

            <div className="grid gap-5 sm:grid-cols-2">
              <Select
                id="organisation-secteur"
                label="Secteur d’activité"
                value={form.secteur}
                onChange={update('secteur')}
                error={errors.secteur}
              >
                <option value="" disabled>Choisir un secteur</option>
                {ORGANISATION_SECTORS.map((sector) => (
                  <option key={sector} value={sector}>{sector}</option>
                ))}
              </Select>
              <Select
                id="organisation-ville"
                label="Ville (facultatif)"
                icon={MapPin}
                autoComplete="address-level2"
                value={form.ville}
                onChange={update('ville')}
                error={errors.ville}
              >
                <option value="">Aucune ville sélectionnée</option>
                {TUNISIAN_CITIES.map((city) => (
                  <option key={city} value={city}>{city}</option>
                ))}
              </Select>
            </div>

            <Input
              id="organisation-site"
              label="Site web (facultatif)"
              icon={Globe}
              type="url"
              placeholder="https://entreprise.com"
              maxLength={255}
              value={form.siteWeb}
              onChange={update('siteWeb')}
            />

            <Input
              id="organisation-signup-email"
              label="Adresse e-mail professionnelle"
              icon={Mail}
              type="email"
              autoComplete="email"
              placeholder="contact@entreprise.com"
              value={form.email}
              onChange={update('email')}
              error={errors.email}
            />

            <div>
              <PasswordInput
                id="organisation-signup-password"
                autoComplete="new-password"
                placeholder="8 caractères minimum"
                value={form.password}
                onChange={update('password')}
                error={errors.password}
              />
              {form.password && (
                <div className="mt-2" aria-live="polite">
                  <div className="h-1.5 overflow-hidden rounded-full bg-gray-200">
                    <div className={`h-full rounded-full transition-all ${strengthStyles[label].bar} ${strengthStyles[label].width}`} />
                  </div>
                  <p className={`mt-1 text-xs font-semibold ${strengthStyles[label].text}`}>
                    Force du mot de passe : {label}
                  </p>
                </div>
              )}
            </div>

            <PasswordInput
              id="organisation-signup-confirmation"
              label="Confirmer le mot de passe"
              autoComplete="new-password"
              value={form.confirmation}
              onChange={update('confirmation')}
              error={errors.confirmation}
            />

            <div>
              <label className="flex cursor-pointer items-start gap-2 text-sm text-ink">
                <input
                  type="checkbox"
                  checked={form.terms}
                  onChange={update('terms')}
                  aria-invalid={Boolean(errors.terms)}
                  aria-describedby={errors.terms ? 'organisation-signup-terms-error' : undefined}
                  className="mt-0.5 h-4 w-4 rounded border-line accent-brand"
                />
                <span>
                  J’accepte les{' '}
                  <a href="#" className="font-semibold text-brand hover:underline">conditions d’utilisation</a>{' '}
                  et la{' '}
                  <a href="#" className="font-semibold text-brand hover:underline">politique de confidentialité</a>.
                </span>
              </label>
              {errors.terms && (
                <p id="organisation-signup-terms-error" role="alert" className="mt-1.5 text-sm text-red-600">{errors.terms}</p>
              )}
            </div>

            <Button type="submit" loading={loading} className="w-full">
              {loading ? 'Création du compte…' : 'Créer mon compte organisation'}
            </Button>
          </form>

          <p className="mt-8 text-center text-sm text-muted">
            Déjà inscrit ?{' '}
            <Link to="/organisation/connexion" className="font-semibold text-brand hover:underline">
              Connectez-vous
            </Link>
          </p>
        </>
      )}
    </AuthLayout>
  );
}
