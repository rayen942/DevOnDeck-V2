import { Link } from 'react-router-dom';

export default function LoginRoleSelector({ role }) {
  const isOrganisation = role === 'ORGANISATION';

  return (
    <div className="mb-6">
      <p id="login-role-label" className="mb-2 text-sm font-semibold text-ink">
        Se connecter en tant que
      </p>
      <nav
        aria-labelledby="login-role-label"
        className="grid grid-cols-2 gap-1 rounded-xl border border-line bg-canvas p-1"
      >
        <Link
          to="/developpeur/connexion"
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
          to="/organisation/connexion"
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
