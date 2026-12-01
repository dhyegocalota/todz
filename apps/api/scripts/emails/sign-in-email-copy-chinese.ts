import type { SignInEmailCopy } from './sign-in-email-copy';
export const SIGN_IN_EMAIL_COPY_CHINESE: SignInEmailCopy = {
  subjectOf: (code: string) => `${code} 是你的 todz 登录验证码`,
  preview: '你登录 todz 的链接',
  heading: '登录 todz',
  intro: '点按按钮，在发出请求的那台 Mac 上打开 todz。该链接只能使用一次，很快就会过期。',
  action: '登录 todz',
  fallback: '按钮没反应？请把这个链接粘贴到你的浏览器：',
  footer: '如果不是你申请的，请忽略这封邮件。',
  codeLead: '你的登录验证码是',
  codeNote: '请在你申请链接的页面输入。验证码只能使用一次，并与链接同时过期。',
};
