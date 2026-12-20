export function validateTitle(title) {
  if (!title || !title.trim()) {
    return 'Le titre professionnel est obligatoire.';
  }
  if (title.trim().length > 100) {
    return 'Le titre professionnel ne doit pas dépasser 100 caractères.';
  }
  return '';
}

export function validateCity(city) {
  if (city && city.trim().length > 100) {
    return 'La ville ne doit pas dépasser 100 caractères.';
  }
  return '';
}

export function validateProfileUrl(value, label) {
  if (!value || !value.trim()) return '';

  try {
    const url = new URL(value.trim());
    const expectedHost = label === 'GitHub' ? 'github.com' : 'linkedin.com';
    const hostMatches =
      url.hostname === expectedHost || url.hostname.endsWith(`.${expectedHost}`);
    if (!['http:', 'https:'].includes(url.protocol) || !hostMatches) {
      return `Saisissez une URL complète vers un profil ${label}.`;
    }
  } catch {
    return `Saisissez une URL complète vers un profil ${label}.`;
  }
  return '';
}

export function validateExperienceYears(value) {
  if (value === '' || value === null || value === undefined) return '';

  const years = Number(value);
  if (!Number.isInteger(years) || years < 0 || years > 60) {
    return 'Indiquez un nombre entier entre 0 et 60.';
  }
  return '';
}

export function validatePersonName(name, label) {
  if (!name || !name.trim()) {
    return `Le ${label} est obligatoire.`;
  }
  if (name.trim().length > 100) {
    return `Le ${label} ne peut pas dépasser 100 caractères.`;
  }
  return '';
}
