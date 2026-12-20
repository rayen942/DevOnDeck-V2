import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  AlertCircle,
  Briefcase,
  Building,
  CheckCircle2,
  Edit3,
  MapPin,
  RefreshCw,
  User,
  UserPlus,
  X,
} from 'lucide-react';
import Logo from '../../shared/components/layout/Logo.jsx';
import Card from '../../shared/components/ui/Card.jsx';
import Input from '../../shared/components/ui/Input.jsx';
import Button, { buttonClasses } from '../../shared/components/ui/Button.jsx';
import {
  getCurrentProfileId,
  getProfile,
  updateProfile,
} from '../../services/profileService.js';

import { getLanguages, getSkills, getBio } from '../../features/profile/profileApi.js';

import { validateTitle, validateCity } from '../../utils/profileValidators.js';

import LanguageSelector from '../../features/profile/LanguageSelector.jsx';
import SkillsInput from '../../features/profile/SkillsInput.jsx';
import BioEditor from '../../features/profile/BioEditor.jsx';
import DeveloperCareerCard from '../../components/profile/DeveloperCareerCard.jsx';
// Affiche le profil existant et permet de modifier ses informations générales.
export default function ProfilDeveloppeur() {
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

  // Données de complétion
  const [langCount, setLangCount] = useState(0);
  const [skillCount, setSkillCount] = useState(0);
  const [hasBio, setHasBio] = useState(false);

  const showStatus = (text) => {
    setStatusMessage(text);
    setTimeout(() => setStatusMessage(''), 4000);
  };

  const computeCompletion = useCallback((prof, langs, skills, bio) => {
    let score = 0;
    const total = 4;
    if (prof?.title) score++;
    if (langs > 0) score++;
    if (skills > 0) score++;
    if (bio) score++;
    return Math.round((score / total) * 100);
  }, []);

  // Récupère le profil associé à l'identifiant conservé dans le navigateur.
  const loadProfile = useCallback(async () => {
    const profileId = getCurrentProfileId();
    if (!profileId) {
      setLoading(false);
      setProfile(null);
      return;
    }

    setLoading(true);
    setError('');
    try {
      const data = await getProfile(profileId);
      setProfile(data);

      // Charger les données de complétion en parallèle
      try {
        const [langs, sk, bio] = await Promise.all([
          getLanguages(profileId),
          getSkills(profileId),
          getBio(profileId),
        ]);
        setLangCount(langs.length);
        setSkillCount(sk.length);
        setHasBio(!!bio && bio.trim().length > 0);
      } catch {
        // Les cartes géreront leurs propres erreurs
      }
    } catch (err) {
      setError(err.message || 'Impossible de joindre le serveur.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadProfile();
  }, [loadProfile]);

  // ─── Mode édition ────────────────────────────────────────────────────────

  // Copie les valeurs actuelles dans le formulaire avant d'activer l'édition.
  const startEdit = () => {
    setEditForm({ title: profile.title || '', city: profile.city || '' });
    setEditErrors({});
    setEditTouched({});
    setEditing(true);
  };

  // Ferme le formulaire de modification et efface les erreurs affichées.
  const cancelEdit = () => {
    setEditing(false);
    setEditErrors({});
    setEditTouched({});
  };

  // Met à jour la valeur du champ et revalide les champs déjà visités.
  const handleEditChange = (field) => (e) => {
    const value = e.target.value;
    setEditForm((prev) => ({ ...prev, [field]: value }));
    if (editTouched[field]) {
      const err = field === 'title' ? validateTitle(value) : validateCity(value);
      setEditErrors((prev) => ({ ...prev, [field]: err }));
    }
  };

  // Vérifie un champ lorsque l'utilisateur le quitte.
  const handleEditBlur = (field) => () => {
    setEditTouched((prev) => ({ ...prev, [field]: true }));
    const val = editForm[field];
    const err = field === 'title' ? validateTitle(val) : validateCity(val);
    setEditErrors((prev) => ({ ...prev, [field]: err }));
  };

  // Autorise l'enregistrement seulement si les valeurs sont valides et ont changé.
  const isEditFormValid =
    editForm.title.trim().length > 0 &&
    !validateTitle(editForm.title) &&
    !validateCity(editForm.city);

  const hasChanges =
    editForm.title.trim() !== (profile?.title || '') ||
    editForm.city.trim() !== (profile?.city || '');

  // Valide les nouvelles valeurs, les enregistre via l'API et actualise l'affichage.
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

  const completion = profile
    ? computeCompletion(profile, langCount, skillCount, hasBio)
    : 0;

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
                    {profile.title ? profile.title.substring(0, 2).toUpperCase() : 'DV'}
                  </div>
                  <h2 className="mt-4 text-lg font-bold text-ink">{profile.title}</h2>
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

<DeveloperCareerCard
  profile={profile}
  onProfileUpdated={loadProfile}
/>
            </div>
          </div>
        )}
      </main>
    </div>
  );
}
