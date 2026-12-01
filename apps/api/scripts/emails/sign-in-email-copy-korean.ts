import type { SignInEmailCopy } from './sign-in-email-copy';
export const SIGN_IN_EMAIL_COPY_KOREAN: SignInEmailCopy = {
  subjectOf: (code: string) => `todz 로그인 코드: ${code}`,
  preview: 'todz에 로그인하는 링크예요',
  heading: 'todz에 로그인',
  intro: '버튼을 눌러 요청한 Mac에서 todz를 여세요. 링크는 한 번만 쓸 수 있고 곧 만료돼요.',
  action: 'todz에 로그인',
  fallback: '버튼이 동작하지 않나요? 이 링크를 브라우저에 붙여 넣으세요:',
  footer: '요청한 적이 없다면 이 메일을 무시하세요.',
  codeLead: '로그인 코드:',
  codeNote: '링크를 요청한 화면에 입력하세요. 한 번만 쓸 수 있고 링크와 함께 만료돼요.',
};
