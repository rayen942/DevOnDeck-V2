import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { LogOut } from 'lucide-react';
import { logoutAuthSession } from '../api/authService.js';
import { buttonClasses } from '../../../shared/components/ui/Button.jsx';

export default function LogoutButton({ className, onLogoutStart }) {
  const navigate = useNavigate();
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleLogout = async () => {
    // ST-46 à ST-52 : termine la session côté serveur avant de revenir à l’accueil.
    setLoading(true);
    setError('');
    onLogoutStart?.();
    try {
      await logoutAuthSession();
      navigate('/', { replace: true });
    } catch (logoutError) {
      setError(logoutError.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="relative">
      <button
        type="button"
        onClick={handleLogout}
        disabled={loading}
        aria-busy={loading || undefined}
        className={
          className ||
          buttonClasses('outline', '!px-5 !py-2 !text-sm')
        }
      >
        <LogOut className="h-4 w-4" aria-hidden="true" />
        {loading ? 'Déconnexion…' : 'Déconnexion'}
      </button>
      {error && (
        <p
          role="alert"
          className="absolute right-0 top-full z-[60] mt-2 w-64 rounded-xl border border-red-200 bg-white p-3 text-sm font-medium text-red-700 shadow-lg"
        >
          {error}
        </p>
      )}
    </div>
  );
}
