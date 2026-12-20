-- [US-08 | T1] Ajoute un niveau par défaut aux langages déjà enregistrés
ALTER TABLE profile_language
    ADD COLUMN level VARCHAR(20) NOT NULL DEFAULT 'INTERMEDIAIRE';
