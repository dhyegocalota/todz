import type { SignInEmailCopy } from './sign-in-email-copy';
export const SIGN_IN_EMAIL_COPY_PORTUGUESE_BRAZIL: SignInEmailCopy = {
  subjectOf: (code: string) => `${code} é o seu código de acesso ao todz`,
  preview: 'Seu link para entrar no todz',
  heading: 'Entre no todz',
  intro: 'Toque no botão para abrir o todz no Mac que pediu o link. Ele vale uma vez e expira logo.',
  action: 'Entrar no todz',
  fallback: 'O botão não funciona? Cole este link no seu navegador:',
  footer: 'Se não foi você que pediu, ignore este e-mail.',
  codeLead: 'Seu código de acesso é',
  codeNote: 'Digite-o onde você pediu o link. Ele vale uma vez e expira junto com o link.',
};
