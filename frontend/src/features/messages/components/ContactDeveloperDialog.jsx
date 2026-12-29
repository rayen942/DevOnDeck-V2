import { useEffect, useReducer } from 'react';
import { X } from 'lucide-react';
import Button from '../../../shared/components/ui/Button.jsx';
import { sendMessage } from '../api/messageService.js';
import {
  contactDeveloperDialogReducer,
  createContactMessagePayload,
  createInitialContactDeveloperDialogState,
} from './contactDeveloperDialogState.js';

const MAX_MESSAGE_LENGTH = 5000;

export default function ContactDeveloperDialog({ developer, onClose }) {
  const [state, dispatch] = useReducer(
    contactDeveloperDialogReducer,
    undefined,
    createInitialContactDeveloperDialogState,
  );
  const { content, loading, error, success } = state;

  useEffect(() => {
    dispatch({ type: 'candidateChanged', developerId: developer?.developerId });
  }, [developer?.developerId]);

  useEffect(() => {
    if (!developer) return undefined;

    const handleKeyDown = (event) => {
      if (event.key === 'Escape' && !loading) onClose();
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [developer, loading, onClose]);

  if (!developer) return null;

  const fullName = [developer.prenom, developer.nom].filter(Boolean).join(' ').trim();

  async function handleSubmit(event) {
    event.preventDefault();
    dispatch({ type: 'sending' });
    try {
      await sendMessage(
        createContactMessagePayload(developer.developerId, content),
      );
      dispatch({ type: 'sent' });
    } catch (sendError) {
      dispatch({
        type: 'failed',
        error: sendError.message || 'Votre message n’a pas pu être envoyé.',
      });
    }
  }

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget && !loading) onClose();
      }}
    >
      <section
        role="dialog"
        aria-modal="true"
        aria-labelledby="contact-developer-title"
        className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-xl"
      >
        <div className="flex items-start justify-between gap-4">
          <div>
            <h2 id="contact-developer-title" className="text-xl font-bold text-ink">
              Contacter le candidat
            </h2>
            <p className="mt-1 text-sm text-muted">
              {fullName || 'Développeur'}
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            disabled={loading}
            aria-label="Fermer"
            className="rounded-full p-2 text-muted transition hover:bg-black/5 hover:text-ink disabled:opacity-50"
          >
            <X className="h-5 w-5" aria-hidden="true" />
          </button>
        </div>

        <form className="mt-5 space-y-4" onSubmit={handleSubmit}>
          <div>
            <label htmlFor="candidate-message" className="mb-1.5 block text-sm font-semibold text-ink">
              Votre message
            </label>
            <textarea
              id="candidate-message"
              name="content"
              value={content}
              onChange={(event) => dispatch({
                type: 'contentChanged',
                content: event.target.value,
              })}
              rows={6}
              maxLength={MAX_MESSAGE_LENGTH}
              required
              disabled={loading || Boolean(success)}
              placeholder="Présentez le poste et proposez un échange..."
              className="w-full resize-y rounded-xl border border-line bg-white px-4 py-3 text-sm text-ink outline-none transition placeholder:text-muted/70 focus:border-brand focus:ring-2 focus:ring-brand/20 disabled:bg-canvas"
            />
            <p className="mt-1 text-right text-xs text-muted">
              {content.length}/{MAX_MESSAGE_LENGTH}
            </p>
          </div>

          {error && <p role="alert" className="text-sm font-medium text-red-700">{error}</p>}
          {success && <p role="status" className="text-sm font-medium text-green-700">{success}</p>}

          <div className="flex justify-end gap-3">
            <Button type="button" variant="outline" onClick={onClose} disabled={loading}>
              {success ? 'Fermer' : 'Annuler'}
            </Button>
            {!success && (
              <Button type="submit" loading={loading} disabled={!content.trim()}>
                Envoyer
              </Button>
            )}
          </div>
        </form>
      </section>
    </div>
  );
}
