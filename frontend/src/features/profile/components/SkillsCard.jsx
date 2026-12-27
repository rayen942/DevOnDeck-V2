import { useCallback, useEffect, useRef, useState } from 'react';
import { AlertCircle, CheckCircle2, Code2, Plus, Trash2, X } from 'lucide-react';
import Card from '../../../shared/components/ui/Card.jsx';
import Input from '../../../shared/components/ui/Input.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import {
  DEVELOPER_FRAMEWORK_OPTIONS,
  DEVELOPER_LIBRARY_OPTIONS,
} from '../../../shared/data/developerFilterOptions.js';
import { addSkill, getSkills, removeSkill } from '../api/profileDetailsService.js';

const SKILL_TYPES = [
  { value: 'FRAMEWORK', label: 'Framework' },
  { value: 'BIBLIOTHEQUE', label: 'Bibliothèque' },
  { value: 'COMPETENCE', label: 'Compétence' },
];

const TYPE_LABEL_STYLES = {
  FRAMEWORK:   'bg-indigo-50 text-indigo-700',
  BIBLIOTHEQUE:'bg-purple-50 text-purple-700',
  COMPETENCE:  'bg-gray-100 text-gray-600',
};

const SUGGESTIONS_BY_TYPE = {
  FRAMEWORK: DEVELOPER_FRAMEWORK_OPTIONS,
  BIBLIOTHEQUE: DEVELOPER_LIBRARY_OPTIONS,
};

const SELECT_PLACEHOLDERS = {
  FRAMEWORK: '-- Choisir un framework --',
  BIBLIOTHEQUE: '-- Choisir une bibliothèque --',
};

const UNDO_DELAY = 4000;

