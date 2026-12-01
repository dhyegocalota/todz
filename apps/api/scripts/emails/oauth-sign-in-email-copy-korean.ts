import type { OAuthSignInEmailCopy } from './oauth-sign-in-email-copy';
export const OAUTH_SIGN_IN_EMAIL_COPY_KOREAN: OAuthSignInEmailCopy = {
  subjectOf: (code: string) => `todz 앱 승인 코드: ${code}`,
  preview: 'todz에 앱을 승인하는 링크예요. 한 번만 쓸 수 있어요.',
  heading: 'todz에 앱 승인하기',
  intro: '어떤 앱이 내 todz 계정에 연결해 달라고 요청했어요. 시작한 브라우저에서 버튼을 눌러 앱이 접근할 범위를 고르세요.',
  action: '브라우저에서 계속',
  fallback: '엉뚱한 브라우저에서 열리나요? 요청한 브라우저에 이 링크를 붙여 넣으세요:',
  footer:
    '이 링크는 한 번만 쓸 수 있고, 곧 만료되며, 요청한 브라우저에서만 열려요. 요청한 적이 없다면 이 메일을 무시하세요. 연결되는 것은 아무것도 없어요.',
  codeLead: '로그인 코드:',
  codeNote: '링크를 요청한 화면에 입력하세요. 한 번만 쓸 수 있고 링크와 함께 만료돼요.',
};
