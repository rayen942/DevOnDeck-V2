import { useState } from 'react';
import { Link } from 'react-router-dom';
import { CheckCircle2, Mail } from 'lucide-react';
import AuthLayout from '../../../shared/components/layout/AuthLayout.jsx';
import Input from '../../../shared/components/ui/Input.jsx';
import PasswordInput from '../../../shared/components/ui/PasswordInput.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import { loginDeveloppeur, persistAuthSession } from '../api/authService.js';
import { isEmail } from '../../../shared/utils/validators.js';

function validateDeveloperLogin({ email, password }) {
  const errors = {};
  if (!isEmail(email)) errors.email = 'Saisissez une adresse e-mail valide.';
  if (!password) errors.password = 'Le mot de passe est obligatoire.';
  return errors;
}

export default function LoginDeveloppeur() {
  const [form, setForm] = useState({ email: '', password: '', remember: false });
  const [errors, setErrors] = useState({});
  const [serverError, setServerError] = useState('');
  const [loading, setLoading] = useState(false);
  const [success, setSuccess] = useState(false);

  const update = (field) => (e) => {
    const value = e.target.type === 'checkbox' ? e.target.checked : e.target.value;
    setForm((current) => ({ ...current, [field]: value }));
    setErrors((current) => {
      const next = { ...current };
      delete next[field];
      return next;
    });
    setServerError('');
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setServerError('');
    const next = validateDeveloperLogin(form);
    setErrors(next);
    if (Object.keys(next).length > 0) return;

    setLoading(true);
    try {
      const result = await loginDeveloppeur(form);
      persistAuthSession(result, form.remember);
      setSuccess(true);
    } catch (err) {
      setServerError(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <AuthLayout>
      {success ? (
        <div className="py-6 text-center" role="status">
          <CheckCircle2 className="mx-auto h-14 w-14 text-green-600" aria-hidden="true" />
          <h1 className="mt-4 text-2xl font-extrabold">Connexion réussie</h1>
          <p className="mt-2 text-muted">
            Bienvenue dans votre espace développeur.
          </p>
          <div className="mt-6">
            <Link
              to="/developpeur/profil"
              className="inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-full bg-brand px-6 py-3 text-base font-semibold text-white transition hover:bg-brand-dark"
            >
              Accéder à mon profil
            </Link>
          </div>
        </div>
      ) : (
        <>
          <h1 className="text-3xl font-extrabold tracking-tight">Content de vous revoir</h1>
          <p className="mt-2 text-muted">Connectez-vous à votre espace développeur.</p>

          <form onSubmit={handleSubmit} noValidate className="mt-8 space-y-5">
            {serverError && (
              <p
                role="alert"
                className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700"
              >
                {serverError}
              </p>
            )}

            <Input
              id="login-email"
              label="Adresse e-mail"
              icon={Mail}
              type="email"
              autoComplete="email"
              placeholder="vous@exemple.com"
              value={form.email}
              onChange={update('email')}
              error={errors.email}
            />

            <PasswordInput
              id="login-password"
              autoComplete="current-password"
              placeholder="Votre mot de passe"
              value={form.password}
              onChange={update('password')}
              error={errors.password}
            />

            <div className="flex items-center justify-between text-sm">
              <label className="flex cursor-pointer items-center gap-2 text-ink">
                <input
                  type="checkbox"
                  checked={form.remember}
                  onChange={update('remember')}
                  className="h-4 w-4 rounded border-line accent-brand"
                />
                Se souvenir de moi
              </label>
              <a href="#" className="font-semibold text-brand hover:underline">
                Mot de passe oublié ?
              </a>
            </div>

            <Button type="submit" loading={loading} className="w-full">
              {loading ? 'Connexion…' : 'Se connecter'}
            </Button>
          </form>

          <p className="mt-8 text-center text-sm text-muted">
            Pas encore de compte ?{' '}
            <Link to="/developpeur/inscription" className="font-semibold text-brand hover:underline">
              Inscrivez-vous
            </Link>
          </p>
        </>
      )}
    </AuthLayout>
  );
}
