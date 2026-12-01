import type { OAuthSignInEmailCopy } from './oauth-sign-in-email-copy';
export const OAUTH_SIGN_IN_EMAIL_COPY_PORTUGUESE_BRAZIL: OAuthSignInEmailCopy = {
  subjectOf: (code: string) => `${code} é o seu código para aprovar um app no todz`,
  preview: 'Seu link para aprovar um app para o todz. Ele vale uma vez.',
  heading: 'Aprove um app para o todz',
  intro:
    'Um app pediu para se conectar à sua conta do todz. Use o botão no navegador em que você começou para escolher o que ele pode acessar.',
  action: 'Continuar no navegador',
  fallback: 'Abriu no navegador errado? Cole este link no navegador em que você fez o pedido:',
  footer:
    'Este link vale uma vez, expira logo e só abre no navegador em que você o pediu. Se não foi você, ignore este e-mail: nada foi conectado.',
  codeLead: 'Seu código de acesso é',
  codeNote: 'Digite-o onde você pediu o link. Ele vale uma vez e expira junto com o link.',
};