export default function SkillsCard({ profileId }) {
  const [skills, setSkills] = useState([]);
  const [form, setForm] = useState({ name: '', type: 'FRAMEWORK' });
  const [nameError, setNameError] = useState('');
  const [loading, setLoading] = useState(true);
  const [adding, setAdding] = useState(false);
  const [notification, setNotification] = useState(null);
  const [pendingRemove, setPendingRemove] = useState(null); // { skill, timeoutId }
  const undoRef = useRef(null);

  const notify = (type, text) => {
    setNotification({ type, text });
    setTimeout(() => setNotification(null), 4000);
  };

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const data = await getSkills(profileId);
      setSkills(data);
    } catch (err) {
      notify('error', err.message);
    } finally {
      setLoading(false);
    }
  }, [profileId]);

  useEffect(() => { load(); }, [load]);

  const handleNameChange = (e) => {
    setForm(prev => ({ ...prev, name: e.target.value }));
    if (nameError) setNameError('');
  };

  const baseSuggestions = SUGGESTIONS_BY_TYPE[form.type] ?? [];
  const supportsSelect = baseSuggestions.length > 0;
  const availableSuggestions = supportsSelect
    ? baseSuggestions.filter(
        (option) => !skills.some((skill) => skill.name.toLowerCase() === option.toLowerCase())
      )
    : [];

  const handleAdd = async () => {
    const cleanedName = form.name.trim().replace(/\s+/g, ' ');
    if (!cleanedName) {
      setNameError(
        supportsSelect
          ? `Veuillez choisir ${form.type === 'FRAMEWORK' ? 'un framework' : 'une bibliothèque'}.`
          : 'Le nom de la compétence est obligatoire.'
      );
      return;
    }
    setAdding(true);
    setNameError('');
    try {
      const created = await addSkill(profileId, { name: cleanedName, type: form.type });
      setSkills(prev => [...prev, created]);
      setForm(prev => ({ ...prev, name: '' }));
      notify('success', `« ${created.name} » ajouté.`);
    } catch (err) {
      notify('error', err.message);
    } finally {
      setAdding(false);
    }
  };

  const handleKeyDown = (e) => {
    if (e.key === 'Enter') {
      e.preventDefault();
      handleAdd();
    }
  };

  const handleRemoveRequest = (skill) => {
    // Annule un précédent pendingRemove si présent
    if (undoRef.current) {
      clearTimeout(undoRef.current.timeoutId);
      executeRemove(undoRef.current.skill);
    }

    const timeoutId = setTimeout(() => executeRemove(skill), UNDO_DELAY);
    undoRef.current = { skill, timeoutId };
    setPendingRemove(skill);
  };

  const handleUndo = () => {
    if (undoRef.current) {
      clearTimeout(undoRef.current.timeoutId);
      undoRef.current = null;
      setPendingRemove(null);
    }
  };

  const executeRemove = async (skill) => {
    undoRef.current = null;
    setPendingRemove(null);
    try {
      await removeSkill(profileId, skill.id);
      setSkills(prev => prev.filter(s => s.id !== skill.id));
    } catch (err) {
      notify('error', err.message);
      load();
    }
  };

  return (
    <Card className="p-6">
      {/* En-tête */}
      <div className="flex items-center gap-2 border-b border-line pb-4">
        <Code2 className="h-4 w-4 text-brand" aria-hidden="true" />
        <div>
          <h3 className="text-base font-semibold text-ink">Compétences</h3>
          <p className="text-sm text-muted">Frameworks, bibliothèques et compétences techniques.</p>
        </div>
      </div>

      {/* Notification */}
      {notification && (
        <div
          role={notification.type === 'error' ? 'alert' : 'status'}
          className={`mt-4 flex items-center gap-2 rounded-lg border p-3 text-sm font-medium ${
            notification.type === 'error'
              ? 'border-red-200 bg-red-50 text-red-800'
              : 'border-green-200 bg-green-50 text-green-800'
          }`}
        >
          {notification.type === 'error'
            ? <AlertCircle className="h-4 w-4 flex-shrink-0" aria-hidden="true" />
            : <CheckCircle2 className="h-4 w-4 flex-shrink-0" aria-hidden="true" />}
          {notification.text}
        </div>
      )}

      {/* Annulation de suppression */}
      {pendingRemove && (
        <div
          role="status"
          className="mt-4 flex items-center justify-between gap-3 rounded-lg border border-amber-200 bg-amber-50 p-3 text-sm"
        >
          <span className="text-amber-800">
            <Trash2 className="mr-1 inline h-4 w-4" aria-hidden="true" />
            « {pendingRemove.name} » sera supprimé dans quelques secondes.
          </span>
          <button
            type="button"
            onClick={handleUndo}
            className="text-xs font-semibold text-amber-900 underline hover:text-amber-700"
          >
            Annuler
          </button>
        </div>
      )}

      {/* Squelette */}
      {loading && (
        <div className="mt-4 space-y-2" aria-busy="true">
          <div className="h-10 w-full animate-pulse rounded-lg bg-line" />
          <div className="flex flex-wrap gap-2">
            {[1, 2, 3].map(i => (
              <div key={i} className="h-7 w-24 animate-pulse rounded-full bg-line" />
            ))}
          </div>
        </div>
      )}

      {!loading && (
        <>
          {/* Pastilles des compétences */}
          {skills.length === 0 && !pendingRemove && (
            <p className="mt-4 flex items-center gap-2 text-sm text-muted italic">
              <Code2 className="h-4 w-4" aria-hidden="true" />
              Aucune compétence ajoutée pour le moment.
            </p>
          )}

          {skills.length > 0 && (
            <ul className="mt-4 flex flex-wrap gap-2" aria-label="Compétences ajoutées">
              {skills.map(skill => (
                <li
                  key={skill.id}
                  className={`inline-flex items-center gap-2 rounded-full bg-brand-soft px-3 py-1 text-sm font-medium text-brand-dark ${
                    pendingRemove?.id === skill.id ? 'opacity-40 line-through' : ''
                  }`}
                >
                  <span>{skill.name}</span>
                  <span className={`rounded px-1.5 py-0.5 text-[10px] font-semibold ${TYPE_LABEL_STYLES[skill.type] ?? 'bg-gray-100 text-gray-600'}`}>
                    {SKILL_TYPES.find(t => t.value === skill.type)?.label ?? skill.type}
                  </span>
                  <button
                    type="button"
                    onClick={() => handleRemoveRequest(skill)}
                    aria-label={`Supprimer ${skill.name}`}
                    className="rounded-full p-0.5 hover:bg-brand/20 transition-colors duration-150"
                  >
                    <X className="h-3.5 w-3.5" aria-hidden="true" />
                  </button>
                </li>
              ))}
            </ul>
          )}

          {/* Formulaire d'ajout */}
          <div className="mt-5 flex flex-col gap-3 sm:flex-row sm:items-start">
            <div className="flex-1">
              {supportsSelect ? (
                <div>
                  <label
                    htmlFor={`skill-name-${profileId}`}
                    className="mb-1.5 block text-sm font-semibold text-ink"
                  >
                    Nom de la compétence
                  </label>
                  <select
                    id={`skill-name-${profileId}`}
                    value={form.name}
                    onChange={handleNameChange}
                    disabled={availableSuggestions.length === 0}
                    aria-invalid={nameError ? 'true' : 'false'}
                    aria-describedby={nameError ? `skill-name-${profileId}-error` : undefined}
                    className={`h-12 w-full rounded-xl border bg-white px-3 text-sm text-ink outline-none focus:border-brand focus:ring-2 focus:ring-brand/30 disabled:cursor-not-allowed disabled:opacity-60 ${
                      nameError ? 'border-red-600' : 'border-line'
                    }`}
                  >
                    <option value="">
                      {availableSuggestions.length === 0
                        ? 'Toutes les options ont déjà été ajoutées'
                        : SELECT_PLACEHOLDERS[form.type]}
                    </option>
                    {availableSuggestions.map((option) => (
                      <option key={option} value={option}>
                        {option}
                      </option>
                    ))}
                  </select>
                  {nameError && (
                    <p
                      id={`skill-name-${profileId}-error`}
                      role="alert"
                      className="mt-1.5 text-sm text-red-600"
                    >
                      {nameError}
                    </p>
                  )}
                </div>
              ) : (
                <Input
                  id={`skill-name-${profileId}`}
                  label="Nom de la compétence"
                  placeholder="Ex. CI/CD, Git, Docker"
                  value={form.name}
                  onChange={handleNameChange}
                  onKeyDown={handleKeyDown}
                  error={nameError}
                  maxLength={100}
                />
              )}
            </div>

            <div className="sm:w-44">
              <label
                htmlFor={`skill-type-${profileId}`}
                className="mb-1.5 block text-sm font-semibold text-ink"
              >
                Type
              </label>
              <select
                id={`skill-type-${profileId}`}
                value={form.type}
                onChange={e => {
                  setForm({ name: '', type: e.target.value });
                  if (nameError) setNameError('');
                }}
                className="h-12 w-full rounded-xl border border-line bg-white px-3 text-sm text-ink outline-none focus:border-brand focus:ring-2 focus:ring-brand/30"
              >
                {SKILL_TYPES.map(t => (
                  <option key={t.value} value={t.value}>{t.label}</option>
                ))}
              </select>
            </div>

            <div className="sm:mt-7">
              <Button
                type="button"
                variant="outline"
                onClick={handleAdd}
                loading={adding}
                disabled={adding || (supportsSelect && !form.name)}
                className="h-12 px-5 text-sm"
              >
                <Plus className="h-4 w-4" aria-hidden="true" />
                Ajouter
              </Button>
            </div>
          </div>
        </>
      )}
    </Card>
  );
}
