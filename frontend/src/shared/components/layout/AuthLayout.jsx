import { Briefcase, Code2, TrendingUp } from 'lucide-react';
import AuthCard from '../auth/AuthCard.jsx';
import Logo from './Logo.jsx';

const authIllustrationIcons = [Code2, Briefcase, TrendingUp];

export default function AuthLayout({
  mainClassName = '',
  cardClassName = '',
  children,
}) {
  return (
    <main
      className={`auth-main flex min-h-screen min-w-0 flex-col items-center justify-center px-4 py-10 ${mainClassName}`}
    >
      <div className="relative z-10 mb-8">
        <Logo />
      </div>
      <div className="auth-decoration-icons" aria-hidden="true">
        {authIllustrationIcons.map((Icon, index) => (
          <span
            key={index}
            className={`auth-decoration-icon auth-decoration-icon-${index + 1}`}
          >
            <Icon className="h-5 w-5" />
          </span>
        ))}
      </div>
      <AuthCard className={cardClassName}>{children}</AuthCard>
    </main>
  );
}
