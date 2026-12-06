import { useCallback, useEffect, useRef, useState } from 'react';
import { Briefcase, Loader2, MapPin, Plus, Save, Tag, Trash2, X } from 'lucide-react';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import Card from '../../../shared/components/ui/Card.jsx';
import Input from '../../../shared/components/ui/Input.jsx';
import Select from '../../../shared/components/ui/Select.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import { TUNISIAN_CITIES } from '../../../shared/data/organisationOptions.js';
import OrganisationProfileCard from '../components/OrganisationProfileCard.jsx';
import {
  SessionExpiredError,
  createOffre,
  deleteOffre,
  listOffres,
  updateOffre,
} from '../api/offresService.js';
import {
  persistRefreshedAuthSession,
  refreshAuthSession,
} from '../../auth/api/authService.js';

const MAX_TITLE = 160;
const MAX_DESCRIPTION = 5000;
const MAX_SKILLS = 30;
const MAX_SKILL_LENGTH = 50;
const emptyForm = { title: '', description: '', secteur: '', ville: '' };
const SKILL_SUGGESTIONS = [
  'Java',
  'Spring Boot',
  'C#',
  '.NET',
  'Python',
  'Django',
  'JavaScript',
  'TypeScript',
  'React',
  'Angular',
  'Vue.js',
  'Node.js',
  'PHP',
  'Laravel',
  'HTML',
  'CSS',
  'SQL',
  'PostgreSQL',
  'MySQL',
  'MongoDB',
  'Docker',
  'Kubernetes',
  'Git',
  'AWS',
  'Azure',
  'Figma',
];

const formatDate = (iso) =>
  new Date(iso).toLocaleDateString('fr-FR', { day: 'numeric', month: 'long', year: 'numeric' });

