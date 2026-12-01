'use strict';

const HEIGHT_MESSAGE = 'noteHeight';
const DIAGRAM_LANGUAGE_CLASS = 'language-mermaid';
const CODE_SELECTOR = 'pre > code';
const DIAGRAM_CLASS = 'diagram';
const DARK_SCHEME_QUERY = '(prefers-color-scheme: dark)';
const LIGHT_DIAGRAM_THEME = 'neutral';
const DARK_DIAGRAM_THEME = 'dark';
const DIAGRAM_SECURITY_LEVEL = 'strict';
const DIAGRAM_FONT = '-apple-system, system-ui, sans-serif';

const darkScheme = window.matchMedia(DARK_SCHEME_QUERY);

function reportHeight() {
  window.webkit.messageHandlers[HEIGHT_MESSAGE].postMessage(Math.ceil(document.body.getBoundingClientRect().height));
}

function highlightCode() {
  if (!window.hljs) return;
  document
    .querySelectorAll(CODE_SELECTOR)
    .forEach((code) => !code.classList.contains(DIAGRAM_LANGUAGE_CLASS) && window.hljs.highlightElement(code));
}

function diagramFigures() {
  return [...document.querySelectorAll(CODE_SELECTOR)]
    .filter((code) => code.classList.contains(DIAGRAM_LANGUAGE_CLASS))
    .map((code) => {
      const figure = document.createElement('div');
      figure.className = DIAGRAM_CLASS;
      code.parentElement.replaceWith(figure);
      return { figure, source: code.textContent };
    });
}

async function drawDiagrams(diagrams) {
  if (!window.mermaid || diagrams.length === 0) return;
  window.mermaid.initialize({
    startOnLoad: false,
    securityLevel: DIAGRAM_SECURITY_LEVEL,
    theme: darkScheme.matches ? DARK_DIAGRAM_THEME : LIGHT_DIAGRAM_THEME,
    fontFamily: DIAGRAM_FONT,
  });
  diagrams.forEach(({ figure, source }) => {
    figure.removeAttribute('data-processed');
    figure.textContent = source;
  });
  await window.mermaid.run({ nodes: diagrams.map(({ figure }) => figure), suppressErrors: true });
  reportHeight();
}

const diagrams = diagramFigures();
highlightCode();
drawDiagrams(diagrams);
darkScheme.addEventListener('change', () => drawDiagrams(diagrams));
new ResizeObserver(reportHeight).observe(document.body);
reportHeight();
