import { isEmail } from '../../shared/utils/validators.js';

export function validateDeveloperSignup({
  prenom,
  nom,
  title,
  email,
  password,
  confirmation,
  terms,
}) {
  const errors = {};
  const trimmedTitle = title.trim();

  if (!prenom.trim()) errors.prenom = 'Le prénom est obligatoire.';
  if (!nom.trim()) errors.nom = 'Le nom est obligatoire.';
  if (!trimmedTitle) errors.title = 'Le titre professionnel est obligatoire.';
  if (trimmedTitle.length > 100) errors.title = 'Le titre professionnel ne doit pas dépasser 100 caractères.';
  if (!isEmail(email)) errors.email = 'Saisissez une adresse e-mail valide.';
  if (password.length < 8) errors.password = 'Le mot de passe doit contenir au moins 8 caractères.';
  if (confirmation !== password) errors.confirmation = 'Les mots de passe ne correspondent pas.';
  if (!terms) errors.terms = 'Vous devez accepter les conditions pour continuer.';
  return errors;
}

export function validateOrganisationSignup({
  raisonSociale,
  secteur,
  email,
  password,
  confirmation,
  terms,
}) {
  const errors = {};
  if (!raisonSociale.trim()) errors.raisonSociale = 'La raison sociale est obligatoire.';
  if (!secteur.trim()) errors.secteur = 'Le secteur d’activité est obligatoire.';
  if (!isEmail(email)) errors.email = 'Saisissez une adresse e-mail valide.';
  if (password.length < 8) errors.password = 'Le mot de passe doit contenir au moins 8 caractères.';
  if (confirmation !== password) errors.confirmation = 'Les mots de passe ne correspondent pas.';
  if (!terms) errors.terms = 'Vous devez accepter les conditions pour continuer.';
  return errors;
}

export function validateDeveloperLogin({ email, password }) {
  const errors = {};
  if (!isEmail(email)) errors.email = 'Saisissez une adresse e-mail valide.';
  if (!password) errors.password = 'Le mot de passe est obligatoire.';
  return errors;
}
