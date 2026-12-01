import type { SignInEmailCopy } from './sign-in-email-copy';
export const SIGN_IN_EMAIL_COPY_FRENCH: SignInEmailCopy = {
  subjectOf: (code: string) => `${code} est votre code de connexion todz`,
  preview: 'Votre lien pour vous connecter à todz',
  heading: 'Connexion à todz',
  intro: 'Touchez le bouton pour ouvrir todz sur le Mac qui l’a demandé. Le lien fonctionne une seule fois et expire bientôt.',
  action: 'Se connecter à todz',
  fallback: 'Le bouton ne fonctionne pas ? Collez ce lien dans votre navigateur :',
  footer: 'Si vous n’avez rien demandé, ignorez cet e-mail.',
  codeLead: 'Votre code de connexion est',
  codeNote: 'Saisissez-le là où vous avez demandé le lien. Il fonctionne une seule fois et expire avec le lien.',
};
