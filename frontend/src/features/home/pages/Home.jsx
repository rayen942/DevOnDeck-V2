import { useEffect } from 'react';
import { Link, useLocation } from 'react-router-dom';
import {
  ArrowRight,
  Code2,
  Coffee,
  Database,
  Layers,
  MessageSquare,
  Percent,
  Search,
  Server,
  Smartphone,
  UserPlus,
} from 'lucide-react';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import Card from '../../../shared/components/ui/Card.jsx';
import { buttonClasses } from '../../../shared/components/ui/Button.jsx';

const benefits = [
  {
    icon: Layers,
    title: 'Un profil structuré',
    text: 'Vos cinq langages principaux, vos frameworks et vos bibliothèques, présentés de façon claire et comparable.',
  },
  {
    icon: Percent,
    title: 'Un matching automatique',
    text: 'Les compétences d’un profil sont comparées à celles d’une offre : un pourcentage de correspondance s’affiche.',
  },
  {
    icon: MessageSquare,
    title: 'Un contact direct',
    text: 'Les organisations écrivent directement aux candidats par message ou notification, sans intermédiaire.',
  },
];

const steps = [
  { icon: UserPlus, title: 'Créez votre profil', text: 'Inscrivez-vous et renseignez vos langages, compétences et biographie.' },
  { icon: Search, title: 'Soyez repéré', text: 'Les organisations recherchent et filtrent les développeurs par compétences.' },
  { icon: Layers, title: 'Valorisez vos compétences', text: 'Présentez clairement vos langages, frameworks et bibliothèques.' },
];

const skills = [
  { name: 'React', icon: Code2, color: 'border-sky-200 bg-sky-50 text-sky-700' },
  { name: 'Spring Boot', icon: Server, color: 'border-emerald-200 bg-emerald-50 text-emerald-800' },
  { name: 'PostgreSQL', icon: Database, color: 'border-indigo-200 bg-indigo-50 text-indigo-700' },
  { name: 'Flutter', icon: Smartphone, color: 'border-cyan-200 bg-cyan-50 text-cyan-800' },
  { name: 'Java', icon: Coffee, color: 'border-amber-200 bg-amber-50 text-amber-800' },
];

