import { useCallback, useEffect, useState } from 'react';
import { AlertCircle, CheckCircle2, FileText } from 'lucide-react';
import Card from '../../shared/components/ui/Card.jsx';
import Button from '../../shared/components/ui/Button.jsx';
import { getBio, updateBio } from './profileApi.js';

const MAX_BIO = 500;

// [US-10 | T3] Champ de biographie avec compteur et limite de 500 caractères
export default function BioEditor({ profileId }) {
  const [bio, setBio] = useState('');
  const [draft, setDraft] = useState('');
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [notification, setNotification] = useState(null);

  const notify = (type, text) => {
    setNotification({ type, text });
    setTimeout(() => setNotification(null), 4000);
  };

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const data = await getBio(profileId);
      setBio(data);
      setDraft(data);
    } catch (err) {
      notify('error', err.message);
    } finally {
      setLoading(false);
    }
  }, [profileId]);

  useEffect(() => { load(); }, [load]);

  const handleChange = (e) => {
    setDraft(e.target.value);
  };

  const isOver = draft.length > MAX_BIO;
  const isUnchanged = draft === bio;

  const handleSave = async () => {
    if (isOver || isUnchanged) return;
    setSaving(true);
    try {
      await updateBio(profileId, draft.trim());
      setBio(draft.trim());
      setDraft(draft.trim());
      notify('success', 'Biographie enregistrée.');
    } catch (err) {
      notify('error', err.message);
    } finally {
      setSaving(false);
    }
  };

  return (
    <Card className="p-6">
      {/* [US-10 | T3] En-tête de la biographie */}
      <div className="flex items-center gap-2 border-b border-line pb-4">
        <FileText className="h-4 w-4 text-brand" aria-hidden="true" />
        <div>
          <h3 className="text-base font-semibold text-ink">Biographie</h3>
          <p className="text-sm text-muted">Présentez votre parcours aux organisations en quelques lignes.</p>
        </div>
      </div>

      {/* [US-10 | T4] Affichage des réponses et erreurs API */}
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

      {/* [US-10 | T4] État de chargement */}
      {loading && (
        <div className="mt-4 space-y-2" aria-busy="true">
          <div className="h-32 w-full animate-pulse rounded-xl bg-line" />
        </div>
      )}

      {!loading && (
        <div className="mt-5">
          <label htmlFor={`bio-${profileId}`} className="mb-1.5 block text-sm font-semibold text-ink">
            Votre biographie <span className="font-normal text-muted">(facultatif)</span>
          </label>
          <textarea
            id={`bio-${profileId}`}
            value={draft}
            onChange={handleChange}
            rows={5}
            maxLength={501}
            placeholder="Présentez votre expérience, vos motivations et vos atouts en quelques phrases..."
            aria-describedby={`bio-counter-${profileId}${isOver ? ` bio-error-${profileId}` : ''}`}
            className={`w-full resize-y rounded-xl border bg-white p-3 text-sm text-ink outline-none transition placeholder:text-gray-400 focus:ring-2 ${
              isOver
                ? 'border-red-500 focus:border-red-500 focus:ring-red-300/40'
                : 'border-line focus:border-brand focus:ring-brand/30'
            }`}
          />

          <div className="mt-1.5 flex items-center justify-between">
            {isOver ? (
              <p
                id={`bio-error-${profileId}`}
                role="alert"
                className="text-xs font-semibold text-red-600"
              >
                La biographie dépasse la limite de {MAX_BIO} caractères.
              </p>
            ) : (
              <span />
            )}
            <span
              id={`bio-counter-${profileId}`}
              className={`text-xs ${isOver ? 'font-semibold text-red-600' : 'text-muted'}`}
              aria-live="polite"
            >
              {draft.length}/{MAX_BIO}
            </span>
          </div>

          <div className="mt-4 flex justify-end">
            <Button
              type="button"
              variant="primary"
              loading={saving}
              disabled={isOver || isUnchanged || saving}
              onClick={handleSave}
              className="text-sm"
            >
              Enregistrer
            </Button>
          </div>
        </div>
      )}
    </Card>
  );
}
