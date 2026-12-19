import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  AlertCircle,
  Briefcase,
  Building,
  CheckCircle2,
  Edit3,
  MapPin,
  Mail,
  RefreshCw,
  User,
  UserPlus,
  X,
} from 'lucide-react';
import Logo from '../../shared/components/layout/Logo.jsx';
import Card from '../../shared/components/ui/Card.jsx';
import Input from '../../shared/components/ui/Input.jsx';
import Button, { buttonClasses } from '../../shared/components/ui/Button.jsx';
import LogoutButton from '../../features/auth/components/LogoutButton.jsx';
import {
  getCurrentProfileId,
  getDeveloperAccount,
  getProfile,
  setCurrentProfileId,
  updateDeveloperAccount,
  updateProfile,
} from '../../services/profileService.js';
import { getLanguages } from '../../features/profile/profileApi.js';
import { getSkills } from '../../features/profile/profileApi.js';
import { getBio } from '../../features/profile/profileApi.js';
import {
  validateCity,
  validatePersonName,
  validateTitle,
} from '../../utils/profileValidators.js';
import LanguageSelector from '../../features/profile/LanguageSelector.jsx';
import SkillsInput from '../../features/profile/SkillsInput.jsx';
import BioEditor from '../../features/profile/BioEditor.jsx';
import DeveloperCareerCard from '../../components/profile/DeveloperCareerCard.jsx';

