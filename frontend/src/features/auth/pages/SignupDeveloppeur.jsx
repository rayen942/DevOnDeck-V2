import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { Briefcase, CheckCircle2, Mail, MapPin, User } from 'lucide-react';
import AuthLayout from '../../../shared/components/layout/AuthLayout.jsx';
import Input from '../../../shared/components/ui/Input.jsx';
import PasswordInput from '../../../shared/components/ui/PasswordInput.jsx';
import Select from '../../../shared/components/ui/Select.jsx';
import Button, { buttonClasses } from '../../../shared/components/ui/Button.jsx';
import { TUNISIAN_CITIES } from '../../../shared/data/organisationOptions.js';
import {
  loginDeveloppeur,
  persistAuthSession,
  signupDeveloppeur,
} from '../api/authService.js';
import {
  createProfile,
  getDeveloperAccount,
  setCurrentProfileId,
} from '../../../services/profileService.js';
import { isEmail, passwordLabel, passwordScore } from '../../../shared/utils/validators.js';

const PROFESSIONAL_TITLES = [
  'Développeur Full Stack',
  'Développeur Front-End',
  'Développeur Back-End',
  'Développeur Web',
  'Développeur Mobile',
  'Développeur d’applications',
  'Développeur logiciel',
  'Développeur de jeux vidéo',
  'Développeur systèmes embarqués',
  'Développeur blockchain',
  'Développeur IA',
  'Développeur Data',
  'Ingénieur logiciel',
];

