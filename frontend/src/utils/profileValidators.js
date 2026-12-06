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

export function validatePersonName(name, label) {
  if (!name || !name.trim()) {
    return `Le ${label} est obligatoire.`;
  }
  if (name.trim().length > 100) {
    return `Le ${label} ne peut pas dépasser 100 caractères.`;
  }
  return '';
}
