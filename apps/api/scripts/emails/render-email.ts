import { render, toPlainText } from '@react-email/render';
import type { ReactElement } from 'react';
import type { GeneratedEmailPart } from '../../src/emails/generated-email';
import { EmailClassName } from './email-style';

type PlainTextBuilder = { addInline(text: string): void; addLineBreak(): void };
type PlainTextElement = { children: unknown; attribs: Record<string, string> };

const STOP_LINK_FORMAT = 'stopLink';
const BUTTON_LINK_FORMAT = 'buttonLink';
const STOP_LINK_SEPARATOR = ': ';
const HREF_ATTRIBUTE = 'href';

function formatStopLink(
  element: PlainTextElement,
  walk: (children: unknown, builder: PlainTextBuilder) => void,
  builder: PlainTextBuilder,
): void {
  walk(element.children, builder);
  builder.addInline(`${STOP_LINK_SEPARATOR}${element.attribs[HREF_ATTRIBUTE]}`);
}

function formatButtonLink(
  element: PlainTextElement,
  walk: (children: unknown, builder: PlainTextBuilder) => void,
  builder: PlainTextBuilder,
): void {
  const href = element.attribs[HREF_ATTRIBUTE];
  if (href === undefined) throw new Error('a button link has no href');
  walk(element.children, builder);
  builder.addLineBreak();
  builder.addInline(href);
}

const PLAIN_TEXT_OPTIONS: Parameters<typeof toPlainText>[1] = {
  selectors: [
    { selector: 'h1', options: { uppercase: false } },
    { selector: `a.${EmailClassName.StopLink}`, format: STOP_LINK_FORMAT },
    { selector: `a.${EmailClassName.Button}`, format: BUTTON_LINK_FORMAT },
  ],
  formatters: { [STOP_LINK_FORMAT]: formatStopLink, [BUTTON_LINK_FORMAT]: formatButtonLink },
};

export async function renderEmail(input: { element: ReactElement }): Promise<GeneratedEmailPart> {
  const html = await render(input.element);
  return { html, text: toPlainText(html, PLAIN_TEXT_OPTIONS) };
}
