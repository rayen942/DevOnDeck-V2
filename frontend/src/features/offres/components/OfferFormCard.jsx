import { Briefcase, MapPin, Plus, Save, Tag, X } from 'lucide-react';
import Card from '../../../shared/components/ui/Card.jsx';
import Input from '../../../shared/components/ui/Input.jsx';
import Select from '../../../shared/components/ui/Select.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import { ORGANISATION_SECTORS, TUNISIAN_CITIES } from '../../../shared/data/organisationOptions.js';
import {
  DEVELOPER_FRAMEWORK_OPTIONS,
  DEVELOPER_LANGUAGE_OPTIONS,
  DEVELOPER_LIBRARY_OPTIONS,
} from '../../../shared/data/developerFilterOptions.js';

export const MAX_TITLE = 160;
export const MAX_DESCRIPTION = 5000;
export const MAX_SKILLS = 30;
export const MAX_SKILL_LENGTH = 50;

const OTHER_SKILL_SUGGESTIONS = [
  'HTML',
  'CSS',
  'PostgreSQL',
  'MongoDB',
  'Docker',
  'Kubernetes',
  'Git',
  'AWS',
  'Azure',
  'Figma',
];

const BASE_SKILL_SUGGESTIONS = [
  ...DEVELOPER_LANGUAGE_OPTIONS,
  ...DEVELOPER_FRAMEWORK_OPTIONS,
  ...DEVELOPER_LIBRARY_OPTIONS,
];

const SKILL_SUGGESTIONS = [
  ...BASE_SKILL_SUGGESTIONS,
  ...OTHER_SKILL_SUGGESTIONS.filter(
    (suggestion) =>
      !BASE_SKILL_SUGGESTIONS.some(
        (option) => option.toLowerCase() === suggestion.toLowerCase(),
      ),
  ),
];

export default function OfferFormCard({
  formCardRef,
  editingOfferId,
  form,
  skills,
  skillDraft,
  skillsFocused,
  activeSkillSuggestion,
  errors,
  serverError,
  submitting,
  onFieldChange,
  onSkillDraftChange,
  onSkillsFocusedChange,
  onActiveSkillSuggestionChange,
  onSkillKeyDown,
  onSelectSkillSuggestion,
  onRemoveSkill,
  onSubmit,
  onCancelEdit,
}) {
  const availableSkillSuggestions = SKILL_SUGGESTIONS.filter(
    (suggestion) => !skills.some((skill) => skill.toLowerCase() === suggestion.toLowerCase()),
  );
  const visibleSkillSuggestions = availableSkillSuggestions.filter((suggestion) =>
    suggestion.toLowerCase().includes(skillDraft.trim().toLowerCase()),
  );
  const showSkillSuggestions =
    skillsFocused && (visibleSkillSuggestions.length > 0 || skillDraft.trim().length > 0);

  return (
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

      <form ref={formCardRef} onSubmit={onSubmit} noValidate className="mt-6 space-y-5">
        {serverError && (
          <p
            role="alert"
            className="rounded-xl border border-red-200 bg-red-50 px-4 py-3 text-sm font-medium text-red-700"
          >
            {serverError}
          </p>
        )}

        <Input
          id="offre-title"
          label="Titre de l’offre"
          placeholder="Développeur Java confirmé"
          maxLength={MAX_TITLE}
          value={form.title}
          onChange={onFieldChange('title')}
          error={errors.title}
        />

        <Select
          id="offre-ville"
          label="Ville"
          icon={MapPin}
          autoComplete="address-level2"
          value={form.ville}
          onChange={onFieldChange('ville')}
          error={errors.ville}
          required
        >
          <option value="">Sélectionnez une ville</option>
          {TUNISIAN_CITIES.map((city) => (
            <option key={city} value={city}>
              {city}
            </option>
          ))}
        </Select>

        <Select
          id="offre-secteur"
          label="Secteur d’activité"
          icon={Tag}
          value={form.secteur}
          onChange={onFieldChange('secteur')}
          error={errors.secteur}
          required
        >
          <option value="">Sélectionnez un secteur</option>
          {ORGANISATION_SECTORS.map((sector) => (
            <option key={sector} value={sector}>
              {sector}
            </option>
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
            onChange={onFieldChange('description')}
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
                  onClick={() => onRemoveSkill(skill)}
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
                onSkillDraftChange(e.target.value);
                onActiveSkillSuggestionChange(-1);
              }}
              onKeyDown={(e) => onSkillKeyDown(e, visibleSkillSuggestions, showSkillSuggestions)}
              onFocus={() => onSkillsFocusedChange(true)}
              onBlur={() => onSkillsFocusedChange(false)}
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
                      onClick={() => onSelectSkillSuggestion(suggestion)}
                      className={`cursor-pointer rounded-lg px-3 py-2 text-sm text-ink ${
                        index === activeSkillSuggestion
                          ? 'bg-brand-soft text-brand'
                          : 'hover:bg-brand-soft'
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
            {!submitting &&
              (editingOfferId === null ? (
                <Plus className="h-5 w-5" aria-hidden="true" />
              ) : (
                <Save className="h-5 w-5" aria-hidden="true" />
              ))}
            {submitting
              ? editingOfferId === null
                ? 'Publication…'
                : 'Enregistrement…'
              : editingOfferId === null
                ? 'Publier l’offre'
                : 'Enregistrer les modifications'}
          </Button>
          {editingOfferId !== null && (
            <Button
              type="button"
              variant="ghost"
              disabled={submitting}
              onClick={onCancelEdit}
              className="w-full flex-1"
            >
              Annuler
            </Button>
          )}
        </div>
      </form>
    </Card>
  );
}