export default function OffresOrganisation() {
  const handleError = useCallback((error, setMessage) => {
    if (error instanceof SessionExpiredError) {
      setMessage(`${error.message} L’espace reste ouvert; les modifications déjà confirmées sont conservées.`);
      return;
    }
    setMessage(error.message);
  }, []);

  // Liste (US-13)
  const [offres, setOffres] = useState([]);
  const [loadingList, setLoadingList] = useState(true);
  const [listError, setListError] = useState('');

  // Publication (US-12)
  const formCardRef = useRef(null);
  const [form, setForm] = useState(emptyForm);
  const [editingOfferId, setEditingOfferId] = useState(null);
  const [skills, setSkills] = useState([]);
  const [skillDraft, setSkillDraft] = useState('');
  const [skillsFocused, setSkillsFocused] = useState(false);
  const [activeSkillSuggestion, setActiveSkillSuggestion] = useState(-1);
  const [errors, setErrors] = useState({});
  const [serverError, setServerError] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [notice, setNotice] = useState('');
  const [organisationName, setOrganisationName] = useState('');
  const availableSkillSuggestions = SKILL_SUGGESTIONS.filter(
    (suggestion) => !skills.some((skill) => skill.toLowerCase() === suggestion.toLowerCase())
  );
  const visibleSkillSuggestions = availableSkillSuggestions.filter(
    (suggestion) => suggestion.toLowerCase().includes(skillDraft.trim().toLowerCase())
  );
  const showSkillSuggestions =
    skillsFocused && (visibleSkillSuggestions.length > 0 || skillDraft.trim().length > 0);

  // Suppression (US-14)
  const [pendingDeleteId, setPendingDeleteId] = useState(null);
  const [deletingId, setDeletingId] = useState(null);

  const loadOffres = useCallback(async (signal) => {
    setLoadingList(true);
    setListError('');
    try {
      const loadedOffers = await listOffres({ signal });
      if (!signal?.aborted) setOffres(loadedOffers);
    } catch (error) {
      if (signal?.aborted) return;
      handleError(error, setListError);
    } finally {
      if (!signal?.aborted) setLoadingList(false);
    }
  }, [handleError]);

  useEffect(() => {
    const controller = new AbortController();
    loadOffres(controller.signal);
    return () => controller.abort();
  }, [loadOffres]);

  const update = (field) => (e) => setForm((current) => ({ ...current, [field]: e.target.value }));

  const resetOfferForm = () => {
    setEditingOfferId(null);
    setForm(emptyForm);
    setSkills([]);
    setSkillDraft('');
    setSkillsFocused(false);
    setActiveSkillSuggestion(-1);
    setErrors({});
    setServerError('');
  };

  const handleEdit = (offer) => {
    setEditingOfferId(offer.id);
    setForm({
      title: offer.title,
      description: offer.description,
      secteur: offer.secteur || '',
      ville: offer.ville || '',
    });
    setSkills(offer.skills);
    setSkillDraft('');
    setSkillsFocused(false);
    setActiveSkillSuggestion(-1);
    setErrors({});
    setServerError('');
    setNotice('');
    setPendingDeleteId(null);
    formCardRef.current?.scrollIntoView({ block: 'start' });
  };

  /** Ajoute la compétence saisie ; renvoie la nouvelle liste (ou null si la saisie est refusée). */
  const addSkill = (raw, current = skills) => {
    const value = raw.trim();
    if (!value) return current;
    if (value.length > MAX_SKILL_LENGTH) {
      setErrors((e) => ({ ...e, skills: `Une compétence ne doit pas dépasser ${MAX_SKILL_LENGTH} caractères.` }));
      return null;
    }
    if (current.length >= MAX_SKILLS) {
      setErrors((e) => ({ ...e, skills: `Vous pouvez indiquer ${MAX_SKILLS} compétences au maximum.` }));
      return null;
    }
    setErrors((e) => ({ ...e, skills: undefined }));
    if (current.some((s) => s.toLowerCase() === value.toLowerCase())) return current;
    const next = [...current, value];
    setSkills(next);
    return next;
  };

  const selectSkillSuggestion = (skill) => {
    if (addSkill(skill) !== null) {
      setSkillDraft('');
      setActiveSkillSuggestion(-1);
      setSkillsFocused(true);
    }
  };

  const handleSkillKeyDown = (e) => {
    if (e.key === 'ArrowDown' && visibleSkillSuggestions.length > 0) {
      e.preventDefault();
      setActiveSkillSuggestion((current) =>
        current < 0 ? 0 : (current + 1) % visibleSkillSuggestions.length
      );
      return;
    }
    if (e.key === 'ArrowUp' && visibleSkillSuggestions.length > 0) {
      e.preventDefault();
      setActiveSkillSuggestion((current) =>
        current <= 0 ? visibleSkillSuggestions.length - 1 : current - 1
      );
      return;
    }
    if (
      e.key === 'Enter' &&
      showSkillSuggestions &&
      activeSkillSuggestion >= 0 &&
      visibleSkillSuggestions[activeSkillSuggestion]
    ) {
      e.preventDefault();
      selectSkillSuggestion(visibleSkillSuggestions[activeSkillSuggestion]);
      return;
    }
    if (e.key === 'Escape' && showSkillSuggestions) {
      e.preventDefault();
      setSkillsFocused(false);
      setActiveSkillSuggestion(-1);
      return;
    }
    if (e.key === 'Enter' || e.key === ',') {
      e.preventDefault();
      if (addSkill(skillDraft) !== null) {
        setSkillDraft('');
        setActiveSkillSuggestion(-1);
      }
    } else if (e.key === 'Backspace' && !skillDraft && skills.length > 0) {
      setSkills(skills.slice(0, -1));
    }
  };

  const removeSkill = (skill) => setSkills((current) => current.filter((s) => s !== skill));

  const validate = (finalSkills) => {
    const next = {};
    if (!form.title.trim()) next.title = 'Le titre est obligatoire.';
    else if (form.title.trim().length > MAX_TITLE) next.title = `Le titre ne doit pas dépasser ${MAX_TITLE} caractères.`;
    if (!form.description.trim()) next.description = 'La description est obligatoire.';
    else if (form.description.trim().length > MAX_DESCRIPTION) {
      next.description = `La description ne doit pas dépasser ${MAX_DESCRIPTION} caractères.`;
    }
    if (finalSkills.length === 0) next.skills = 'Indiquez au moins une compétence recherchée.';
    return next;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setServerError('');
    setNotice('');

    // Une compétence saisie mais pas encore validée par Entrée est prise en compte.
    const finalSkills = addSkill(skillDraft);
    if (finalSkills === null) return;

    const next = validate(finalSkills);
    setErrors(next);
    if (Object.keys(next).length > 0) return;

    setSubmitting(true);
    try {
      const isEditing = editingOfferId !== null;
      const savedOffer = !isEditing
        ? await createOffre({ ...form, skills: finalSkills })
        : await updateOffre(editingOfferId, { ...form, skills: finalSkills });
      let sessionRefreshError = null;
      if (!isEditing) {
        setOffres((current) => [savedOffer, ...current]);
        setNotice('Votre offre a été publiée.');
      } else {
        setOffres((current) =>
          current.map((offer) => (offer.id === editingOfferId ? savedOffer : offer))
        );
        try {
          persistRefreshedAuthSession(await refreshAuthSession());
        } catch (error) {
          sessionRefreshError = error;
        }
        setNotice('Votre offre a été modifiée.');
      }
      resetOfferForm();
      if (sessionRefreshError) {
        setServerError(
          `L’offre a été enregistrée, mais la session n’a pas pu être renouvelée : ${sessionRefreshError.message}`
        );
      }
    } catch (error) {
      handleError(error, setServerError);
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async (id) => {
    setDeletingId(id);
    setListError('');
    setNotice('');
    try {
      await deleteOffre(id);
      setOffres((current) => current.filter((o) => o.id !== id));
      setPendingDeleteId(null);
      if (editingOfferId === id) resetOfferForm();
      setNotice('L’offre a été supprimée.');
    } catch (error) {
      handleError(error, setListError);
    } finally {
      setDeletingId(null);
    }
  };

  return (
    <div className="flex min-h-screen flex-col">
      <Header />

      <main className="flex-1">
        <div className="mx-auto max-w-[1128px] px-4 py-10">
          <div className="mb-8 flex items-center gap-4">
            <span className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-soft text-brand">
              <Briefcase className="h-6 w-6" aria-hidden="true" />
            </span>
            <div>
              <h1 className="break-words text-3xl font-extrabold tracking-tight">
                {organisationName || 'Mes offres de postes'}
              </h1>
              <p className="text-muted">
                {organisationName ? 'Espace organisation · Mes offres de postes' : 'Publiez vos offres et suivez vos recrutements.'}
              </p>
            </div>
          </div>

          {notice && (
            <p role="status" className="mb-6 rounded-xl border border-green-200 bg-green-50 px-4 py-3 text-sm font-medium text-green-800">
              {notice}
            </p>
          )}

          <OrganisationProfileCard onNameLoaded={setOrganisationName} />

          <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,0.92fr)_minmax(0,1.08fr)] xl:gap-8">
            {/* US-12 : publier une offre */}
            <Card className="overflow-visible border-t-4 border-t-brand p-5 sm:p-7">
              <div className="flex items-start gap-3">
                <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-brand-soft text-brand">
                  <Briefcase className="h-5 w-5" aria-hidden="true" />
                </span>
                <div>
                  <h2 className="text-xl font-bold">
                    {editingOfferId === null ? 'Publier une offre' : 'Modifier une offre'}
                  </h2>
                  <p className="mt-1 text-sm text-muted">
                    Présentez le poste, ses compétences et sa localisation.
                  </p>
                </div>
              </div>
              <form ref={formCardRef} onSubmit={handleSubmit} noValidate className="mt-6 space-y-5">
                {serverError && (
                  <p role="alert" className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700">
                    {serverError}
                  </p>
                )}

                <Input
                  id="offre-title"
                  label="Titre de l’offre"
                  placeholder="Développeur Java confirmé"
                  maxLength={MAX_TITLE}
                  value={form.title}
                  onChange={update('title')}
                  error={errors.title}
                />

                <Select
                  id="offre-ville"
                  label="Ville"
                  icon={MapPin}
                  autoComplete="address-level2"
                  value={form.ville}
                  onChange={update('ville')}
                  error={errors.ville}
                >
                  <option value="">Aucune ville précisée</option>
                  {TUNISIAN_CITIES.map((city) => (
                    <option key={city} value={city}>{city}</option>
                  ))}
                </Select>

                <div>
                  <label htmlFor="offre-description" className="mb-1.5 block text-sm font-semibold text-ink">
                    Description
                  </label>
                  <textarea
                    id="offre-description"
                    rows={6}
                    maxLength={MAX_DESCRIPTION}
                    placeholder="Missions, contexte, conditions…"
                    value={form.description}
                    onChange={update('description')}
                    aria-invalid={errors.description ? 'true' : 'false'}
                    aria-describedby={errors.description ? 'offre-description-error' : undefined}
                    className={`w-full rounded-xl border bg-white px-4 py-3 text-ink outline-none transition placeholder:text-gray-400 focus:border-brand focus:ring-2 focus:ring-brand/30 ${
                      errors.description ? 'border-red-600' : 'border-line'
                    }`}
                  />
                  {errors.description && (
                    <p id="offre-description-error" role="alert" className="mt-1.5 text-sm text-red-600">
                      {errors.description}
                    </p>
                  )}
                </div>

                <div>
                  <label htmlFor="offre-skills" className="mb-1.5 block text-sm font-semibold text-ink">
                    Compétences recherchées
                  </label>
                  <div
                    className={`relative flex flex-wrap items-center gap-2 rounded-xl border bg-white p-2 focus-within:border-brand focus-within:ring-2 focus-within:ring-brand/30 ${
                      errors.skills ? 'border-red-600' : 'border-line'
                    }`}
                  >
                    {skills.map((skill) => (
                      <span
                        key={skill}
                        className="inline-flex items-center gap-1 rounded-full border border-brand/10 bg-brand-soft py-1 pl-3 pr-1.5 text-sm font-semibold text-brand"
                      >
                        {skill}
                        <button
                          type="button"
                          onClick={() => removeSkill(skill)}
                          className="rounded-full p-0.5 hover:bg-brand/10"
                          aria-label={`Retirer la compétence ${skill}`}
                        >
                          <X className="h-3.5 w-3.5" aria-hidden="true" />
                        </button>
                      </span>
                    ))}
                    <input
                      id="offre-skills"
                      value={skillDraft}
                      onChange={(e) => {
                        setSkillDraft(e.target.value);
                        setActiveSkillSuggestion(-1);
                      }}
                      onKeyDown={handleSkillKeyDown}
                      onFocus={() => setSkillsFocused(true)}
                      onBlur={() => setSkillsFocused(false)}
                      placeholder={skills.length ? 'Ajouter…' : 'Java, Spring Boot, React…'}
                      aria-invalid={errors.skills ? 'true' : 'false'}
                      aria-describedby={errors.skills ? 'offre-skills-error' : 'offre-skills-hint'}
                      role="combobox"
                      aria-autocomplete="list"
                      aria-expanded={showSkillSuggestions}
                      aria-controls={showSkillSuggestions ? 'offre-skill-suggestions' : undefined}
                      aria-activedescendant={
                        activeSkillSuggestion >= 0
                          ? `offre-skill-suggestion-${activeSkillSuggestion}`
                          : undefined
                      }
                      className="h-8 min-w-[8rem] flex-1 bg-transparent px-2 text-ink outline-none placeholder:text-gray-400"
                    />
                    {showSkillSuggestions && (
                      <ul
                        id="offre-skill-suggestions"
                        role="listbox"
                        className="absolute left-0 right-0 top-full z-20 mt-2 max-h-56 overflow-y-auto rounded-xl border border-line bg-white p-1.5 shadow-xl"
                      >
                        {visibleSkillSuggestions.length > 0 ? (
                          visibleSkillSuggestions.map((suggestion, index) => (
                            <li
                              id={`offre-skill-suggestion-${index}`}
                              key={suggestion}
                              role="option"
                              aria-selected={index === activeSkillSuggestion}
                              onMouseDown={(e) => e.preventDefault()}
                              onClick={() => selectSkillSuggestion(suggestion)}
                              className={`cursor-pointer rounded-lg px-3 py-2 text-sm text-ink ${
                                index === activeSkillSuggestion ? 'bg-brand-soft text-brand' : 'hover:bg-brand-soft'
                              }`}
                            >
                              {suggestion}
                            </li>
                          ))
                        ) : (
                          <li className="px-3 py-2 text-sm text-muted">
                            Aucune suggestion. Appuyez sur Entrée pour ajouter votre compétence.
                          </li>
                        )}
                      </ul>
                    )}
                  </div>
                  {errors.skills ? (
                    <p id="offre-skills-error" role="alert" className="mt-1.5 text-sm text-red-600">
                      {errors.skills}
                    </p>
                  ) : (
                    <p id="offre-skills-hint" className="mt-1.5 text-sm text-muted">
                      Écrivez une compétence ou choisissez une suggestion, puis validez avec Entrée ou une virgule.
                    </p>
                  )}
                </div>

                <div className={editingOfferId === null ? '' : 'flex flex-col gap-3 sm:flex-row'}>
                  <Button
                    type="submit"
                    loading={submitting}
                    className={editingOfferId === null ? 'w-full' : 'w-full flex-1'}
                  >
                    {!submitting && (editingOfferId === null
                      ? <Plus className="h-5 w-5" aria-hidden="true" />
                      : <Save className="h-5 w-5" aria-hidden="true" />)}
                    {submitting
                      ? editingOfferId === null ? 'Publication…' : 'Enregistrement…'
                      : editingOfferId === null ? 'Publier l’offre' : 'Enregistrer les modifications'}
                  </Button>
                  {editingOfferId !== null && (
                    <Button
                      type="button"
                      variant="ghost"
                      disabled={submitting}
                      onClick={resetOfferForm}
                      className="w-full flex-1"
                    >
                      Annuler
                    </Button>
                  )}
                </div>
              </form>
            </Card>

            {/* US-13 : liste des offres / US-14 : suppression */}
            <section aria-labelledby="offres-list-title">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <div>
                  <h2 id="offres-list-title" className="text-xl font-bold">Offres publiées</h2>
                  <p className="mt-1 text-sm text-muted">Consultez et gérez vos annonces.</p>
                </div>
                {!loadingList && !listError && (
                  <span className="rounded-full bg-brand-soft px-3 py-1 text-sm font-bold text-brand" aria-label={`${offres.length} offre(s)`}>
                    {offres.length} {offres.length === 1 ? 'offre' : 'offres'}
                  </span>
                )}
              </div>

              {listError && (
                <div role="alert" className="mt-4 flex flex-wrap items-center justify-between gap-3 rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700">
                  {listError}
                  <button type="button" onClick={() => loadOffres()} className="font-semibold underline">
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
                          <p className="mt-1 text-sm text-muted">Publiée le {formatDate(offre.createdAt)}</p>
                        </div>
                        {pendingDeleteId !== offre.id && (
                          <div className="flex shrink-0 items-center gap-1">
                            <button
                              type="button"
                              disabled={submitting || deletingId !== null}
                              onClick={() => setPendingDeleteId(offre.id)}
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
                        <div role="alertdialog" aria-label="Confirmer la suppression" className="mt-5 rounded-xl border border-red-200 bg-red-50 p-4">
                          <p className="text-sm font-medium text-red-800">
                            Supprimer définitivement cette offre ? Cette action est irréversible.
                          </p>
                          <div className="mt-3 flex gap-3">
                            <Button
                              type="button"
                              loading={deletingId === offre.id}
                              onClick={() => handleDelete(offre.id)}
                              className="!bg-red-600 !px-5 !py-2 !text-sm hover:!bg-red-700"
                            >
                              Supprimer
                            </Button>
                            <Button
                              type="button"
                              variant="ghost"
                              disabled={deletingId === offre.id}
                              onClick={() => setPendingDeleteId(null)}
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
          </div>
        </div>
      </main>

      <Footer />
    </div>
  );
}
