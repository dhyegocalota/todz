import type { OAuthSignInEmailCopy } from './oauth-sign-in-email-copy';
export const OAUTH_SIGN_IN_EMAIL_COPY_CHINESE: OAuthSignInEmailCopy = {
  subjectOf: (code: string) => `${code} 是你为 todz 批准 App 的验证码`,
  preview: '你为 todz 批准一个 App 的链接。它只能使用一次。',
  heading: '为 todz 批准一个 App',
  intro: '有一个 App 请求连接到你的 todz 账户。请在你开始操作的那个浏览器中点按按钮，选择它可以访问什么。',
  action: '在浏览器中继续',
  fallback: '在错误的浏览器中打开了？请把这个链接粘贴到你申请时所用的那个浏览器：',
  footer: '此链接只能使用一次，很快就会过期，并且只能在你申请它的浏览器中打开。如果不是你申请的，请忽略这封邮件：不会连接任何东西。',
  codeLead: '你的登录验证码是',
  codeNote: '请在你申请链接的页面输入。验证码只能使用一次，并与链接同时过期。',
};
