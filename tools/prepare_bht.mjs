import { readFileSync, writeFileSync } from 'node:fs';
import { gunzipSync, gzipSync } from 'node:zlib';
import { SBL, transliterate } from 'hebrew-transliteration';

const corpora = new URL('../assets/corpora/', import.meta.url);
const source = JSON.parse(gunzipSync(readFileSync(new URL('hebwlc.json.gz', corpora))));
const schema = new SBL({});
const rows = source.map(([reference, hebrew]) => {
  // The WLC also uses standalone pe and samekh as section markers.
  const body = hebrew.replace(/(^|\s)[פס](?=\s|$)|[ׅׄ׆]/gu, '$1').trim();
  const hasTerminator = body.endsWith('׃');
  const latin = transliterate(hasTerminator ? body.slice(0, -1) : body, schema)
    // The converter consumes a maqqef immediately after the tetragram.
    .replace(/yhwh(?=\p{L})/gu, 'yhwh-')
    .trim()
    .replace(/ +/g, ' ')
    .normalize('NFC');
  if (!latin || /[\u0590-\u05ff]/u.test(latin)) {
    throw new Error(`Transliteração incompleta em ${reference}: ${latin}`);
  }
  return [reference, hasTerminator ? `${latin}.` : latin];
});

writeFileSync(new URL('bht.json.gz', corpora), gzipSync(JSON.stringify(rows)));
console.log(`BHT: ${rows.length} versículos`);
