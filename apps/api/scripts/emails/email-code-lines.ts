import { Text } from 'react-email';
import { Fragment, createElement, type ReactElement } from 'react';
import { EmailSlot } from '../../src/emails/email-slot';
import { CODE_LINE_STYLE, CODE_NOTE_STYLE, CODE_STYLE, EmailClassName } from './email-style';

const LEAD_SEPARATOR = ' ';

// NB ADR 0141: the code follows its lead phrase as one plain text run in one paragraph, so Gmail offers Copy code.
export function EmailCodeLines({ lead, note }: { lead: string; note: string }): ReactElement {
  return createElement(
    Fragment,
    null,
    createElement(
      Text,
      { className: EmailClassName.Muted, style: CODE_LINE_STYLE },
      `${lead}${LEAD_SEPARATOR}`,
      createElement('span', { className: EmailClassName.Text, style: CODE_STYLE }, EmailSlot.Code),
    ),
    createElement(Text, { className: EmailClassName.Muted, style: CODE_NOTE_STYLE }, note),
  );
}
