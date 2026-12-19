import { useCallback, useEffect, useState } from 'react';
import { AlertCircle, CheckCircle2, Languages, Plus, X } from 'lucide-react';
import Card from '../../shared/components/ui/Card.jsx';
import Button from '../../shared/components/ui/Button.jsx';
import { getLanguages, updateLanguages } from './profileApi.js';

// [US-08 | T4] Langages proposés dans le sélecteur du profil
const DEVELOPER_LANGUAGE_OPTIONS = [
  'JavaScript', 'TypeScript', 'Python', 'Java', 'C', 'C++', 'C#',
  'PHP', 'Ruby', 'Go', 'Kotlin', 'Swift', 'Rust', 'Dart', 'Scala',
  'R', 'Perl', 'Haskell', 'Lua', 'MATLAB',
];

const MAX = 5;
const LANGUAGE_LEVELS = [
  { value: 'DEBUTANT', label: 'Débutant' },
  { value: 'INTERMEDIAIRE', label: 'Intermédiaire' },
  { value: 'AVANCE', label: 'Avancé' },
];

// [US-08 | T4] Sélectionne jusqu'à cinq langages et leur niveau
export default function LanguageSelector({ profileId }) {
  const [languages, setLanguages] = useState([]);
  const [selected, setSelected] = useState('');
  const [selectedLevel, setSelectedLevel] = useState('INTERMEDIAIRE');
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [notification, setNotification] = useState(null);

  const showNotification = (type, text) => {
    setNotification({ type, text });
    setTimeout(() => setNotification(null), 4000);
  };

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const data = await getLanguages(profileId);
      setLanguages(data);
    } catch (err) {
      showNotification('error', err.message);
    } finally {
      setLoading(false);
    }
  }, [profileId]);

  useEffect(() => { load(); }, [load]);

  const handleAdd = () => {
    if (!selected) return;
    if (languages.length >= MAX) return;
    if (languages.some(language => language.name.toLowerCase() === selected.toLowerCase())) {
      showNotification('error', 'Ce langage est déjà dans votre liste.');
      return;
    }
    setLanguages(prev => [...prev, { name: selected, level: selectedLevel }]);
    setSelected('');
  };

  const handleRemove = (name) => {
    setLanguages(prev => prev.filter(language => language.name !== name));
  };

  const handleSave = async () => {
    setSaving(true);
    try {
      const saved = await updateLanguages(profileId, languages);
      setLanguages(saved);
      showNotification('success', 'Langages enregistrés.');
    } catch (err) {
      showNotification('error', err.message);
    } finally {
      setSaving(false);
    }
  };

  const availableOptions = DEVELOPER_LANGUAGE_OPTIONS.filter(name =>
    !languages.some(language => language.name.toLowerCase() === name.toLowerCase())
  );

  return (
    <Card className="p-6">
      {/* [US-08 | T4] En-tête et compteur de sélection */}
      <div className="flex items-center justify-between border-b border-line pb-4">
        <div>
          <h3 className="flex items-center gap-2 text-base font-semibold text-ink">
            <Languages className="h-4 w-4 text-brand" aria-hidden="true" />
            Langages de programmation
          </h3>
          <p className="text-sm text-muted">Ajoutez jusqu'à 5 langages principaux.</p>
        </div>
        <span
          className={`text-xs font-semibold ${languages.length >= MAX ? 'text-red-600' : 'text-muted'}`}
          aria-live="polite"
        >
          {languages.length}/{MAX}
        </span>
      </div>

      {/* [US-08 | T5] Affichage des réponses et erreurs API */}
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

      {/* [US-08 | T5] État de chargement */}
      {loading && (
        <div className="mt-4 space-y-2" aria-busy="true">
          <div className="h-9 w-full animate-pulse rounded-lg bg-line" />
          <div className="flex gap-2">
            <div className="h-7 w-20 animate-pulse rounded-full bg-line" />
            <div className="h-7 w-16 animate-pulse rounded-full bg-line" />
          </div>
        </div>
      )}

      {!loading && (
        <>
          {/* [US-08 | T4] Langages et niveaux sélectionnés */}
          {languages.length === 0 && (
            <p className="mt-4 flex items-center gap-2 text-sm text-muted italic">
              <Languages className="h-4 w-4" aria-hidden="true" />
              Aucun langage ajouté pour le moment.
            </p>
          )}

          {languages.length > 0 && (
            <div className="mt-4 flex flex-wrap gap-2" role="list" aria-label="Langages sélectionnés">
              {languages.map(({ name, level }) => (
                <span
                  key={name}
                  role="listitem"
                  className="inline-flex items-center gap-1.5 rounded-full bg-brand-soft px-3 py-1 text-sm font-medium text-brand-dark"
                >
                  {name}
                  <span className="rounded bg-white/70 px-1.5 py-0.5 text-xs">
                    {LANGUAGE_LEVELS.find(item => item.value === level)?.label ?? level}
                  </span>
                  <button
                    type="button"
                    onClick={() => handleRemove(name)}
                    aria-label={`Supprimer ${name}`}
                    className="rounded-full p-0.5 hover:bg-brand/20 transition-colors duration-150"
                  >
                    <X className="h-3.5 w-3.5" aria-hidden="true" />
                  </button>
                </span>
              ))}
            </div>
          )}

          {/* [US-08 | T4] Limite de cinq langages */}
          {languages.length >= MAX && (
            <p role="alert" className="mt-2 text-xs font-semibold text-red-600">
              Maximum {MAX} langages atteint.
            </p>
          )}

          {/* [US-08 | T4] Sélection du langage et de son niveau */}
          <div className="mt-4 flex items-center gap-2">
            <label htmlFor={`lang-select-${profileId}`} className="sr-only">
              Choisir un langage
            </label>
            <select
              id={`lang-select-${profileId}`}
              value={selected}
              onChange={e => setSelected(e.target.value)}
              disabled={languages.length >= MAX}
              className="h-10 flex-1 rounded-xl border border-line bg-white px-3 text-sm text-ink outline-none focus:border-brand focus:ring-2 focus:ring-brand/30 disabled:cursor-not-allowed disabled:opacity-60"
            >
              <option value="">-- Choisir un langage --</option>
              {availableOptions.map(l => (
                <option key={l} value={l}>{l}</option>
              ))}
            </select>
            <label htmlFor={`lang-level-${profileId}`} className="sr-only">
              Niveau du langage
            </label>
            <select
              id={`lang-level-${profileId}`}
              value={selectedLevel}
              onChange={event => setSelectedLevel(event.target.value)}
              className="h-10 rounded-xl border border-line bg-white px-3 text-sm text-ink outline-none focus:border-brand focus:ring-2 focus:ring-brand/30"
            >
              {LANGUAGE_LEVELS.map(level => (
                <option key={level.value} value={level.value}>{level.label}</option>
              ))}
            </select>
            <Button
              type="button"
              variant="outline"
              onClick={handleAdd}
              disabled={!selected || languages.length >= MAX}
              className="h-10 px-4 text-sm"
            >
              <Plus className="h-4 w-4" aria-hidden="true" />
              Ajouter
            </Button>
          </div>

          {/* [US-08 | T5] Enregistrement des langages */}
          <div className="mt-5 flex justify-end border-t border-line pt-4">
            <Button
              type="button"
              variant="primary"
              loading={saving}
              onClick={handleSave}
              className="text-sm"
            >
              Enregistrer
            </Button>
          </div>
        </>
      )}
    </Card>
  );
}
