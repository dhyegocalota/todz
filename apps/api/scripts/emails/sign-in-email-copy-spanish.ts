import type { SignInEmailCopy } from './sign-in-email-copy';
export const SIGN_IN_EMAIL_COPY_SPANISH: SignInEmailCopy = {
  subjectOf: (code: string) => `${code} es tu código de inicio de sesión de todz`,
  preview: 'Tu enlace para iniciar sesión en todz',
  heading: 'Inicia sesión en todz',
  intro: 'Toca el botón para abrir todz en el Mac que lo pidió. El enlace funciona una sola vez y caduca pronto.',
  action: 'Iniciar sesión en todz',
  fallback: '¿El botón no funciona? Pega este enlace en tu navegador:',
  footer: 'Si no lo pediste, ignora este correo.',
  codeLead: 'Tu código de inicio de sesión es',
  codeNote: 'Introdúcelo donde pediste el enlace. Funciona una sola vez y caduca con el enlace.',
};
