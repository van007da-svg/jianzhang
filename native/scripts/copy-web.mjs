import { mkdir, copyFile } from 'node:fs/promises';

await mkdir(new URL('../www/', import.meta.url), { recursive: true });
await copyFile(new URL('../../family/index.html', import.meta.url), new URL('../www/index.html', import.meta.url));
console.log('Copied current family app into the native app bundle.');
