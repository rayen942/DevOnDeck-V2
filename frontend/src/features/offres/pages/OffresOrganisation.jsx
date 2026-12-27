import { useCallback, useEffect, useRef, useState } from 'react';
import { Briefcase } from 'lucide-react';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import OrganisationProfileCard from '../components/OrganisationProfileCard.jsx';
import OfferFormCard, {
  MAX_DESCRIPTION,
  MAX_SKILLS,
  MAX_SKILL_LENGTH,
  MAX_TITLE,
} from '../components/OfferFormCard.jsx';
import OfferListSection from '../components/OfferListSection.jsx';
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

const emptyForm = { title: '', description: '', secteur: '', ville: '' };

export default function OffresOrganisation() {
  const handleError = useCallback((error, setMessage) => {
    if (error instanceof SessionExpiredError) {
      setMessage(
        `${error.message} L’espace reste ouvert; les modifications déjà confirmées sont conservées.`,
      );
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

  // Suppression (US-14)
  const [pendingDeleteId, setPendingDeleteId] = useState(null);
  const [deletingId, setDeletingId] = useState(null);

  const loadOffres = useCallback(
    async (signal) => {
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
    },
    [handleError],
  );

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

  /** Ajoute la compétence saisie ; renvoie la nouvelle liste (ou null si la saisie est refusée). */
  const addSkill = (raw, current = skills) => {
    const value = raw.trim();
    if (!value) return current;
    if (value.length > MAX_SKILL_LENGTH) {
      setErrors((e) => ({
        ...e,
        skills: `Une compétence ne doit pas dépasser ${MAX_SKILL_LENGTH} caractères.`,
      }));
      return null;
    }
    if (current.length >= MAX_SKILLS) {
      setErrors((e) => ({
        ...e,
        skills: `Vous pouvez indiquer ${MAX_SKILLS} compétences au maximum.`,
      }));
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

  const handleSkillKeyDown = (e, visibleSkillSuggestions, showSkillSuggestions) => {
    if (e.key === 'ArrowDown' && visibleSkillSuggestions.length > 0) {
      e.preventDefault();
      setActiveSkillSuggestion((current) =>
        current < 0 ? 0 : (current + 1) % visibleSkillSuggestions.length,
      );
      return;
    }
    if (e.key === 'ArrowUp' && visibleSkillSuggestions.length > 0) {
      e.preventDefault();
      setActiveSkillSuggestion((current) =>
        current <= 0 ? visibleSkillSuggestions.length - 1 : current - 1,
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
    else if (form.title.trim().length > MAX_TITLE) {
      next.title = `Le titre ne doit pas dépasser ${MAX_TITLE} caractères.`;
    }
    if (!form.description.trim()) next.description = 'La description est obligatoire.';
    else if (form.description.trim().length > MAX_DESCRIPTION) {
      next.description = `La description ne doit pas dépasser ${MAX_DESCRIPTION} caractères.`;
    }
    if (!form.ville) next.ville = 'Sélectionnez une ville.';
    if (!form.secteur) next.secteur = 'Sélectionnez un secteur.';
    if (finalSkills.length === 0) next.skills = 'Indiquez au moins une compétence recherchée.';
    return next;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setServerError('');
    setNotice('');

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
          current.map((offer) => (offer.id === editingOfferId ? savedOffer : offer)),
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
          `L’offre a été enregistrée, mais la session n’a pas pu être renouvelée : ${sessionRefreshError.message}`,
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
                {organisationName
                  ? 'Espace organisation · Mes offres de postes'
                  : 'Publiez vos offres et suivez vos recrutements.'}
              </p>
            </div>
          </div>

          {notice && (
            <p
              role="status"
              className="mb-6 rounded-xl border border-green-200 bg-green-50 px-4 py-3 text-sm font-medium text-green-800"
            >
              {notice}
            </p>
          )}

          <OrganisationProfileCard onNameLoaded={setOrganisationName} />

          <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,0.92fr)_minmax(0,1.08fr)] xl:gap-8">
            <OfferFormCard
              formCardRef={formCardRef}
              editingOfferId={editingOfferId}
              form={form}
              skills={skills}
              skillDraft={skillDraft}
              skillsFocused={skillsFocused}
              activeSkillSuggestion={activeSkillSuggestion}
              errors={errors}
              serverError={serverError}
              submitting={submitting}
              onFieldChange={update}
              onSkillDraftChange={setSkillDraft}
              onSkillsFocusedChange={setSkillsFocused}
              onActiveSkillSuggestionChange={setActiveSkillSuggestion}
              onSkillKeyDown={handleSkillKeyDown}
              onSelectSkillSuggestion={selectSkillSuggestion}
              onRemoveSkill={removeSkill}
              onSubmit={handleSubmit}
              onCancelEdit={resetOfferForm}
            />

            <OfferListSection
              offres={offres}
              loadingList={loadingList}
              listError={listError}
              submitting={submitting}
              pendingDeleteId={pendingDeleteId}
              deletingId={deletingId}
              onRetry={() => loadOffres()}
              onRequestDelete={setPendingDeleteId}
              onCancelDelete={() => setPendingDeleteId(null)}
              onConfirmDelete={handleDelete}
            />
          </div>
        </div>
      </main>

      <Footer />
    </div>
  );
}
