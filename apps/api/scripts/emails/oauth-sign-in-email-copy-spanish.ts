import type { OAuthSignInEmailCopy } from './oauth-sign-in-email-copy';
export const OAUTH_SIGN_IN_EMAIL_COPY_SPANISH: OAuthSignInEmailCopy = {
  subjectOf: (code: string) => `${code} es tu código para aprobar una app para todz`,
  preview: 'Tu enlace para aprobar una app para todz. Funciona una sola vez.',
  heading: 'Aprueba una app para todz',
  intro: 'Una app pidió conectarse a tu cuenta de todz. Usa el botón en el navegador donde empezaste para elegir a qué puede acceder.',
  action: 'Continuar en el navegador',
  fallback: '¿Se abre en el navegador equivocado? Pega este enlace en el navegador donde lo pediste:',
  footer:
    'Este enlace funciona una sola vez, caduca pronto y solo se abre en el navegador donde lo pediste. Si no lo pediste, ignora este correo: no se conecta nada.',
  codeLead: 'Tu código de inicio de sesión es',
  codeNote: 'Introdúcelo donde pediste el enlace. Funciona una sola vez y caduca con el enlace.',
};
