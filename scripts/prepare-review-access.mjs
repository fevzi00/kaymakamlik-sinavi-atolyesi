// Generates a private reviewer credential locally. Never prints the raw code.
import {randomBytes, createHash} from 'node:crypto';
import {mkdir, readFile, writeFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
const directory = new URL('../.local/store/', import.meta.url);
await mkdir(directory, {recursive: true});
const privateFile = new URL('review-access-private.json', directory);
let access;
try { access = JSON.parse(await readFile(privateFile, 'utf8')); }
catch (error) {
  if (error.code !== 'ENOENT') throw error;
  const code = randomBytes(24).toString('base64url');
  access = {code, sha256: createHash('sha256').update(code).digest('hex')};
  await writeFile(privateFile, JSON.stringify(access), {flag: 'wx', mode: 0o600});
}
if (!/^[A-Za-z0-9_-]{32}$/.test(access.code) || createHash('sha256').update(access.code).digest('hex') !== access.sha256) throw new Error('Invalid local reviewer configuration');
await writeFile(new URL('review-access-public.json', directory), JSON.stringify({PLAY_REVIEW_ACCESS_SHA256: access.sha256}));
console.log('Reviewer credential prepared; raw code stays in ignored local private file.');
console.log('Build configuration:', fileURLToPath(new URL('review-access-public.json', directory)));
