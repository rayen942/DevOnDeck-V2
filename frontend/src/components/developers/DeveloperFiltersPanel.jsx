import { useState } from 'react';
import { ChevronDown, ChevronUp, RotateCcw, SlidersHorizontal } from 'lucide-react';
import Card from '../../shared/components/ui/Card.jsx';
import Button from '../../shared/components/ui/Button.jsx';
import {
  DEVELOPER_FRAMEWORK_OPTIONS,
  DEVELOPER_LANGUAGE_OPTIONS,
} from '../../shared/data/developerFilterOptions.js';

function FilterSection({ title, options, selected, onToggle, idPrefix }) {
  return (
    <fieldset className="border-t border-line pt-4 first:border-t-0 first:pt-0">
      <legend className="mb-3 text-sm font-bold text-ink">{title}</legend>
      <div className="max-h-56 space-y-2 overflow-y-auto pr-1">
        {options.map((option) => {
          const id = `${idPrefix}-${option.toLowerCase().replace(/[^a-z0-9]+/g, '-')}`;
          const checked = selected.includes(option);
          return (
            <label
              key={option}
              htmlFor={id}
              className="flex cursor-pointer items-center gap-2.5 rounded-lg px-2 py-1 text-sm text-ink transition hover:bg-brand-soft/60"
            >
              <input
                id={id}
                type="checkbox"
                checked={checked}
                onChange={() => onToggle(option)}
                className="h-4 w-4 rounded border-line text-brand accent-brand focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand"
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
  onToggleLanguage,
  onToggleFramework,
  onReset,
  hasAnyFilterOrSearch,
}) {
  const [mobileOpen, setMobileOpen] = useState(false);
  const activeFilterCount = selectedLanguages.length + selectedFrameworks.length;

  return (
    <aside className="w-full lg:w-72 lg:shrink-0" aria-label="Filtres des développeurs">
      <div className="mb-3 flex items-center justify-between lg:hidden">
        <Button
          type="button"
          variant="outline"
          onClick={() => setMobileOpen((open) => !open)}
          aria-expanded={mobileOpen}
          aria-controls="developer-filters-content"
          className="w-full justify-between !px-4 !py-2.5 !text-sm"
        >
          <span className="inline-flex items-center gap-2">
            <SlidersHorizontal className="h-4 w-4" aria-hidden="true" />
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
        className={`${mobileOpen ? 'block' : 'hidden'} p-5 lg:block`}
      >
        <div className="mb-4 flex items-center justify-between border-b border-line pb-3">
          <div className="flex items-center gap-2">
            <SlidersHorizontal className="h-4 w-4 text-brand" aria-hidden="true" />
            <h2 className="text-base font-bold text-ink">Filtres</h2>
            {activeFilterCount > 0 && (
              <span
                className="rounded-full bg-brand-soft px-2 py-0.5 text-xs font-bold text-brand"
                aria-label={`${activeFilterCount} filtre(s) actif(s)`}
              >
                {activeFilterCount}
              </span>
            )}
          </div>
          <button
            type="button"
            onClick={onReset}
            disabled={!hasAnyFilterOrSearch}
            className="inline-flex items-center gap-1 rounded-lg px-2 py-1 text-xs font-semibold text-brand transition hover:bg-brand-soft focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand disabled:cursor-not-allowed disabled:opacity-40"
          >
            <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
            Réinitialiser
          </button>
        </div>

        <div className="space-y-5">
          <FilterSection
            title="Langages"
            options={DEVELOPER_LANGUAGE_OPTIONS}
            selected={selectedLanguages}
            onToggle={onToggleLanguage}
            idPrefix="filter-lang"
          />

          <FilterSection
            title="Frameworks et bibliothèques"
            options={DEVELOPER_FRAMEWORK_OPTIONS}
            selected={selectedFrameworks}
            onToggle={onToggleFramework}
            idPrefix="filter-fw"
          />
        </div>
      </Card>
    </aside>
  );
}
