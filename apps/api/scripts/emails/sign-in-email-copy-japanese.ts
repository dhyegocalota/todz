import type { SignInEmailCopy } from './sign-in-email-copy';
export const SIGN_IN_EMAIL_COPY_JAPANESE: SignInEmailCopy = {
  subjectOf: (code: string) => `${code} は todz のサインインコードです`,
  preview: 'todzにサインインするためのリンクです',
  heading: 'todzにサインイン',
  intro: 'ボタンをタップすると、リクエストしたMacでtodzが開きます。リンクは1回だけ使え、まもなく期限が切れます。',
  action: 'todzにサインイン',
  fallback: 'ボタンが使えませんか？次のリンクをブラウザに貼り付けてください：',
  footer: '心当たりがない場合は、このメールを無視してください。',
  codeLead: 'サインインコード:',
  codeNote: 'リンクをリクエストした画面で入力してください。コードは1回だけ使え、リンクと同時に期限が切れます。',
};
