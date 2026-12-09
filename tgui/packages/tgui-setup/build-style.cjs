const { readFileSync, writeFileSync } = require('node:fs');
const { join } = require('node:path');
const CleanCSS = require('clean-css');

const source = readFileSync(join(__dirname, 'ntos-error.css'), 'utf8');
const result = new CleanCSS().minify(source);
if (result.errors.length) {
  throw new Error(result.errors.join('\n'));
}
writeFileSync(join(__dirname, '../../public/ntos-error.min.css'), result.styles);