export default function ProfilDeveloppeur() {
  const [account, setAccount] = useState(null);
  const [profile, setProfile] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [statusMessage, setStatusMessage] = useState('');

  // Mode édition des informations générales
  const [editing, setEditing] = useState(false);
  const [editForm, setEditForm] = useState({ title: '', city: '' });
  const [editErrors, setEditErrors] = useState({});
  const [editTouched, setEditTouched] = useState({});
  const [saving, setSaving] = useState(false);
  const [editingPersonal, setEditingPersonal] = useState(false);
  const [personalForm, setPersonalForm] = useState({ prenom: '', nom: '' });
  const [personalErrors, setPersonalErrors] = useState({});
  const [personalTouched, setPersonalTouched] = useState({});
  const [savingPersonal, setSavingPersonal] = useState(false);

  // Données de complétion
  const [langCount, setLangCount] = useState(0);
  const [skillCount, setSkillCount] = useState(0);
  const [hasBio, setHasBio] = useState(false);

  const showStatus = (text) => {
    setStatusMessage(text);
    setTimeout(() => setStatusMessage(''), 4000);
  };

  const computeCompletion = useCallback((accountData, prof, langs, skills, bio) => {
    let score = 0;
    const total = 10;
    if (accountData?.prenom?.trim() && accountData?.nom?.trim()) score++;
    if (prof?.title) score++;
    if (prof?.city) score++;
    if (langs > 0) score++;
    if (skills > 0) score++;
    if (bio) score++;
    if (prof?.githubUrl) score++;
    if (prof?.linkedinUrl) score++;
    if (prof?.experienceYears !== null && prof?.experienceYears !== undefined) score++;
    if (prof?.hasCv) score++;
    return Math.round((score / total) * 100);
  }, []);

  const loadProfile = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const accountData = await getDeveloperAccount();
      const profileId = Object.prototype.hasOwnProperty.call(accountData, 'profileId')
        ? accountData.profileId
        : getCurrentProfileId();
      const data = profileId ? await getProfile(profileId) : null;
      const currentProfile = data?.userId === accountData.id ? data : null;
      if (profileId && currentProfile) {
        setCurrentProfileId(currentProfile.id);
      } else if (profileId) {
        setCurrentProfileId(null);
      }

      setAccount(accountData);
      setProfile(currentProfile);

      // Charger les données de complétion en parallèle
      if (currentProfile) {
        try {
          const [langs, sk, bio] = await Promise.all([
            getLanguages(currentProfile.id),
            getSkills(currentProfile.id),
            getBio(currentProfile.id),
          ]);
          setLangCount(langs.length);
          setSkillCount(sk.length);
          setHasBio(!!bio && bio.trim().length > 0);
        } catch {
          // Les cartes géreront leurs propres erreurs
        }
      }
    } catch (err) {
      setError(err.message || 'Impossible de joindre le serveur.');
    } finally {
      setLoading(false);
    }
  }, []);

  const refreshProfile = useCallback(async () => {
    const profileId = getCurrentProfileId();
    if (!profileId) return;
    try {
      setProfile(await getProfile(profileId));
    } catch (err) {
      setError(err.message || 'Impossible de récupérer le profil.');
    }
  }, []);

  useEffect(() => {
    loadProfile();
  }, [loadProfile]);

  // ─── Mode édition ────────────────────────────────────────────────────────

  const startEdit = () => {
    setEditForm({ title: profile.title || '', city: profile.city || '' });
    setEditErrors({});
    setEditTouched({});
    setEditing(true);
  };

  const cancelEdit = () => {
    setEditing(false);
    setEditErrors({});
    setEditTouched({});
  };

  const handleEditChange = (field) => (e) => {
    const value = e.target.value;
    setEditForm((prev) => ({ ...prev, [field]: value }));
    if (editTouched[field]) {
      const err = field === 'title' ? validateTitle(value) : validateCity(value);
      setEditErrors((prev) => ({ ...prev, [field]: err }));
    }
  };

  const handleEditBlur = (field) => () => {
    setEditTouched((prev) => ({ ...prev, [field]: true }));
    const val = editForm[field];
    const err = field === 'title' ? validateTitle(val) : validateCity(val);
    setEditErrors((prev) => ({ ...prev, [field]: err }));
  };

  const isEditFormValid =
    editForm.title.trim().length > 0 &&
    !validateTitle(editForm.title) &&
    !validateCity(editForm.city);

  const hasChanges =
    editForm.title.trim() !== (profile?.title || '') ||
    editForm.city.trim() !== (profile?.city || '');

  const handleSaveEdit = async () => {
    const tErr = validateTitle(editForm.title);
    const cErr = validateCity(editForm.city);
    setEditTouched({ title: true, city: true });
    setEditErrors({ title: tErr, city: cErr });
    if (tErr || cErr) return;

    setSaving(true);
    try {
      const updated = await updateProfile(profile.id, {
        title: editForm.title.trim(),
        city: editForm.city.trim() || null,
        githubUrl: profile.githubUrl,
        linkedinUrl: profile.linkedinUrl,
        experienceYears: profile.experienceYears,
      });
      setProfile(updated);
      setEditing(false);
      showStatus('Profil mis à jour.');
    } catch (err) {
      setEditErrors((prev) => ({ ...prev, server: err.message }));
    } finally {
      setSaving(false);
    }
  };

  const startPersonalEdit = () => {
    setPersonalForm({ prenom: account?.prenom || '', nom: account?.nom || '' });
    setPersonalErrors({});
    setPersonalTouched({});
    setEditingPersonal(true);
  };

  const handlePersonalChange = (field) => (event) => {
    const value = event.target.value;
    setPersonalForm((previous) => ({ ...previous, [field]: value }));
    if (personalTouched[field]) {
      const label = field === 'prenom' ? 'prénom' : 'nom';
      setPersonalErrors((previous) => ({
        ...previous,
        [field]: validatePersonName(value, label),
      }));
    }
  };

  const handlePersonalBlur = (field) => () => {
    setPersonalTouched((previous) => ({ ...previous, [field]: true }));
    const label = field === 'prenom' ? 'prénom' : 'nom';
    setPersonalErrors((previous) => ({
      ...previous,
      [field]: validatePersonName(personalForm[field], label),
    }));
  };

  const isPersonalFormValid =
    !validatePersonName(personalForm.prenom, 'prénom') &&
    !validatePersonName(personalForm.nom, 'nom');
  const hasPersonalChanges =
    personalForm.prenom.trim() !== (account?.prenom || '') ||
    personalForm.nom.trim() !== (account?.nom || '');

  const handleSavePersonal = async () => {
    const errors = {
      prenom: validatePersonName(personalForm.prenom, 'prénom'),
      nom: validatePersonName(personalForm.nom, 'nom'),
    };
    setPersonalTouched({ prenom: true, nom: true });
    setPersonalErrors(errors);
    if (errors.prenom || errors.nom) return;

    setSavingPersonal(true);
    try {
      const updated = await updateDeveloperAccount({
        prenom: personalForm.prenom.trim(),
        nom: personalForm.nom.trim(),
      });
      setAccount(updated);
      setEditingPersonal(false);
      showStatus('Informations personnelles mises à jour.');
    } catch (err) {
      setPersonalErrors((previous) => ({ ...previous, server: err.message }));
    } finally {
      setSavingPersonal(false);
    }
  };

  const completion = profile
    ? computeCompletion(account, profile, langCount, skillCount, hasBio)
    : 0;
  const displayName = [account?.prenom, account?.nom].filter(Boolean).join(' ');
  const initials = [account?.prenom, account?.nom]
    .filter(Boolean)
    .map((name) => name.charAt(0))
    .join('')
    .toUpperCase() || 'DV';

  return (
    <div className="min-h-screen bg-canvas text-ink">
      {/* En-tête sobre */}
      <header className="border-b border-line bg-white">
        <div className="mx-auto flex h-16 max-w-[1128px] items-center justify-between px-4 sm:px-6">
          <Link to="/" aria-label="Accueil DevOnDeck">
            <Logo />
          </Link>
          <nav className="flex items-center gap-3">
            <span className="text-sm font-semibold text-muted">Espace Développeur</span>
            <LogoutButton className={buttonClasses('outline', '!px-4 !py-2 !text-sm')} />
          </nav>
        </div>
      </header>

      {/* Contenu principal */}
      <main className="mx-auto max-w-[1128px] px-4 py-8 sm:px-6">
        {/* Message de succès global */}
        {statusMessage && (
          <div
            role="status"
            className="mb-6 flex items-center gap-3 rounded-xl border border-green-200 bg-green-50 p-4 text-sm font-medium text-green-800"
          >
            <CheckCircle2 className="h-5 w-5 flex-shrink-0 text-green-600" aria-hidden="true" />
            <span>{statusMessage}</span>
          </div>
        )}

        {/* Message d'erreur global */}
        {error && (
          <div
            role="alert"
            className="mb-6 flex items-center justify-between gap-3 rounded-xl border border-red-200 bg-red-50 p-4 text-sm font-medium text-red-800"
          >
            <div className="flex items-center gap-3">
              <AlertCircle className="h-5 w-5 flex-shrink-0 text-red-600" aria-hidden="true" />
              <span>{error}</span>
            </div>
            <button
              onClick={loadProfile}
              className="inline-flex items-center gap-1.5 text-xs font-semibold text-red-700 underline hover:text-red-900"
            >
              <RefreshCw className="h-3.5 w-3.5" aria-hidden="true" />
              Réessayer
            </button>
          </div>
        )}

        {!loading && account && (
          <Card className="mb-6 p-6">
            <div className="flex items-center justify-between border-b border-line pb-4">
              <div>
                <h3 className="text-base font-semibold text-ink">Informations personnelles</h3>
                <p className="text-sm text-muted">Votre identité et votre adresse de compte</p>
              </div>
              {!editingPersonal && (
                <Button
                  type="button"
                  variant="ghost"
                  onClick={startPersonalEdit}
                  className="text-sm"
                >
                  <Edit3 className="h-4 w-4" aria-hidden="true" />
                  Modifier
                </Button>
              )}
            </div>

            {personalErrors.server && (
              <div
                role="alert"
                className="mt-4 flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-sm text-red-800"
              >
                <AlertCircle className="h-4 w-4 flex-shrink-0 text-red-600" aria-hidden="true" />
                <span>{personalErrors.server}</span>
              </div>
            )}

            {!editingPersonal ? (
              <dl className="mt-4 grid grid-cols-1 gap-4 sm:grid-cols-3">
                <div>
                  <dt className="text-xs font-semibold text-muted">Prénom</dt>
                  <dd className="mt-1 text-sm font-medium text-ink">{account.prenom}</dd>
                </div>
                <div>
                  <dt className="text-xs font-semibold text-muted">Nom</dt>
                  <dd className="mt-1 text-sm font-medium text-ink">{account.nom}</dd>
                </div>
                <div>
                  <dt className="text-xs font-semibold text-muted">E-mail</dt>
                  <dd className="mt-1 flex items-center gap-1.5 break-all text-sm font-medium text-ink">
                    <Mail className="h-4 w-4 flex-shrink-0 text-muted" aria-hidden="true" />
                    {account.email}
                  </dd>
                </div>
              </dl>
            ) : (
              <div className="mt-4 space-y-4">
                <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                  <Input
                    id="edit-first-name"
                    label="Prénom"
                    icon={User}
                    value={personalForm.prenom}
                    onChange={handlePersonalChange('prenom')}
                    onBlur={handlePersonalBlur('prenom')}
                    error={personalTouched.prenom ? personalErrors.prenom : ''}
                    maxLength={100}
                    autoComplete="given-name"
                    required
                  />
                  <Input
                    id="edit-last-name"
                    label="Nom"
                    icon={User}
                    value={personalForm.nom}
                    onChange={handlePersonalChange('nom')}
                    onBlur={handlePersonalBlur('nom')}
                    error={personalTouched.nom ? personalErrors.nom : ''}
                    maxLength={100}
                    autoComplete="family-name"
                    required
                  />
                </div>
                <p className="text-sm text-muted">
                  E-mail du compte : <span className="font-medium text-ink">{account.email}</span>
                </p>
                <div className="flex items-center justify-end gap-3 border-t border-line pt-4">
                  <Button
                    type="button"
                    variant="ghost"
                    onClick={() => setEditingPersonal(false)}
                    className="text-sm"
                  >
                    <X className="h-4 w-4" aria-hidden="true" />
                    Annuler
                  </Button>
                  <Button
                    type="button"
                    variant="primary"
                    loading={savingPersonal}
                    disabled={!isPersonalFormValid || !hasPersonalChanges || savingPersonal}
                    onClick={handleSavePersonal}
                    className="text-sm"
                  >
                    Enregistrer
                  </Button>
                </div>
              </div>
            )}
          </Card>
        )}

        {/* ── Squelette de chargement ─────────────────────────────────────── */}
        {loading && (
          <div className="space-y-6" aria-busy="true" aria-label="Chargement du profil">
            <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
              <div className="lg:col-span-4">
                <Card className="p-6">
                  <div className="flex flex-col items-center gap-4 text-center">
                    <div className="h-20 w-20 animate-pulse rounded-full bg-line" />
                    <div className="h-5 w-36 animate-pulse rounded bg-line" />
                    <div className="h-4 w-24 animate-pulse rounded bg-line" />
                    <div className="mt-4 h-2 w-full animate-pulse rounded-full bg-line" />
                  </div>
                </Card>
              </div>
              <div className="space-y-6 lg:col-span-8">
                <Card className="h-48 animate-pulse bg-white p-6" />
                <Card className="h-36 animate-pulse bg-white p-6" />
                <Card className="h-36 animate-pulse bg-white p-6" />
                <Card className="h-36 animate-pulse bg-white p-6" />
              </div>
            </div>
          </div>
        )}

        {/* ── Aucun profil ────────────────────────────────────────────────── */}
        {!loading && !error && !profile && (
          <div className="mx-auto max-w-xl py-12">
            <Card className="p-8 text-center sm:p-10">
              <div className="mx-auto mb-4 flex h-16 w-16 items-center justify-center rounded-full bg-brand-soft text-brand">
                <User className="h-8 w-8" aria-hidden="true" />
              </div>
              <h1 className="text-xl font-bold text-ink sm:text-2xl">
                Vous n'avez pas encore de profil
              </h1>
              <p className="mt-2 text-sm text-muted sm:text-base">
                Créez votre profil développeur pour valoriser vos compétences, présenter
                vos projets et devenir visible auprès des organisations qui recrutent.
              </p>
              <div className="mt-6 flex justify-center">
                <Link
                  to="/developpeur/profil/creation"
                  className={buttonClasses('primary', 'inline-flex items-center gap-2')}
                >
                  <UserPlus className="h-5 w-5" aria-hidden="true" />
                  Créer mon profil
                </Link>
              </div>
            </Card>
          </div>
        )}

        {/* ── Profil existant ─────────────────────────────────────────────── */}
        {!loading && profile && (
          <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
            {/* ─── Colonne gauche : Carte d'identité ─────────────────────── */}
            <aside className="lg:col-span-4">
              <Card className="sticky top-6 p-6">
                <div className="flex flex-col items-center text-center">
                  <div className="flex h-20 w-20 items-center justify-center rounded-full bg-brand-soft text-xl font-bold text-brand">
                      {initials}
                  </div>
                    <h2 className="mt-4 text-lg font-bold text-ink">{displayName || profile.title}</h2>
                    <p className="mt-1 text-sm text-muted">{profile.title}</p>
                  {profile.city && (
                    <p className="mt-1 flex items-center gap-1 text-sm text-muted">
                      <MapPin className="h-4 w-4" aria-hidden="true" />
                      {profile.city}
                    </p>
                  )}
                </div>

                {/* Barre de complétion */}
                <div className="mt-6 border-t border-line pt-4">
                  <div className="flex items-center justify-between text-xs font-semibold text-muted">
                    <span>Complétion du profil</span>
                    <span>{completion} %</span>
                  </div>
                  <div className="mt-2 h-2 w-full overflow-hidden rounded-full bg-gray-200">
                    <div
                      className="h-full rounded-full bg-brand transition-all duration-300"
                      style={{ width: `${completion}%` }}
                    />
                  </div>
                </div>
                <a
                  href={`#skill-name-${profile.id}`}
                  className={buttonClasses('primary', 'mt-5 w-full')}
                >
                  Ajouter des compétences
                </a>
              </Card>
            </aside>

            {/* ─── Colonne droite : Sections ──────────────────────────────── */}
            <div className="space-y-6 lg:col-span-8">
              {/* ── Carte Informations générales ──────────────────────────── */}
              <Card className="p-6">
                <div className="flex items-center justify-between border-b border-line pb-4">
                  <div>
                    <h3 className="text-base font-semibold text-ink">Informations générales</h3>
                    <p className="text-sm text-muted">Votre intitulé de poste et votre localisation</p>
                  </div>
                  {!editing && (
                    <Button
                      type="button"
                      variant="ghost"
                      onClick={startEdit}
                      className="text-sm"
                    >
                      <Edit3 className="h-4 w-4" aria-hidden="true" />
                      Modifier
                    </Button>
                  )}
                </div>

                {/* Erreur serveur d'édition */}
                {editErrors.server && (
                  <div
                    role="alert"
                    className="mt-4 flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-sm text-red-800"
                  >
                    <AlertCircle className="h-4 w-4 flex-shrink-0 text-red-600" aria-hidden="true" />
                    <span>{editErrors.server}</span>
                  </div>
                )}

                {!editing ? (
                  /* Mode lecture */
                  <dl className="mt-4 grid grid-cols-1 gap-4 sm:grid-cols-2">
                    <div>
                      <dt className="text-xs font-semibold text-muted">Titre professionnel</dt>
                      <dd className="mt-1 text-sm font-medium text-ink">{profile.title}</dd>
                    </div>
                    <div>
                      <dt className="text-xs font-semibold text-muted">Ville</dt>
                      <dd className="mt-1 text-sm font-medium text-ink">
                        {profile.city || (
                          <span className="text-muted italic">Non renseignée</span>
                        )}
                      </dd>
                    </div>
                  </dl>
                ) : (
                  /* Mode édition */
                  <div className="mt-4 space-y-4">
                    <Input
                      id="edit-title"
                      label={
                        <span>
                          Titre professionnel{' '}
                          <span className="text-red-600" aria-hidden="true">*</span>
                        </span>
                      }
                      icon={Briefcase}
                      placeholder="Ex. Développeur Fullstack React / Spring Boot"
                      value={editForm.title}
                      onChange={handleEditChange('title')}
                      onBlur={handleEditBlur('title')}
                      error={editTouched.title ? editErrors.title : ''}
                      maxLength={100}
                      required
                    />
                    <Input
                      id="edit-city"
                      label="Ville (facultatif)"
                      icon={Building}
                      placeholder="Ex. Paris, Lyon, Télétravail"
                      value={editForm.city}
                      onChange={handleEditChange('city')}
                      onBlur={handleEditBlur('city')}
                      error={editTouched.city ? editErrors.city : ''}
                      maxLength={100}
                    />

                    <div className="flex items-center justify-end gap-3 border-t border-line pt-4">
                      <Button
                        type="button"
                        variant="ghost"
                        onClick={cancelEdit}
                        className="text-sm"
                      >
                        <X className="h-4 w-4" aria-hidden="true" />
                        Annuler
                      </Button>
                      <Button
                        type="button"
                        variant="primary"
                        loading={saving}
                        disabled={!isEditFormValid || !hasChanges || saving}
                        onClick={handleSaveEdit}
                        className="text-sm"
                      >
                        Enregistrer
                      </Button>
                    </div>
                  </div>
                )}
              </Card>

              {/* ── Carte Langages ────────────────────────────────────────── */}
              <LanguageSelector profileId={profile.id} />

              {/* ── Carte Compétences ─────────────────────────────────────── */}
              <SkillsInput profileId={profile.id} />

              {/* ── Carte Biographie ──────────────────────────────────────── */}
              <BioEditor profileId={profile.id} />

              <DeveloperCareerCard profile={profile} onProfileUpdated={refreshProfile} />
            </div>
          </div>
        )}
      </main>
    </div>
  );
}
