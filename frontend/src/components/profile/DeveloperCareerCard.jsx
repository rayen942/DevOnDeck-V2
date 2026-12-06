import { useRef, useState } from 'react';
import {
  Download,
  ExternalLink,
  FileText,
  Github,
  Linkedin,
  Trash2,
  Upload,
} from 'lucide-react';
import Button from '../../shared/components/ui/Button.jsx';
import Input from '../../shared/components/ui/Input.jsx';
import {
  deleteProfileCv,
  downloadProfileCv,
  updateProfile,
  uploadProfileCv,
} from '../../services/profileService.js';

const MAX_CV_SIZE = 5 * 1024 * 1024;

function validateUrl(value, label) {
  if (!value.trim()) return '';
  try {
    const url = new URL(value.trim());
    const expectedHost = label === 'GitHub' ? 'github.com' : 'linkedin.com';
    const hostMatches = url.hostname === expectedHost || url.hostname.endsWith(`.${expectedHost}`);
    if (!['http:', 'https:'].includes(url.protocol) || !hostMatches) {
      return `Saisissez une URL complète vers un profil ${label}.`;
    }
  } catch {
    return `Saisissez une URL complète vers un profil ${label}.`;
  }
  return '';
}

export default function DeveloperCareerCard({ profile, onProfileUpdated }) {
  const fileInputRef = useRef(null);
  const [editing, setEditing] = useState(false);
  const [form, setForm] = useState({
    githubUrl: profile.githubUrl || '',
    linkedinUrl: profile.linkedinUrl || '',
    experienceYears: profile.experienceYears ?? '',
  });
  const [errors, setErrors] = useState({});
  const [saving, setSaving] = useState(false);
  const [cvBusy, setCvBusy] = useState(false);
  const [cvAction, setCvAction] = useState('');
  const [cvError, setCvError] = useState('');
  const [cvMessage, setCvMessage] = useState('');

  const handleChange = (field) => (event) => {
    const value = event.target.value;
    setForm((previous) => ({ ...previous, [field]: value }));
    setErrors((previous) => ({ ...previous, [field]: '' }));
  };

  const startEditing = () => {
    setForm({
      githubUrl: profile.githubUrl || '',
      linkedinUrl: profile.linkedinUrl || '',
      experienceYears: profile.experienceYears ?? '',
    });
    setErrors({});
    setEditing(true);
  };

  const hasChanges =
    form.githubUrl.trim() !== (profile.githubUrl || '') ||
    form.linkedinUrl.trim() !== (profile.linkedinUrl || '') ||
    String(form.experienceYears) !== String(profile.experienceYears ?? '');

  const handleSave = async () => {
    const nextErrors = {
      githubUrl: validateUrl(form.githubUrl, 'GitHub'),
      linkedinUrl: validateUrl(form.linkedinUrl, 'LinkedIn'),
      experienceYears:
        form.experienceYears === '' ||
        (Number.isInteger(Number(form.experienceYears)) &&
          Number(form.experienceYears) >= 0 &&
          Number(form.experienceYears) <= 60)
          ? ''
          : 'Indiquez un nombre entier entre 0 et 60.',
    };
    setErrors(nextErrors);
    if (Object.values(nextErrors).some(Boolean)) return;

    setSaving(true);
    try {
      await updateProfile(profile.id, {
        title: profile.title,
        city: profile.city,
        githubUrl: form.githubUrl.trim() || null,
        linkedinUrl: form.linkedinUrl.trim() || null,
        experienceYears: form.experienceYears === '' ? null : Number(form.experienceYears),
      });
      setEditing(false);
      await onProfileUpdated();
    } catch (error) {
      setErrors((previous) => ({ ...previous, server: error.message }));
    } finally {
      setSaving(false);
    }
  };

  const handleFileChange = async (event) => {
    const file = event.target.files?.[0];
    if (!file) return;

    setCvError('');
    setCvMessage('');
    if (!file.name.toLowerCase().endsWith('.pdf') || (file.type && file.type !== 'application/pdf')) {
      setCvError('Choisissez un fichier PDF.');
      event.target.value = '';
      return;
    }
    if (file.size > MAX_CV_SIZE) {
      setCvError('Le CV ne doit pas dépasser 5 Mo.');
      event.target.value = '';
      return;
    }

    setCvBusy(true);
    setCvAction('upload');
    try {
      const saved = await uploadProfileCv(profile.id, file);
      setCvMessage(`${saved.fileName} a été enregistré.`);
      await onProfileUpdated();
    } catch (error) {
      setCvError(error.message);
    } finally {
      setCvBusy(false);
      setCvAction('');
      event.target.value = '';
    }
  };

  const handleDownload = async () => {
    setCvError('');
    setCvBusy(true);
    setCvAction('download');
    try {
      const { blob, fileName } = await downloadProfileCv(profile.id);
      const url = URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      link.download = fileName;
      document.body.appendChild(link);
      link.click();
      link.remove();
      window.setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch (error) {
      setCvError(error.message);
    } finally {
      setCvBusy(false);
      setCvAction('');
    }
  };

  const handleDeleteCv = async () => {
    if (!window.confirm('Voulez-vous vraiment supprimer le CV de votre profil ?')) return;

    setCvError('');
    setCvMessage('');
    setCvBusy(true);
    setCvAction('delete');
    try {
      await deleteProfileCv(profile.id);
      setCvMessage('Le CV a été supprimé.');
      await onProfileUpdated();
    } catch (error) {
      setCvError(error.message);
    } finally {
      setCvBusy(false);
      setCvAction('');
    }
  };

  return (
    <section className="rounded-2xl border border-line bg-white p-6 shadow-sm">
      <div className="flex items-center justify-between border-b border-line pb-4">
        <div>
          <h3 className="text-base font-semibold text-ink">Liens et expérience</h3>
          <p className="text-sm text-muted">Présentez votre parcours professionnel</p>
        </div>
        {!editing && (
          <Button type="button" variant="ghost" onClick={startEditing} className="text-sm">
            Modifier
          </Button>
        )}
      </div>

      {errors.server && (
        <p role="alert" className="mt-4 rounded-lg border border-red-200 bg-red-50 p-3 text-sm text-red-800">
          {errors.server}
        </p>
      )}

      {editing ? (
        <div className="mt-4 space-y-4">
          <Input
            id={`github-url-${profile.id}`}
            label="Profil GitHub (facultatif)"
            icon={Github}
            type="url"
            placeholder="https://github.com/votre-nom"
            value={form.githubUrl}
            onChange={handleChange('githubUrl')}
            error={errors.githubUrl}
            maxLength={2048}
            autoComplete="url"
          />
          <Input
            id={`linkedin-url-${profile.id}`}
            label="Profil LinkedIn (facultatif)"
            icon={Linkedin}
            type="url"
            placeholder="https://www.linkedin.com/in/votre-nom"
            value={form.linkedinUrl}
            onChange={handleChange('linkedinUrl')}
            error={errors.linkedinUrl}
            maxLength={2048}
            autoComplete="url"
          />
          <Input
            id={`experience-years-${profile.id}`}
            label="Années d’expérience (facultatif)"
            type="number"
            min="0"
            max="60"
            step="1"
            value={form.experienceYears}
            onChange={handleChange('experienceYears')}
            error={errors.experienceYears}
          />
          <div className="flex items-center justify-end gap-3 border-t border-line pt-4">
            <Button type="button" variant="ghost" onClick={() => setEditing(false)} className="text-sm">
              Annuler
            </Button>
            <Button
              type="button"
              variant="primary"
              loading={saving}
              disabled={!hasChanges || saving}
              onClick={handleSave}
              className="text-sm"
            >
              Enregistrer
            </Button>
          </div>
        </div>
      ) : (
        <dl className="mt-4 grid grid-cols-1 gap-4 sm:grid-cols-3">
          <div>
            <dt className="text-xs font-semibold text-muted">GitHub</dt>
            <dd className="mt-1 text-sm font-medium text-ink">
              {profile.githubUrl ? (
                <a
                  href={profile.githubUrl}
                  target="_blank"
                  rel="noreferrer"
                  className="inline-flex items-center gap-1 text-brand hover:underline"
                >
                  <Github className="h-4 w-4" aria-hidden="true" />
                  Ouvrir le profil
                  <ExternalLink className="h-3.5 w-3.5" aria-hidden="true" />
                </a>
              ) : <span className="italic text-muted">Non renseigné</span>}
            </dd>
          </div>
          <div>
            <dt className="text-xs font-semibold text-muted">LinkedIn</dt>
            <dd className="mt-1 text-sm font-medium text-ink">
              {profile.linkedinUrl ? (
                <a
                  href={profile.linkedinUrl}
                  target="_blank"
                  rel="noreferrer"
                  className="inline-flex items-center gap-1 text-brand hover:underline"
                >
                  <Linkedin className="h-4 w-4" aria-hidden="true" />
                  Ouvrir le profil
                  <ExternalLink className="h-3.5 w-3.5" aria-hidden="true" />
                </a>
              ) : <span className="italic text-muted">Non renseigné</span>}
            </dd>
          </div>
          <div>
            <dt className="text-xs font-semibold text-muted">Expérience</dt>
            <dd className="mt-1 text-sm font-medium text-ink">
              {profile.experienceYears === null || profile.experienceYears === undefined
                ? <span className="italic text-muted">Non renseignée</span>
                : `${profile.experienceYears} ${profile.experienceYears === 1 ? 'an' : 'ans'}`}
            </dd>
          </div>
        </dl>
      )}

      <div className="mt-5 border-t border-line pt-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex items-center gap-2">
            <FileText className="h-5 w-5 text-brand" aria-hidden="true" />
            <div>
              <p className="text-sm font-semibold text-ink">CV en PDF</p>
              <p className="text-xs text-muted">
                {profile.hasCv ? 'Enregistré, visible par les organisations connectées.' : 'Aucun CV ajouté.'}
              </p>
            </div>
          </div>
          <div className="flex flex-wrap gap-2">
            <input
              ref={fileInputRef}
              id={`cv-upload-${profile.id}`}
              type="file"
              accept=".pdf,application/pdf"
              className="sr-only"
              onChange={handleFileChange}
              disabled={cvBusy}
            />
            <Button
              type="button"
              variant="outline"
              onClick={() => fileInputRef.current?.click()}
              loading={cvAction === 'upload'}
              disabled={cvBusy}
              className="text-sm"
            >
              <Upload className="h-4 w-4" aria-hidden="true" />
              {profile.hasCv ? 'Remplacer' : 'Ajouter un CV'}
            </Button>
            {profile.hasCv && (
              <>
                <Button
                  type="button"
                  variant="outline"
                  onClick={handleDownload}
                  loading={cvAction === 'download'}
                  disabled={cvBusy}
                  className="text-sm"
                >
                  <Download className="h-4 w-4" aria-hidden="true" />
                  Télécharger
                </Button>
                <Button
                  type="button"
                  variant="ghost"
                  onClick={handleDeleteCv}
                  disabled={cvBusy}
                  loading={cvAction === 'delete'}
                  className="text-sm text-red-700 hover:bg-red-50"
                  aria-label="Supprimer le CV"
                >
                  <Trash2 className="h-4 w-4" aria-hidden="true" />
                </Button>
              </>
            )}
          </div>
        </div>
        <p className="mt-2 text-xs text-muted">PDF uniquement, taille maximale : 5 Mo.</p>
        {cvError && <p role="alert" className="mt-2 text-sm text-red-700">{cvError}</p>}
        {cvMessage && <p role="status" className="mt-2 text-sm text-green-700">{cvMessage}</p>}
      </div>
    </section>
  );
}
