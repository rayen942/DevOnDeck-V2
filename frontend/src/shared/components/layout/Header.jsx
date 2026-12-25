import { useEffect, useRef, useState } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { Menu, X } from 'lucide-react';
import Logo from './Logo.jsx';
import { buttonClasses } from '../ui/Button.jsx';
import { getAuthSession } from '../../../features/auth/api/authSession.js';
import LogoutButton from '../../../features/auth/components/LogoutButton.jsx';

const links = [
  { label: 'Fonctionnalités', hash: '#fonctionnalites' },
  { label: 'Comment ça marche', hash: '#comment-ca-marche' },
];

export default function Header() {
  const [open, setOpen] = useState(false);
  const menuButtonRef = useRef(null);
  const { pathname, search, hash } = useLocation();
  const session = getAuthSession();
  const isOrganisation = session?.role === 'ORGANISATION';
  const isDeveloper = session?.role === 'DEVELOPPEUR';

  useEffect(() => {
    setOpen(false);
  }, [pathname, search, hash]);

  useEffect(() => {
    if (!open) return undefined;

    const handleKeyDown = (event) => {
      if (event.key === 'Escape') {
        setOpen(false);
        menuButtonRef.current?.focus();
      }
    };

    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [open]);

  return (
    <header className="sticky top-0 z-50 border-b border-line bg-white/90 backdrop-blur">
      <div className="mx-auto flex h-16 max-w-[1128px] items-center justify-between px-4">
        <Logo />

        <nav className="hidden items-center gap-8 md:flex" aria-label="Navigation principale">
          {links.map((l) => (
            <Link
              key={l.hash}
              to={{ pathname: '/', hash: l.hash }}
              className="text-sm font-semibold text-muted transition hover:text-brand"
            >
              {l.label}
            </Link>
          ))}
        </nav>

        <div className="hidden items-center gap-3 md:flex">
          {isOrganisation && (
            <>
              <Link
                to="/organisation/dashboard"
                className="px-3 py-2 text-sm font-semibold text-brand hover:text-brand-dark"
              >
                Tableau de bord
              </Link>
              <Link
                to="/organisation/developpeurs"
                className="px-3 py-2 text-sm font-semibold text-brand hover:text-brand-dark"
              >
                Développeurs
              </Link>
              <Link to="/organisation/offres" className={buttonClasses('primary', '!px-5 !py-2 !text-sm')}>
                Mes offres
              </Link>
              <LogoutButton className={buttonClasses('outline', '!px-5 !py-2 !text-sm')} />
            </>
          )}
          {isDeveloper && (
            <>
              <Link
                to="/developpeur/dashboard"
                className="px-3 py-2 text-sm font-semibold text-brand hover:text-brand-dark"
              >
                Tableau de bord
              </Link>
              <Link
                to="/developpeur/profil"
                className="px-3 py-2 text-sm font-semibold text-brand hover:text-brand-dark"
              >
                Mon Profil
              </Link>
              <Link
                to="/developpeur/messages"
                className="px-3 py-2 text-sm font-semibold text-brand hover:text-brand-dark"
              >
                Messages
              </Link>
              <Link
                to="/developpeur/candidatures"
                className="px-3 py-2 text-sm font-semibold text-brand hover:text-brand-dark"
              >
                Candidatures
              </Link>
              <LogoutButton className={buttonClasses('outline', '!px-5 !py-2 !text-sm')} />
            </>
          )}
          {!session && (
            <>
              <Link
                to="/developpeur/profil"
                className="px-3 py-2 text-sm font-semibold text-brand hover:text-brand-dark"
              >
                Mon Profil
              </Link>
              <Link
                to="/developpeur/connexion"
                className={buttonClasses('outline', '!px-5 !py-2 !text-sm')}
              >
                Se connecter
              </Link>
              <Link
                to="/developpeur/inscription"
                className={buttonClasses('primary', '!px-5 !py-2 !text-sm')}
              >
                S’inscrire
              </Link>
            </>
          )}
        </div>

        <button
          ref={menuButtonRef}
          type="button"
          className="rounded-lg p-2 text-ink hover:bg-black/5 md:hidden"
          onClick={() => setOpen((o) => !o)}
          aria-expanded={open}
          aria-controls="mobile-primary-navigation"
          aria-label={open ? 'Fermer le menu' : 'Ouvrir le menu'}
        >
          {open ? <X className="h-6 w-6" /> : <Menu className="h-6 w-6" />}
        </button>
      </div>

      {open && (
        <div id="mobile-primary-navigation" className="border-t border-line bg-white px-4 pb-4 md:hidden">
          <nav className="flex flex-col py-2" aria-label="Navigation mobile">
            {links.map((l) => (
              <Link
                key={l.hash}
                to={{ pathname: '/', hash: l.hash }}
                onClick={() => setOpen(false)}
                className="py-3 text-base font-semibold text-ink"
              >
                {l.label}
              </Link>
            ))}
          </nav>
          <div className="flex flex-col gap-3">
            {isOrganisation && (
              <>
                <Link
                  to="/organisation/dashboard"
                  onClick={() => setOpen(false)}
                  className={buttonClasses('outline', '!text-brand')}
                >
                  Tableau de bord
                </Link>
                <Link
                  to="/organisation/developpeurs"
                  onClick={() => setOpen(false)}
                  className={buttonClasses('outline', '!text-brand')}
                >
                  Développeurs
                </Link>
                <Link to="/organisation/offres" onClick={() => setOpen(false)} className={buttonClasses('primary')}>
                  Mes offres
                </Link>
                <LogoutButton
                  className={buttonClasses('outline', 'w-full')}
                  onLogoutStart={() => setOpen(false)}
                />
              </>
            )}
            {isDeveloper && (
              <>
                <Link
                  to="/developpeur/dashboard"
                  onClick={() => setOpen(false)}
                  className={buttonClasses('outline', '!text-brand')}
                >
                  Tableau de bord
                </Link>
                <Link
                  to="/developpeur/profil"
                  onClick={() => setOpen(false)}
                  className={buttonClasses('outline', '!text-brand')}
                >
                  Mon Profil Développeur
                </Link>
                <Link
                  to="/developpeur/messages"
                  onClick={() => setOpen(false)}
                  className={buttonClasses('outline', '!text-brand')}
                >
                  Messages et notifications
                </Link>
                <Link
                  to="/developpeur/candidatures"
                  onClick={() => setOpen(false)}
                  className={buttonClasses('outline', '!text-brand')}
                >
                  Mes candidatures
                </Link>
                <LogoutButton
                  className={buttonClasses('outline', 'w-full')}
                  onLogoutStart={() => setOpen(false)}
                />
              </>
            )}
            {!session && (
              <>
                <Link
                  to="/developpeur/profil"
                  onClick={() => setOpen(false)}
                  className={buttonClasses('outline', '!text-brand')}
                >
                  Mon Profil Développeur
                </Link>
                <Link to="/developpeur/connexion" onClick={() => setOpen(false)} className={buttonClasses('outline')}>
                  Se connecter
                </Link>
                <Link to="/developpeur/inscription" onClick={() => setOpen(false)} className={buttonClasses('primary')}>
                  S’inscrire
                </Link>
              </>
            )}
          </div>
        </div>
      )}
    </header>
  );
}
