import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import {
  ArrowUpDown,
  Briefcase,
  ChevronLeft,
  ChevronRight,
  Loader2,
  RefreshCw,
  RotateCcw,
  Search,
  Users,
  X,
} from 'lucide-react';
import Header from '../../../shared/components/layout/Header.jsx';
import Footer from '../../../shared/components/layout/Footer.jsx';
import Card from '../../../shared/components/ui/Card.jsx';
import Input from '../../../shared/components/ui/Input.jsx';
import Select from '../../../shared/components/ui/Select.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import DeveloperCard from '../components/DeveloperCard.jsx';
import DeveloperFiltersPanel from '../components/DeveloperFiltersPanel.jsx';
import ContactDeveloperDialog from '../../messages/components/ContactDeveloperDialog.jsx';
import { fetchAvailableDevelopers } from '../api/developerDirectoryService.js';
import { listOffres } from '../../offres/api/offresService.js';
import { DEVELOPER_LIBRARY_OPTIONS } from '../../../shared/data/developerFilterOptions.js';

const PAGE_SIZE = 12;
const DEBOUNCE_DELAY_MS = 400;
const LIBRARY_OPTIONS_LOWER = new Set(
  DEVELOPER_LIBRARY_OPTIONS.map((item) => item.toLowerCase()),
);

function parseListParam(value) {
  if (!value) return [];
  return value
    .split(',')
    .map((item) => item.trim())
    .filter(Boolean);
}

function parseInitialSkillFilters(searchParams) {
  const rawFrameworks = parseListParam(searchParams.get('frameworks'));
  const rawLibraries = parseListParam(searchParams.get('libraries'));
  const frameworks = [];
  const libraries = [...rawLibraries];

  for (const item of rawFrameworks) {
    if (LIBRARY_OPTIONS_LOWER.has(item.toLowerCase())) {
      if (!libraries.some((lib) => lib.toLowerCase() === item.toLowerCase())) {
        libraries.push(item);
      }
    } else if (!frameworks.some((fw) => fw.toLowerCase() === item.toLowerCase())) {
      frameworks.push(item);
    }
  }

  return { frameworks, libraries };
}

function parsePageParam(value) {
  const parsed = Number.parseInt(value ?? '0', 10);
  return Number.isNaN(parsed) || parsed < 0 ? 0 : parsed;
}

function parseSortParam(value) {
  return value === 'default' || value === 'match' ? value : 'match';
}

