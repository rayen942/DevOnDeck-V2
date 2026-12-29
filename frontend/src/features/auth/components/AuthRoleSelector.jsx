import { Link } from 'react-router-dom';

export default function AuthRoleSelector({ role, mode = 'login' }) {
  const isOrganisation = role === 'ORGANISATION';
  const isSignup = mode === 'signup';
  const roleLabel = isSignup ? 'S’inscrire en tant que' : 'Se connecter en tant que';
  const rolePath = isSignup ? 'inscription' : 'connexion';
  const labelId = `${mode}-role-label`;

  return (
    <div className="mb-6">
      <p id={labelId} className="mb-2 text-sm font-semibold text-ink">
        {roleLabel}
      </p>
      <nav
        aria-labelledby={labelId}
        className="grid grid-cols-2 gap-1 rounded-xl border border-line bg-canvas p-1"
      >
        <Link
          to={`/developpeur/${rolePath}`}
          aria-current={!isOrganisation ? 'page' : undefined}
          className={`rounded-lg px-3 py-2 text-center text-sm font-semibold transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand ${
            !isOrganisation
              ? 'bg-white text-brand shadow-sm'
              : 'text-muted hover:text-ink'
          }`}
        >
          Développeur
        </Link>
        <Link
          to={`/organisation/${rolePath}`}
          aria-current={isOrganisation ? 'page' : undefined}
          className={`rounded-lg px-3 py-2 text-center text-sm font-semibold transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand ${
            isOrganisation
              ? 'bg-white text-brand shadow-sm'
              : 'text-muted hover:text-ink'
          }`}
        >
          Organisation
        </Link>
      </nav>
    </div>
  );
}
