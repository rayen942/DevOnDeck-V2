import { apiRequest } from './apiClient.js';
import {
  DEVELOPER_FRAMEWORK_OPTIONS,
  DEVELOPER_LANGUAGE_OPTIONS,
  DEVELOPER_LIBRARY_OPTIONS,
} from '../data/developerFilterOptions.js';
import { ORGANISATION_SECTORS, TUNISIAN_CITIES } from '../data/organisationOptions.js';

export function getFallbackReferenceOptions() {
  return {
    organisationSectors: ORGANISATION_SECTORS,
    tunisianCities: TUNISIAN_CITIES,
    languages: DEVELOPER_LANGUAGE_OPTIONS,
    frameworks: DEVELOPER_FRAMEWORK_OPTIONS,
    libraries: DEVELOPER_LIBRARY_OPTIONS,
  };
}

export async function fetchReferenceOptions({ signal } = {}) {
  try {
    const payload = await apiRequest('/api/reference-options', {
      auth: false,
      signal,
      fallbackMessage: 'Impossible de charger les listes de référence.',
    });
    if (!payload) return getFallbackReferenceOptions();
    return {
      organisationSectors:
        Array.isArray(payload.organisationSectors) && payload.organisationSectors.length > 0
          ? payload.organisationSectors
          : ORGANISATION_SECTORS,
      tunisianCities:
        Array.isArray(payload.tunisianCities) && payload.tunisianCities.length > 0
          ? payload.tunisianCities
          : TUNISIAN_CITIES,
      languages:
        Array.isArray(payload.languages) && payload.languages.length > 0
          ? payload.languages
          : DEVELOPER_LANGUAGE_OPTIONS,
      frameworks:
        Array.isArray(payload.frameworks) && payload.frameworks.length > 0
          ? payload.frameworks
          : DEVELOPER_FRAMEWORK_OPTIONS,
      libraries:
        Array.isArray(payload.libraries) && payload.libraries.length > 0
          ? payload.libraries
          : DEVELOPER_LIBRARY_OPTIONS,
      offerSkillSuggestions: Array.isArray(payload.offerSkillSuggestions)
        ? payload.offerSkillSuggestions
        : undefined,
    };
  } catch (error) {
    if (signal?.aborted || error?.name === 'AbortError') {
      throw error;
    }
    return getFallbackReferenceOptions();
  }
}
