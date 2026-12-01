import type { SignInEmailCopy } from './sign-in-email-copy';
export const SIGN_IN_EMAIL_COPY_ARABIC: SignInEmailCopy = {
  subjectOf: (code: string) => `${code} هو رمز تسجيل دخولك إلى todz`,
  preview: 'رابطك لتسجيل الدخول إلى todz',
  heading: 'تسجيل الدخول إلى todz',
  intro: 'اضغط الزر لفتح todz على جهاز Mac الذي طلبه. يعمل الرابط مرة واحدة وتنتهي صلاحيته قريبًا.',
  action: 'تسجيل الدخول إلى todz',
  fallback: 'الزر لا يعمل؟ الصق هذا الرابط في متصفحك:',
  footer: 'إذا لم تطلب هذا، فتجاهل هذه الرسالة.',
  codeLead: 'رمز تسجيل الدخول الخاص بك هو',
  codeNote: 'أدخله حيث طلبت الرابط. يعمل مرة واحدة وتنتهي صلاحيته مع الرابط.',
};