const initialForm = {
  prenom: '',
  nom: '',
  title: '',
  city: '',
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

function validateDeveloperSignup({ prenom, nom, title, email, password, confirmation, terms }) {
  const errors = {};
  const trimmedTitle = title.trim();

  if (!prenom.trim()) errors.prenom = 'Le prénom est obligatoire.';
  if (!nom.trim()) errors.nom = 'Le nom est obligatoire.';
  if (!trimmedTitle) errors.title = 'Le titre professionnel est obligatoire.';
  if (trimmedTitle.length > 100) errors.title = 'Le titre professionnel ne doit pas dépasser 100 caractères.';
  if (!isEmail(email)) errors.email = 'Saisissez une adresse e-mail valide.';
  if (password.length < 8) errors.password = 'Le mot de passe doit contenir au moins 8 caractères.';
  if (confirmation !== password) errors.confirmation = 'Les mots de passe ne correspondent pas.';
  if (!terms) errors.terms = 'Vous devez accepter les conditions pour continuer.';
  return errors;
}

export default function SignupDeveloppeur() {
  const navigate = useNavigate();
  const [form, setForm] = useState(initialForm);
  const [errors, setErrors] = useState({});
  const [serverError, setServerError] = useState('');
  const [autoLoginError, setAutoLoginError] = useState('');
  const [sessionReady, setSessionReady] = useState(false);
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
    const next = validateDeveloperSignup(form);
    setErrors(next);
    if (Object.keys(next).length > 0) return;

    setLoading(true);
    try {
      const title = form.title;
      await signupDeveloppeur({ ...form, title, city: form.city || null });
      try {
        const session = await loginDeveloppeur({ email: form.email, password: form.password });
        persistAuthSession(session, false);
        setSessionReady(true);

        const account = await getDeveloperAccount();
        let profileId = account.profileId;
        if (!profileId) {
          const profile = await createProfile({
            userId: account.id,
            title,
            city: form.city || null,
          });
          profileId = profile.id;
        }
        setCurrentProfileId(profileId);
        navigate('/developpeur/profil', { replace: true });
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
      mainClassName="signup-developer-background"
      cardClassName="signup-developer-card"
    >
      {accountCreated ? (
        <div className="py-6 text-center" role="status">
          <CheckCircle2 className="mx-auto h-14 w-14 text-green-600" aria-hidden="true" />
          <h1 className="mt-4 text-2xl font-extrabold">Compte créé</h1>
          <p className="mt-2 text-muted">
            {sessionReady
              ? 'Votre compte est connecté, mais la préparation du profil a échoué.'
              : 'Votre compte est prêt, mais la connexion automatique a échoué.'}
          </p>
          <p role="alert" className="mt-2 text-sm text-red-600">{autoLoginError}</p>
          <Link
            to={sessionReady ? '/developpeur/profil' : '/developpeur/connexion'}
            className={buttonClasses('primary', 'mt-6 w-full')}
          >
            {sessionReady ? 'Accéder à mon profil' : 'Se connecter'}
          </Link>
        </div>
      ) : (
        <>
          <h1 className="text-3xl font-extrabold tracking-tight">Créez votre profil développeur</h1>
          <p className="mt-2 text-muted">Gratuit, en quelques minutes.</p>

          <form onSubmit={handleSubmit} noValidate className="mt-8 space-y-5">
            {serverError && (
              <p
                role="alert"
                className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700"
              >
                {serverError}
              </p>
            )}

            <div className="grid gap-5 sm:grid-cols-2">
              <Input
                id="signup-prenom"
                label="Prénom"
                icon={User}
                autoComplete="given-name"
                value={form.prenom}
                onChange={update('prenom')}
                error={errors.prenom}
              />
              <Input
                id="signup-nom"
                label="Nom"
                icon={User}
                autoComplete="family-name"
                value={form.nom}
                onChange={update('nom')}
                error={errors.nom}
              />
            </div>

            <div className="grid gap-5 sm:grid-cols-2">
              <Select
                id="signup-title"
                label="Titre professionnel"
                icon={Briefcase}
                value={form.title}
                onChange={update('title')}
                error={errors.title}
                required
              >
                <option value="">Sélectionnez un titre</option>
                {PROFESSIONAL_TITLES.map((title) => (
                  <option key={title} value={title}>{title}</option>
                ))}
              </Select>
              <Select
                id="signup-city"
                label="Ville (facultatif)"
                icon={MapPin}
                value={form.city}
                onChange={update('city')}
              >
                <option value="">Sélectionnez une ville</option>
                {TUNISIAN_CITIES.map((city) => (
                  <option key={city} value={city}>{city}</option>
                ))}
              </Select>
            </div>

            <Input
              id="signup-email"
              label="Adresse e-mail"
              icon={Mail}
              type="email"
              autoComplete="email"
              placeholder="vous@exemple.com"
              value={form.email}
              onChange={update('email')}
              error={errors.email}
            />

            <div>
              <PasswordInput
                id="signup-password"
                autoComplete="new-password"
                placeholder="8 caractères minimum"
                value={form.password}
                onChange={update('password')}
                error={errors.password}
              />
              {form.password && (
                <div className="mt-2" aria-live="polite">
                  <div className="h-1.5 overflow-hidden rounded-full bg-gray-200">
                    <div
                      className={`h-full rounded-full transition-all ${strengthStyles[label].bar} ${strengthStyles[label].width}`}
                    />
                  </div>
                  <p className={`mt-1 text-xs font-semibold ${strengthStyles[label].text}`}>
                    Force du mot de passe : {label}
                  </p>
                </div>
              )}
            </div>

            <PasswordInput
              id="signup-confirmation"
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
                  aria-describedby={errors.terms ? 'signup-terms-error' : undefined}
                  className="mt-0.5 h-4 w-4 rounded border-line accent-brand"
                />
                <span>
                  J’accepte les{' '}
                  <a href="#" className="font-semibold text-brand hover:underline">
                    conditions d’utilisation
                  </a>{' '}
                  et la{' '}
                  <a href="#" className="font-semibold text-brand hover:underline">
                    politique de confidentialité
                  </a>
                  .
                </span>
              </label>
              {errors.terms && (
                <p id="signup-terms-error" role="alert" className="mt-1.5 text-sm text-red-600">
                  {errors.terms}
                </p>
              )}
            </div>

            <Button type="submit" loading={loading} className="w-full">
              {loading ? 'Création du compte…' : 'Créer mon compte'}
            </Button>
          </form>

          <p className="mt-8 text-center text-sm text-muted">
            Déjà inscrit ?{' '}
            <Link to="/developpeur/connexion" className="font-semibold text-brand hover:underline">
              Connectez-vous
            </Link>
          </p>
        </>
      )}
    </AuthLayout>
  );
}
