import type { OAuthSignInEmailCopy } from './oauth-sign-in-email-copy';
export const OAUTH_SIGN_IN_EMAIL_COPY_GERMAN: OAuthSignInEmailCopy = {
  subjectOf: (code: string) => `${code} ist dein Code, um eine App für todz zu genehmigen`,
  preview: 'Dein Link, um eine App für todz zu genehmigen. Er funktioniert einmal.',
  heading: 'Eine App für todz genehmigen',
  intro:
    'Eine App möchte sich mit deinem todz-Konto verbinden. Nutze den Button in dem Browser, in dem du begonnen hast, um zu wählen, worauf sie zugreifen darf.',
  action: 'Im Browser fortfahren',
  fallback: 'Öffnet es sich im falschen Browser? Füge diesen Link in den Browser ein, in dem du ihn angefordert hast:',
  footer:
    'Dieser Link funktioniert einmal, läuft bald ab und öffnet sich nur in dem Browser, in dem du ihn angefordert hast. Hast du ihn nicht angefordert, ignoriere diese E-Mail: Es ist nichts verbunden.',
  codeLead: 'Dein Anmeldecode lautet',
  codeNote: 'Gib ihn dort ein, wo du den Link angefordert hast. Er funktioniert einmal und läuft mit dem Link ab.',
};
