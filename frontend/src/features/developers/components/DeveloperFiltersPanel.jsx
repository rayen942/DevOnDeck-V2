import { useState } from 'react';
import {
  ChevronDown,
  ChevronUp,
  Code2,
  Layers,
  Library,
  RotateCcw,
  SlidersHorizontal,
} from 'lucide-react';
import Card from '../../../shared/components/ui/Card.jsx';
import Button from '../../../shared/components/ui/Button.jsx';
import {
  DEVELOPER_FRAMEWORK_OPTIONS,
  DEVELOPER_LANGUAGE_OPTIONS,
  DEVELOPER_LIBRARY_OPTIONS,
} from '../../../shared/data/developerFilterOptions.js';

function FilterSection({ title, icon: Icon, options, selected, onToggle, idPrefix }) {
  const selectedCount = selected.length;

  return (
    <fieldset className="overflow-hidden rounded-xl border border-line bg-white shadow-sm">
      <legend className="sr-only">{title}</legend>
      <div className="flex items-center justify-between gap-2 border-b border-line/80 bg-canvas/55 px-3.5 py-2.5">
        <div className="flex min-w-0 items-center gap-2">
          <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-md bg-white text-brand ring-1 ring-brand/15">
            <Icon className="h-3.5 w-3.5" aria-hidden="true" />
          </span>
          <span className="truncate text-xs font-bold uppercase tracking-wide text-ink">
            {title}
          </span>
        </div>
        <div className="flex shrink-0 items-center gap-1.5">
          {selectedCount > 0 && (
            <span
              className="rounded-full bg-brand px-2 py-0.5 text-[11px] font-bold leading-none text-white"
              aria-label={`${selectedCount} sélectionné(s)`}
            >
              {selectedCount}
            </span>
          )}
          <span className="rounded-full border border-line bg-white px-2 py-0.5 text-[11px] font-medium leading-none text-muted">
            {options.length}
          </span>
        </div>
      </div>

      <div className="filter-list-scroll max-h-60 space-y-1 overflow-y-auto p-2">
        {options.map((option) => {
          const id = `${idPrefix}-${option.toLowerCase().replace(/[^a-z0-9]+/g, '-')}`;
          const checked = selected.includes(option);
          return (
            <label
              key={option}
              htmlFor={id}
              className={`flex cursor-pointer items-center gap-2.5 rounded-lg border px-2.5 py-1.5 text-sm transition ${
                checked
                  ? 'border-brand/25 bg-brand-soft/80 font-semibold text-brand-dark'
                  : 'border-transparent text-ink hover:border-line/80 hover:bg-canvas/50'
              }`}
            >
              <input
                id={id}
                type="checkbox"
                checked={checked}
                onChange={() => onToggle(option)}
                className="h-4 w-4 shrink-0 rounded border-line text-brand accent-brand focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand"
              />
              <span className="truncate">{option}</span>
            </label>
          );
        })}
      </div>
    </fieldset>
  );
}

export default function DeveloperFiltersPanel({
  selectedLanguages,
  selectedFrameworks,
  selectedLibraries,
  onToggleLanguage,
  onToggleFramework,
  onToggleLibrary,
  onReset,
  hasAnyFilterOrSearch,
}) {
  const [mobileOpen, setMobileOpen] = useState(false);
  const activeFilterCount =
    selectedLanguages.length + selectedFrameworks.length + selectedLibraries.length;

  return (
    <aside className="w-full lg:w-72 lg:shrink-0" aria-label="Filtres des développeurs">
      <div className="mb-3 flex items-center justify-between lg:hidden">
        <Button
          type="button"
          variant="outline"
          onClick={() => setMobileOpen((open) => !open)}
          aria-expanded={mobileOpen}
          aria-controls="developer-filters-content"
          className="w-full justify-between !rounded-xl !border-line !bg-white !px-4 !py-2.5 !text-sm !shadow-sm"
        >
          <span className="inline-flex items-center gap-2">
            <SlidersHorizontal className="h-4 w-4 text-brand" aria-hidden="true" />
            Filtres
            {activeFilterCount > 0 && (
              <span className="rounded-full bg-brand px-2 py-0.5 text-xs font-bold text-white">
                {activeFilterCount}
              </span>
            )}
          </span>
          {mobileOpen ? (
            <ChevronUp className="h-4 w-4" aria-hidden="true" />
          ) : (
            <ChevronDown className="h-4 w-4" aria-hidden="true" />
          )}
        </Button>
      </div>

      <Card
        id="developer-filters-content"
        className={`${mobileOpen ? 'block' : 'hidden'} overflow-hidden border-t-4 border-t-brand lg:sticky lg:top-6 lg:block`}
      >
        <div className="flex items-center justify-between gap-2 border-b border-line bg-gradient-to-b from-brand-soft/45 to-white px-4 py-3.5">
          <div className="flex min-w-0 items-center gap-2.5">
            <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-white text-brand shadow-sm ring-1 ring-brand/15">
              <SlidersHorizontal className="h-4 w-4" aria-hidden="true" />
            </span>
            <div className="min-w-0">
              <div className="flex items-center gap-2">
                <h2 className="text-sm font-bold text-ink">Filtres</h2>
                {activeFilterCount > 0 && (
                  <span
                    className="rounded-full bg-brand-soft px-2 py-0.5 text-[11px] font-bold leading-none text-brand"
                    aria-label={`${activeFilterCount} filtre(s) actif(s)`}
                  >
                    {activeFilterCount}
                  </span>
                )}
              </div>
              <p className="truncate text-xs text-muted">Affinez votre sélection</p>
            </div>
          </div>
          <button
            type="button"
            onClick={onReset}
            disabled={!hasAnyFilterOrSearch}
            className="inline-flex shrink-0 items-center gap-1 rounded-lg border border-transparent px-2 py-1 text-xs font-semibold text-brand transition hover:border-brand/20 hover:bg-brand-soft focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand disabled:cursor-not-allowed disabled:opacity-40"
          >
            <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
            Réinitialiser
          </button>
        </div>

        <div className="space-y-4 bg-canvas/25 p-3.5">
          <FilterSection
            title="Langages"
            icon={Code2}
            options={DEVELOPER_LANGUAGE_OPTIONS}
            selected={selectedLanguages}
            onToggle={onToggleLanguage}
            idPrefix="filter-lang"
          />

          <FilterSection
            title="Frameworks"
            icon={Layers}
            options={DEVELOPER_FRAMEWORK_OPTIONS}
            selected={selectedFrameworks}
            onToggle={onToggleFramework}
            idPrefix="filter-fw"
          />

          <FilterSection
            title="Bibliothèques"
            icon={Library}
            options={DEVELOPER_LIBRARY_OPTIONS}
            selected={selectedLibraries}
            onToggle={onToggleLibrary}
            idPrefix="filter-lib"
          />
        </div>
      </Card>
    </aside>
  );
}
