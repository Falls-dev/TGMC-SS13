import { Marked } from 'marked';
import { markedSmartypants } from 'marked-smartypants';

import { sanitizeText } from './sanitize';

const markdown = new Marked({ breaks: true }, markedSmartypants());

export const processedText = (value: string | null | undefined) => ({
  __html: value ? sanitizeText(markdown.parse(value, { async: false })) : '',
});
