import { Language } from '@todz/types';
import { describe, expect, test } from 'vitest';
import { adminSignInMail } from '../src/emails/admin-sign-in-mail';
import { oauthSignInMail } from '../src/emails/oauth-sign-in-mail';
import { signInMail } from '../src/emails/sign-in-mail';
import type { EmailMessage } from '../src/email-sender';

const CODE = '482913';
const LINK = 'https://todz.app/sign-in#token=AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
const ADDRESS = 'maria@example.com';
const ORIGIN = 'https://todz.app';
const LINE_BREAK = '\n';

enum CodeMail {
  SignIn = 'sign-in',
  OAuthSignIn = 'oauth-sign-in',
  AdminSignIn = 'admin-sign-in',
}

type MailBuilder = (input: { to: string; link: string; code: string; origin: string; language: Language }) => EmailMessage;

type LocaleWords = { lead: string; subjects: Record<CodeMail, string> };

const BUILDERS: Record<CodeMail, MailBuilder> = {
  [CodeMail.SignIn]: signInMail,
  [CodeMail.OAuthSignIn]: oauthSignInMail,
  [CodeMail.AdminSignIn]: adminSignInMail,
};

const WORDS: Record<Language, LocaleWords> = {
  [Language.English]: {
    lead: 'Your sign-in code is',
    subjects: {
      [CodeMail.SignIn]: `${CODE} is your todz sign-in code`,
      [CodeMail.OAuthSignIn]: `${CODE} is your code to approve an app for todz`,
      [CodeMail.AdminSignIn]: `${CODE} is your todz admin sign-in code`,
    },
  },
  [Language.PortugueseBrazil]: {
    lead: 'Seu código de acesso é',
    subjects: {
      [CodeMail.SignIn]: `${CODE} é o seu código de acesso ao todz`,
      [CodeMail.OAuthSignIn]: `${CODE} é o seu código para aprovar um app no todz`,
      [CodeMail.AdminSignIn]: `${CODE} é o seu código de acesso à administração do todz`,
    },
  },
  [Language.Spanish]: {
    lead: 'Tu código de inicio de sesión es',
    subjects: {
      [CodeMail.SignIn]: `${CODE} es tu código de inicio de sesión de todz`,
      [CodeMail.OAuthSignIn]: `${CODE} es tu código para aprobar una app para todz`,
      [CodeMail.AdminSignIn]: `${CODE} es tu código de inicio de sesión en la administración de todz`,
    },
  },
  [Language.German]: {
    lead: 'Dein Anmeldecode lautet',
    subjects: {
      [CodeMail.SignIn]: `${CODE} ist dein todz-Anmeldecode`,
      [CodeMail.OAuthSignIn]: `${CODE} ist dein Code, um eine App für todz zu genehmigen`,
      [CodeMail.AdminSignIn]: `${CODE} ist dein Anmeldecode für den todz-Admin`,
    },
  },
  [Language.French]: {
    lead: 'Votre code de connexion est',
    subjects: {
      [CodeMail.SignIn]: `${CODE} est votre code de connexion todz`,
      [CodeMail.OAuthSignIn]: `${CODE} est votre code pour approuver une app pour todz`,
      [CodeMail.AdminSignIn]: `${CODE} est votre code de connexion à l’administration de todz`,
    },
  },
  [Language.Japanese]: {
    lead: 'サインインコード:',
    subjects: {
      [CodeMail.SignIn]: `${CODE} は todz のサインインコードです`,
      [CodeMail.OAuthSignIn]: `${CODE} は todz でアプリを承認するためのコードです`,
      [CodeMail.AdminSignIn]: `${CODE} は todz 管理ページのサインインコードです`,
    },
  },
  [Language.Korean]: {
    lead: '로그인 코드:',
    subjects: {
      [CodeMail.SignIn]: `todz 로그인 코드: ${CODE}`,
      [CodeMail.OAuthSignIn]: `todz 앱 승인 코드: ${CODE}`,
      [CodeMail.AdminSignIn]: `todz 관리자 로그인 코드: ${CODE}`,
    },
  },
  [Language.Chinese]: {
    lead: '你的登录验证码是',
    subjects: {
      [CodeMail.SignIn]: `${CODE} 是你的 todz 登录验证码`,
      [CodeMail.OAuthSignIn]: `${CODE} 是你为 todz 批准 App 的验证码`,
      [CodeMail.AdminSignIn]: `${CODE} 是你的 todz 管理后台登录验证码`,
    },
  },
  [Language.Arabic]: {
    lead: 'رمز تسجيل الدخول الخاص بك هو',
    subjects: {
      [CodeMail.SignIn]: `${CODE} هو رمز تسجيل دخولك إلى todz`,
      [CodeMail.OAuthSignIn]: `${CODE} هو رمزك للموافقة على تطبيق لـ todz`,
      [CodeMail.AdminSignIn]: `${CODE} هو رمز تسجيل دخولك إلى إدارة todz`,
    },
  },
  [Language.Hindi]: {
    lead: 'आपका साइन-इन कोड है:',
    subjects: {
      [CodeMail.SignIn]: `${CODE} आपका todz साइन-इन कोड है`,
      [CodeMail.OAuthSignIn]: `${CODE} todz के लिए किसी ऐप को मंज़ूरी देने का आपका कोड है`,
      [CodeMail.AdminSignIn]: `${CODE} आपका todz एडमिन साइन-इन कोड है`,
    },
  },
};

const CASES = Object.values(Language).flatMap((language) => Object.values(CodeMail).map((mail) => ({ language, mail })));

function mailOf({ language, mail }: { language: Language; mail: CodeMail }): EmailMessage {
  return BUILDERS[mail]({ to: ADDRESS, link: LINK, code: CODE, origin: ORIGIN, language });
}

function occurrencesOf({ text, part }: { text: string; part: string }): number {
  return text.split(part).length - 1;
}

describe.each(CASES)('the $mail mail in $language, so Gmail offers Copy code', ({ language, mail }) => {
  test('names the code in its subject', () => {
    expect(mailOf({ language, mail }).subject).toBe(WORDS[language].subjects[mail]);
  });

  test('says the code once in the html, as plain text right after the sign-in code phrase', () => {
    const { html } = mailOf({ language, mail });

    expect(occurrencesOf({ text: html, part: CODE })).toBe(1);
    expect(html).toMatch(new RegExp(`>${WORDS[language].lead} <span class="email-text"[^>]*>${CODE}</span></p>`));
  });

  test('says the code once in the text, on the line of the sign-in code phrase', () => {
    const { text } = mailOf({ language, mail });

    expect(occurrencesOf({ text, part: CODE })).toBe(1);
    expect(text.split(LINE_BREAK)).toContain(`${WORDS[language].lead} ${CODE}`);
  });

  test('keeps the link on lines of its own in the text and in a paragraph of its own in the html', () => {
    const { html, text } = mailOf({ language, mail });

    expect(text.split(LINE_BREAK).filter((line) => line.includes(LINK))).toEqual([LINK, LINK]);
    expect(html).toMatch(new RegExp(`<p[^>]*><a href="${LINK}"[^>]*>${LINK}</a></p>`));
  });
});
