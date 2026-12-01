import type { SignInEmailCopy } from './sign-in-email-copy';
export const SIGN_IN_EMAIL_COPY_GERMAN: SignInEmailCopy = {
  subjectOf: (code: string) => `${code} ist dein todz-Anmeldecode`,
  preview: 'Dein Link zur Anmeldung bei todz',
  heading: 'Bei todz anmelden',
  intro: 'Tippe auf den Button, um todz auf dem Mac zu öffnen, der ihn angefordert hat. Der Link funktioniert einmal und läuft bald ab.',
  action: 'Bei todz anmelden',
  fallback: 'Der Button funktioniert nicht? Füge diesen Link in deinen Browser ein:',
  footer: 'Hast du das nicht angefordert, ignoriere diese E-Mail.',
  codeLead: 'Dein Anmeldecode lautet',
  codeNote: 'Gib ihn dort ein, wo du den Link angefordert hast. Er funktioniert einmal und läuft mit dem Link ab.',
};
