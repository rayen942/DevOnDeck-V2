import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { AlertCircle, ArrowLeft, Briefcase, Building, Sparkles } from 'lucide-react';
import Logo from '../../shared/components/layout/Logo.jsx';
import Card from '../../shared/components/ui/Card.jsx';
import Input from '../../shared/components/ui/Input.jsx';
import Button, { buttonClasses } from '../../shared/components/ui/Button.jsx';
import LogoutButton from '../../features/auth/components/LogoutButton.jsx';
import { createProfile, setCurrentProfileId } from '../../services/profileService.js';
import { validateCity, validateTitle } from '../../utils/profileValidators.js';
import { getAuthSession } from '../../features/auth/api/authSession.js';

export default function ProfilCreation() {
  const navigate = useNavigate();
  const [form, setForm] = useState({ title: '', city: '' });
  const [errors, setErrors] = useState({});
  const [touched, setTouched] = useState({});
  const [serverError, setServerError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleChange = (field) => (e) => {
    const value = e.target.value;
    setForm((prev) => ({ ...prev, [field]: value }));
    if (touched[field]) {
      const err = field === 'title' ? validateTitle(value) : validateCity(value);
      setErrors((prev) => ({ ...prev, [field]: err }));
    }
  };

  const handleBlur = (field) => () => {
    setTouched((prev) => ({ ...prev, [field]: true }));
    const err = field === 'title' ? validateTitle(form.title) : validateCity(form.city);
    setErrors((prev) => ({ ...prev, [field]: err }));
  };

  const titleError = touched.title ? validateTitle(form.title) : errors.title;
  const isFormValid = form.title.trim().length > 0 && !validateTitle(form.title) && !validateCity(form.city);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setServerError('');

    const tErr = validateTitle(form.title);
    const cErr = validateCity(form.city);
    setTouched({ title: true, city: true });
    setErrors({ title: tErr, city: cErr });

    if (tErr || cErr) return;

    setLoading(true);
    try {
      const session = getAuthSession();
      if (!session?.userId) {
        throw new Error('Votre session développeur est invalide. Reconnectez-vous.');
      }
      const created = await createProfile({
        userId: session.userId,
        title: form.title.trim(),
        city: form.city.trim() || null,
      });

      if (created?.id) {
        setCurrentProfileId(created.id);
      }
      navigate('/developpeur/profil');
    } catch (err) {
      setServerError(err.message || 'Impossible de créer le profil.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-canvas text-ink">
      {/* En-tête sobre */}
      <header className="border-b border-line bg-white">
        <div className="mx-auto flex h-16 max-w-[1128px] items-center justify-between px-4 sm:px-6">
          <Link to="/" aria-label="Accueil DevOnDeck">
            <Logo />
          </Link>
          <div className="flex items-center gap-2">
            <Link
              to="/developpeur/profil"
              className="inline-flex items-center gap-1.5 text-sm font-semibold text-muted hover:text-ink"
            >
              <ArrowLeft className="h-4 w-4" aria-hidden="true" />
              Retour au profil
            </Link>
            <LogoutButton className={buttonClasses('outline', '!px-4 !py-2 !text-sm')} />
          </div>
        </div>
      </header>

      {/* Conteneur principal */}
      <main className="mx-auto max-w-xl px-4 py-10 sm:px-6">
        <Card className="p-6 sm:p-8">
          <div className="mb-6 flex items-center gap-3 border-b border-line pb-4">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-brand-soft text-brand">
              <Sparkles className="h-5 w-5" aria-hidden="true" />
            </div>
            <div>
              <h1 className="text-xl font-bold text-ink">Créer votre profil développeur</h1>
              <p className="text-sm text-muted">
                Renseignez vos informations de base pour démarrer votre profil.
              </p>
            </div>
          </div>

          {serverError && (
            <div
              role="alert"
              className="mb-6 flex items-center gap-3 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-800"
            >
              <AlertCircle className="h-5 w-5 flex-shrink-0 text-red-600" aria-hidden="true" />
              <span>{serverError}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} noValidate className="space-y-5">
            <div>
              <Input
                id="profile-title"
                label={
                  <span>
                    Titre professionnel <span className="text-red-600" aria-hidden="true">*</span>
                  </span>
                }
                icon={Briefcase}
                placeholder="Ex. Développeur Fullstack React / Spring Boot"
                value={form.title}
                onChange={handleChange('title')}
                onBlur={handleBlur('title')}
                error={titleError}
                maxLength={100}
                required
              />
              <p className="mt-1 text-right text-xs text-muted">
                {form.title.length}/100 caractères
              </p>
            </div>

            <div>
              <Input
                id="profile-city"
                label="Ville (facultatif)"
                icon={Building}
                placeholder="Ex. Paris, Lyon, Télétravail"
                value={form.city}
                onChange={handleChange('city')}
                onBlur={handleBlur('city')}
                error={touched.city ? errors.city : ''}
                maxLength={100}
              />
              <p className="mt-1 text-right text-xs text-muted">
                {form.city.length}/100 caractères
              </p>
            </div>

            <div className="flex items-center justify-end gap-3 pt-4 border-t border-line">
              <Link
                to="/developpeur/profil"
                className="rounded-full px-5 py-2.5 text-sm font-semibold text-ink hover:bg-black/5"
              >
                Annuler
              </Link>
              <Button
                type="submit"
                variant="primary"
                loading={loading}
                disabled={!isFormValid || loading}
                className="px-6 py-2.5 text-sm"
              >
                Créer mon profil
              </Button>
            </div>
          </form>
        </Card>
      </main>
    </div>
  );
}