export default function Home() {
  const { hash } = useLocation();

  useEffect(() => {
    if (hash) {
      const behavior = window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth';
      document.getElementById(hash.slice(1))?.scrollIntoView({ behavior });
    } else {
      window.scrollTo({ top: 0 });
    }
  }, [hash]);

  return (
    <div className="flex min-h-screen flex-col">
      <Header />

      <main className="flex-1">
        {/* Accroche */}
        <section className="bg-gradient-to-b from-brand-soft to-canvas">
          <div className="mx-auto grid max-w-[1128px] items-center gap-12 px-4 py-16 lg:grid-cols-2 lg:py-24">
            <div>
              <p className="mb-4 inline-flex rounded-full bg-white px-4 py-1.5 text-sm font-semibold text-brand shadow-sm">
                Web et mobile
              </p>
              <h1 className="text-4xl font-extrabold leading-tight tracking-tight sm:text-5xl">
                Trouvez les développeurs qui correspondent à vos besoins, ou l’opportunité qui
                vous correspond.
              </h1>
              <p className="mt-6 max-w-xl text-lg leading-relaxed text-muted">
                DevOnDeck met en relation développeurs et organisations selon leurs compétences
                techniques, avec un pourcentage de correspondance calculé automatiquement.
              </p>
              <div className="mt-8 flex flex-col gap-3 sm:flex-row">
                <Link to="/developpeur/inscription" className={buttonClasses('primary')}>
                  Je suis développeur
                  <ArrowRight className="h-5 w-5" aria-hidden="true" />
                </Link>
                <Link to="/organisation/inscription" className={buttonClasses('outline')}>
                  Je suis une organisation
                </Link>
              </div>
            </div>

            {/* Illustration : carte profil + badge de matching */}
            <div
              className="developer-card-stage relative mx-auto mb-12 w-full max-w-[340px]"
              aria-hidden="true"
            >
              <Card className="developer-profile-card relative overflow-hidden p-0">
                <div className="developer-card-cover relative h-[68px] overflow-hidden bg-gradient-to-br from-brand-dark via-brand to-[#2587C9]">
                  <span className="developer-cover-orb developer-cover-orb-one" />
                  <span className="developer-cover-orb developer-cover-orb-two" />
                  <div className="absolute inset-0 flex items-center justify-between px-4">
                    <div className="flex items-center gap-2.5 text-white">
                      <span className="flex h-8 w-8 items-center justify-center rounded-lg border border-white/20 bg-white/10">
                        <Code2 className="h-4 w-4" aria-hidden="true" />
                      </span>
                      <span className="text-xs font-bold tracking-[0.12em]">DevOnDeck</span>
                    </div>
                    <span className="rounded-full border border-white/20 bg-white/10 px-2.5 py-1 text-[10px] font-bold uppercase tracking-[0.12em] text-white/90">
                      Profil
                    </span>
                  </div>
                </div>
                <div className="px-5 pb-5">
                  <div className="flex items-end gap-3">
                    <div className="developer-avatar flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl border-[3px] border-white bg-gradient-to-br from-brand to-[#48B4E8] text-sm font-extrabold tracking-wider text-white shadow-md">
                      <Code2 className="h-5 w-5" aria-hidden="true" />
                    </div>
                    <div className="min-w-0 flex-1 pb-1">
                      <p className="text-sm font-extrabold leading-tight">Développeur Full Stack</p>
                    </div>
                    <span className="mb-1 inline-flex shrink-0 items-center gap-1.5 rounded-full bg-emerald-50 px-2 py-1 text-[10px] font-bold text-emerald-700">
                      <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" />
                      Disponible
                    </span>
                  </div>
                  <div className="mt-3 flex flex-wrap gap-1">
                    {skills.map(({ name, icon: Icon, color }) => (
                      <span
                        key={name}
                        className={`inline-flex items-center gap-1 rounded-full border px-2 py-0.5 text-xs font-semibold ${color}`}
                      >
                        <Icon className="h-3 w-3" aria-hidden="true" />
                        {name}
                      </span>
                    ))}
                  </div>
                  <div className="mt-3 rounded-xl border border-brand/10 bg-canvas/70 p-2">
                    <div className="mb-1 flex items-center justify-between text-sm font-semibold">
                      <span className="flex items-center gap-1.5 text-muted">
                        <Percent className="h-4 w-4 text-brand" aria-hidden="true" />
                        Exemple de correspondance
                      </span>
                      <span className="rounded-full bg-brand-soft px-2 py-0.5 text-sm font-extrabold text-brand">
                        87 %
                      </span>
                    </div>
                    <div
                      className="h-2 overflow-hidden rounded-full bg-brand/10"
                      role="progressbar"
                      aria-label="Exemple indicatif de correspondance avec l’offre"
                      aria-valuemin="0"
                      aria-valuemax="100"
                      aria-valuenow="87"
                    >
                      <div className="developer-match-bar h-full w-[87%] rounded-full bg-gradient-to-r from-brand via-sky-500 to-cyan-400" />
                    </div>
                    <p className="mt-1 text-xs font-medium text-muted">Score indicatif basé sur les compétences</p>
                  </div>
                </div>
              </Card>
              <Card className="developer-message-card absolute -bottom-10 right-0 flex items-center gap-3 px-4 py-3 sm:-right-8">
                <span className="flex h-10 w-10 items-center justify-center rounded-full bg-brand-soft text-brand">
                  <MessageSquare className="h-5 w-5" />
                </span>
                <div>
                  <p className="text-sm font-bold">Nouveau message</p>
                  <p className="text-xs text-muted">Une organisation vous a contacté</p>
                </div>
              </Card>
            </div>
          </div>
        </section>

        {/* Bénéfices */}
        <section id="fonctionnalites" className="mx-auto max-w-[1128px] scroll-mt-20 px-4 py-20">
          <h2 className="text-3xl font-extrabold tracking-tight">Pourquoi DevOnDeck ?</h2>
          <p className="mt-3 max-w-2xl text-lg text-muted">
            Une plateforme dédiée aux profils techniques, plutôt que des CV lus un par un.
          </p>
          <div className="mt-10 grid gap-6 md:grid-cols-3">
            {benefits.map(({ icon: Icon, title, text }) => (
              <Card key={title} className="p-7 transition hover:-translate-y-1">
                <span className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-soft text-brand">
                  <Icon className="h-6 w-6" aria-hidden="true" />
                </span>
                <h3 className="mt-5 text-xl font-bold">{title}</h3>
                <p className="mt-2 leading-relaxed text-muted">{text}</p>
              </Card>
            ))}
          </div>
        </section>

        {/* Comment ça marche */}
        <section id="comment-ca-marche" className="scroll-mt-20 bg-white">
          <div className="mx-auto max-w-[1128px] px-4 py-20">
            <h2 className="text-3xl font-extrabold tracking-tight">Comment ça marche</h2>
            <ol className="mt-10 grid gap-8 md:grid-cols-3">
              {steps.map(({ icon: Icon, title, text }, i) => (
                <li key={title} className="relative">
                  <div className="flex items-center gap-3">
                    <span className="flex h-10 w-10 items-center justify-center rounded-full bg-brand text-lg font-bold text-white">
                      {i + 1}
                    </span>
                    <Icon className="h-6 w-6 text-brand" aria-hidden="true" />
                  </div>
                  <h3 className="mt-4 text-xl font-bold">{title}</h3>
                  <p className="mt-2 leading-relaxed text-muted">{text}</p>
                </li>
              ))}
            </ol>
          </div>
        </section>

        {/* Appel à l'action */}
        <section className="mx-auto max-w-[1128px] px-4 py-20">
          <div className="rounded-3xl bg-gradient-to-br from-brand-dark to-brand p-10 text-center text-white sm:p-14">
            <h2 className="text-3xl font-extrabold sm:text-4xl">Prêt à démarrer avec DevOnDeck ?</h2>
            <p className="mx-auto mt-4 max-w-xl text-lg text-white/85">
              Créez votre profil développeur ou votre espace organisation en quelques minutes.
            </p>
            <div className="mt-8 flex flex-col justify-center gap-3 sm:flex-row">
              <Link
                to="/developpeur/inscription"
                className="inline-flex items-center justify-center gap-2 rounded-full bg-white px-8 py-3 text-base font-semibold text-brand transition hover:bg-brand-soft"
              >
                Créer mon profil développeur
                <ArrowRight className="h-5 w-5" aria-hidden="true" />
              </Link>
              <Link
                to="/organisation/inscription"
                className="inline-flex items-center justify-center gap-2 rounded-full border border-white/60 px-8 py-3 text-base font-semibold text-white transition hover:bg-white/10"
              >
                Créer mon espace organisation
                <ArrowRight className="h-5 w-5" aria-hidden="true" />
              </Link>
            </div>
          </div>
        </section>
      </main>

      <Footer />
    </div>
  );
}