export default function DeveloppeursDisponibles() {
  const [searchParams, setSearchParams] = useSearchParams();

  const [searchInput, setSearchInput] = useState(() => searchParams.get('q') ?? '');
  const [selectedLanguages, setSelectedLanguages] = useState(() =>
    parseListParam(searchParams.get('languages')),
  );
  const [selectedFrameworks, setSelectedFrameworks] = useState(() =>
    parseInitialSkillFilters(searchParams).frameworks,
  );
  const [selectedLibraries, setSelectedLibraries] = useState(() =>
    parseInitialSkillFilters(searchParams).libraries,
  );
  const [selectedOfferId, setSelectedOfferId] = useState(() => searchParams.get('offerId') ?? '');
  const [sortMode, setSortMode] = useState(() => parseSortParam(searchParams.get('sort')));
  const [page, setPage] = useState(() => parsePageParam(searchParams.get('page')));

  const [offers, setOffers] = useState([]);
  const [offersLoading, setOffersLoading] = useState(true);
  const [offersError, setOffersError] = useState('');

  const [debouncedFilters, setDebouncedFilters] = useState(() => {
    const initialSkills = parseInitialSkillFilters(searchParams);
    return {
      q: (searchParams.get('q') ?? '').trim(),
      languages: parseListParam(searchParams.get('languages')),
      frameworks: initialSkills.frameworks,
      libraries: initialSkills.libraries,
      offerId: searchParams.get('offerId') ?? '',
      sort: parseSortParam(searchParams.get('sort')),
    };
  });

  const [reloadNonce, setReloadNonce] = useState(0);
  const [selectedDeveloper, setSelectedDeveloper] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [pageData, setPageData] = useState({
    content: [],
    page: 0,
    size: PAGE_SIZE,
    totalElements: 0,
    totalPages: 0,
    first: true,
    last: true,
  });

  const isFirstFilterSync = useRef(true);

  useEffect(() => {
    const controller = new AbortController();
    setOffersLoading(true);
    setOffersError('');
    listOffres({ signal: controller.signal })
      .then((loadedOffers) => {
        if (!controller.signal.aborted) {
          setOffers(Array.isArray(loadedOffers) ? loadedOffers : []);
        }
      })
      .catch((err) => {
        if (controller.signal.aborted || err?.name === 'AbortError') return;
        setOffersError(err?.message || 'Impossible de charger vos offres.');
      })
      .finally(() => {
        if (!controller.signal.aborted) {
          setOffersLoading(false);
        }
      });
    return () => controller.abort();
  }, []);

  useEffect(() => {
    const trimmedQuery = searchInput.trim();
    if (isFirstFilterSync.current) {
      isFirstFilterSync.current = false;
      return undefined;
    }

    const timeoutId = setTimeout(() => {
      setPage(0);
      setDebouncedFilters({
        q: trimmedQuery,
        languages: selectedLanguages,
        frameworks: selectedFrameworks,
        libraries: selectedLibraries,
        offerId: selectedOfferId,
        sort: sortMode,
      });
    }, DEBOUNCE_DELAY_MS);

    return () => clearTimeout(timeoutId);
  }, [searchInput, selectedLanguages, selectedFrameworks, selectedLibraries, selectedOfferId, sortMode]);

  useEffect(() => {
    const nextParams = new URLSearchParams();
    if (debouncedFilters.q) {
      nextParams.set('q', debouncedFilters.q);
    }
    if (debouncedFilters.languages.length > 0) {
      nextParams.set('languages', debouncedFilters.languages.join(','));
    }
    if (debouncedFilters.frameworks.length > 0) {
      nextParams.set('frameworks', debouncedFilters.frameworks.join(','));
    }
    if (debouncedFilters.libraries.length > 0) {
      nextParams.set('libraries', debouncedFilters.libraries.join(','));
    }
    if (debouncedFilters.offerId) {
      nextParams.set('offerId', debouncedFilters.offerId);
      if (debouncedFilters.sort !== 'match') {
        nextParams.set('sort', debouncedFilters.sort);
      }
    }
    if (page > 0) {
      nextParams.set('page', String(page));
    }
    setSearchParams(nextParams, { replace: true });
  }, [debouncedFilters, page, setSearchParams]);

  const loadDevelopers = useCallback(async (filters, targetPage, signal) => {
    setLoading(true);
    setError('');
    try {
      const combinedFrameworksAndLibraries = Array.from(
        new Set([...filters.frameworks, ...filters.libraries]),
      );
      const data = await fetchAvailableDevelopers({
        q: filters.q,
        languages: filters.languages,
        frameworks: combinedFrameworksAndLibraries,
        offerId: filters.offerId || null,
        sort: filters.offerId ? filters.sort : '',
        page: targetPage,
        size: PAGE_SIZE,
        signal,
      });
      if (!signal?.aborted) {
        setPageData(data);
      }
    } catch (err) {
      if (signal?.aborted || err?.name === 'AbortError') return;
      setError(err?.message || 'Une erreur est survenue lors du chargement.');
    } finally {
      if (!signal?.aborted) {
        setLoading(false);
      }
    }
  }, []);

  useEffect(() => {
    const controller = new AbortController();
    loadDevelopers(debouncedFilters, page, controller.signal);
    return () => controller.abort();
  }, [debouncedFilters, page, reloadNonce, loadDevelopers]);

  const toggleItem = (setter) => (value) => {
    setter((current) =>
      current.includes(value) ? current.filter((item) => item !== value) : [...current, value],
    );
  };

  const handleOfferChange = (event) => {
    const nextOfferId = event.target.value;
    setSelectedOfferId(nextOfferId);
    if (nextOfferId) {
      setSortMode('match');
    }
  };

  const handleClearSearch = () => {
    setSearchInput('');
  };

  const handleResetAll = () => {
    setSearchInput('');
    setSelectedLanguages([]);
    setSelectedFrameworks([]);
    setSelectedLibraries([]);
    setSelectedOfferId('');
    setSortMode('match');
    setPage(0);
  };

  const handleRetry = () => {
    setReloadNonce((current) => current + 1);
  };

  const handlePrevious = () => {
    if (!loading && !pageData.first && page > 0) {
      setPage((current) => current - 1);
    }
  };

  const handleNext = () => {
    if (!loading && !pageData.last) {
      setPage((current) => current + 1);
    }
  };

  const hasActiveFilters = useMemo(
    () =>
      Boolean(debouncedFilters.q) ||
      debouncedFilters.languages.length > 0 ||
      debouncedFilters.frameworks.length > 0 ||
      debouncedFilters.libraries.length > 0,
    [debouncedFilters],
  );

  const hasAnyPendingFilterOrSearch =
    Boolean(searchInput.trim()) ||
    selectedLanguages.length > 0 ||
    selectedFrameworks.length > 0 ||
    selectedLibraries.length > 0 ||
    Boolean(selectedOfferId);

  const totalDevelopers = pageData.totalElements;
  const totalPages = Math.max(pageData.totalPages, 1);
  const currentPageDisplay = pageData.page + 1;
  const hasExistingResults = pageData.content.length > 0;

  return (
    <div className="flex min-h-screen flex-col bg-canvas text-ink">
      <Header />

      <main className="mx-auto w-full max-w-[1128px] flex-1 px-4 py-10">
        <div className="mb-8 flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
          <div>
            <p className="text-sm font-semibold uppercase tracking-wide text-brand">
              Espace organisation
            </p>
            <h1 className="mt-1 text-3xl font-extrabold tracking-tight text-ink">
              Développeurs disponibles
            </h1>
            <p className="mt-2 text-sm text-muted">
              Recherchez, filtrez et comparez les développeurs avec vos offres d’emploi.
            </p>
          </div>

          <div className="flex items-center gap-3 self-start sm:self-auto">
            {loading && hasExistingResults && (
              <span
                className="inline-flex items-center gap-1.5 text-xs font-medium text-muted"
                role="status"
              >
                <Loader2 className="h-3.5 w-3.5 animate-spin text-brand" aria-hidden="true" />
                Mise à jour...
              </span>
            )}
            {!error && (
              <div className="inline-flex items-center gap-2 rounded-full border border-line bg-white px-4 py-2 text-sm font-semibold text-ink shadow-sm">
                <Users className="h-4 w-4 text-brand" aria-hidden="true" />
                <span>
                  {totalDevelopers}{' '}
                  {totalDevelopers > 1 ? 'développeurs trouvés' : 'développeur trouvé'}
                </span>
              </div>
            )}
          </div>
        </div>

        <div className="mb-6 grid grid-cols-1 gap-4 md:grid-cols-12">
          <div className={selectedOfferId ? 'md:col-span-5' : 'md:col-span-7'}>
            <Input
              id="developer-search"
              label="Rechercher par compétence"
              type="search"
              icon={Search}
              value={searchInput}
              onChange={(event) => setSearchInput(event.target.value)}
              placeholder="Ex. Java, React, Spring Boot..."
              maxLength={100}
              rightSlot={
                searchInput ? (
                  <button
                    type="button"
                    onClick={handleClearSearch}
                    aria-label="Effacer la recherche"
                    className="rounded-lg p-1.5 text-muted transition hover:bg-black/5 hover:text-ink focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand"
                  >
                    <X className="h-4 w-4" aria-hidden="true" />
                  </button>
                ) : null
              }
            />
          </div>

          <div className={selectedOfferId ? 'md:col-span-4' : 'md:col-span-5'}>
            <Select
              id="compare-offer"
              label="Comparer avec une offre"
              icon={Briefcase}
              value={selectedOfferId}
              onChange={handleOfferChange}
              disabled={offersLoading}
            >
              <option value="">Aucune</option>
              {offers.map((offer) => (
                <option key={offer.id} value={String(offer.id)}>
                  {offer.title}
                </option>
              ))}
            </Select>
            {!offersLoading && !offersError && offers.length === 0 && (
              <p className="mt-1.5 text-xs text-muted">
                Vous n’avez encore aucune offre publiée.{' '}
                <Link
                  to="/organisation/offres"
                  className="font-semibold text-brand underline hover:text-brand-dark"
                >
                  Publier une offre
                </Link>
              </p>
            )}
            {offersError && (
              <p className="mt-1.5 text-xs text-red-700" role="alert">
                {offersError}
              </p>
            )}
          </div>

          {selectedOfferId && (
            <div className="md:col-span-3">
              <Select
                id="sort-developers"
                label="Trier par"
                icon={ArrowUpDown}
                value={sortMode}
                onChange={(event) => setSortMode(event.target.value)}
              >
                <option value="match">Meilleure correspondance</option>
                <option value="default">Pertinence</option>
              </Select>
            </div>
          )}
        </div>

        {(selectedLanguages.length > 0 ||
          selectedFrameworks.length > 0 ||
          selectedLibraries.length > 0) && (
          <div className="mb-6 flex flex-wrap items-center gap-2" aria-label="Filtres actifs">
            {selectedLanguages.map((language) => (
              <button
                key={`chip-lang-${language}`}
                type="button"
                onClick={() => toggleItem(setSelectedLanguages)(language)}
                aria-label={`Retirer le filtre langage ${language}`}
                className="inline-flex items-center gap-1.5 rounded-full bg-brand-soft px-3 py-1 text-xs font-semibold text-brand transition hover:bg-brand/15 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand"
              >
                <span>{language}</span>
                <X className="h-3.5 w-3.5" aria-hidden="true" />
              </button>
            ))}
            {selectedFrameworks.map((framework) => (
              <button
                key={`chip-fw-${framework}`}
                type="button"
                onClick={() => toggleItem(setSelectedFrameworks)(framework)}
                aria-label={`Retirer le filtre framework ${framework}`}
                className="inline-flex items-center gap-1.5 rounded-full bg-brand-soft px-3 py-1 text-xs font-semibold text-brand transition hover:bg-brand/15 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand"
              >
                <span>{framework}</span>
                <X className="h-3.5 w-3.5" aria-hidden="true" />
              </button>
            ))}
            {selectedLibraries.map((library) => (
              <button
                key={`chip-lib-${library}`}
                type="button"
                onClick={() => toggleItem(setSelectedLibraries)(library)}
                aria-label={`Retirer le filtre bibliothèque ${library}`}
                className="inline-flex items-center gap-1.5 rounded-full bg-brand-soft px-3 py-1 text-xs font-semibold text-brand transition hover:bg-brand/15 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand"
              >
                <span>{library}</span>
                <X className="h-3.5 w-3.5" aria-hidden="true" />
              </button>
            ))}
            <button
              type="button"
              onClick={handleResetAll}
              className="inline-flex items-center gap-1 rounded-full border border-line bg-white px-3 py-1 text-xs font-semibold text-muted transition hover:border-brand hover:text-brand focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand"
            >
              <RotateCcw className="h-3 w-3" aria-hidden="true" />
              Réinitialiser
            </button>
          </div>
        )}

        <div className="flex flex-col gap-6 lg:flex-row lg:items-start">
          <DeveloperFiltersPanel
            selectedLanguages={selectedLanguages}
            selectedFrameworks={selectedFrameworks}
            selectedLibraries={selectedLibraries}
            onToggleLanguage={toggleItem(setSelectedLanguages)}
            onToggleFramework={toggleItem(setSelectedFrameworks)}
            onToggleLibrary={toggleItem(setSelectedLibraries)}
            onReset={handleResetAll}
            hasAnyFilterOrSearch={hasAnyPendingFilterOrSearch}
          />

          <section className="min-w-0 flex-1" aria-label="Liste des développeurs">
            {loading && !hasExistingResults && (
              <Card
                className="flex flex-col items-center justify-center gap-3 p-12 text-center"
                role="status"
              >
                <Loader2 className="h-8 w-8 animate-spin text-brand" aria-hidden="true" />
                <p className="text-sm font-medium text-muted">Chargement des développeurs...</p>
              </Card>
            )}

            {!loading && error && (
              <Card
                className="flex flex-col items-center justify-center gap-4 p-10 text-center"
                role="alert"
              >
                <p className="max-w-md text-sm font-medium text-red-700">{error}</p>
                <Button type="button" variant="outline" onClick={handleRetry}>
                  <RefreshCw className="h-4 w-4" aria-hidden="true" />
                  Réessayer
                </Button>
              </Card>
            )}

            {!loading && !error && !hasExistingResults && hasActiveFilters && (
              <Card className="flex flex-col items-center justify-center gap-4 p-12 text-center">
                <p className="text-lg font-bold text-ink">Aucun résultat</p>
                <p className="max-w-md text-sm text-muted">
                  Essayez d’autres mots-clés ou retirez certains filtres pour élargir votre recherche.
                </p>
                <Button type="button" variant="outline" onClick={handleResetAll}>
                  Effacer la recherche
                </Button>
              </Card>
            )}

            {!loading && !error && !hasExistingResults && !hasActiveFilters && (
              <Card className="p-12 text-center">
                <p className="text-base font-medium text-muted">
                  Aucun développeur disponible pour le moment.
                </p>
              </Card>
            )}

            {!error && hasExistingResults && (
              <>
                <div
                  className={`grid grid-cols-1 gap-6 md:grid-cols-2 transition-opacity ${
                    loading ? 'opacity-60' : 'opacity-100'
                  }`}
                >
                  {pageData.content.map((developer) => (
                    <DeveloperCard
                      key={developer.profileId ?? developer.developerId}
                      developer={developer}
                      onContact={setSelectedDeveloper}
                    />
                  ))}
                </div>

                <div className="mt-8 flex flex-col items-center justify-between gap-4 border-t border-line pt-6 sm:flex-row">
                  <p className="text-sm text-muted">
                    Page <span className="font-semibold text-ink">{currentPageDisplay}</span> sur{' '}
                    <span className="font-semibold text-ink">{totalPages}</span>
                  </p>

                  <div className="flex items-center gap-3">
                    <Button
                      type="button"
                      variant="outline"
                      onClick={handlePrevious}
                      disabled={loading || pageData.first}
                      className="!px-4 !py-2 !text-sm"
                    >
                      <ChevronLeft className="h-4 w-4" aria-hidden="true" />
                      Précédent
                    </Button>
                    <Button
                      type="button"
                      variant="outline"
                      onClick={handleNext}
                      disabled={loading || pageData.last}
                      className="!px-4 !py-2 !text-sm"
                    >
                      Suivant
                      <ChevronRight className="h-4 w-4" aria-hidden="true" />
                    </Button>
                  </div>
                </div>
              </>
            )}
          </section>
        </div>
      </main>

      <Footer />
      <ContactDeveloperDialog
        developer={selectedDeveloper}
        onClose={() => setSelectedDeveloper(null)}
      />
    </div>
  );
}
