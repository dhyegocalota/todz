import type { SignInEmailCopy } from './sign-in-email-copy';
export const SIGN_IN_EMAIL_COPY_HINDI: SignInEmailCopy = {
  subjectOf: (code: string) => `${code} आपका todz साइन-इन कोड है`,
  preview: 'todz में साइन इन करने का आपका लिंक',
  heading: 'todz में साइन इन करें',
  intro: 'बटन दबाकर todz को उसी Mac पर खोलें जिसने इसे माँगा था। लिंक सिर्फ़ एक बार चलता है और जल्द ही समाप्त हो जाता है।',
  action: 'todz में साइन इन करें',
  fallback: 'बटन काम नहीं कर रहा? यह लिंक अपने ब्राउज़र में पेस्ट करें:',
  footer: 'अगर आपने यह नहीं माँगा, तो इस ईमेल को अनदेखा करें।',
  codeLead: 'आपका साइन-इन कोड है:',
  codeNote: 'इसे वहाँ डालें जहाँ आपने लिंक माँगा था। यह एक बार काम करता है और लिंक के साथ ही समाप्त हो जाता है।',
};
