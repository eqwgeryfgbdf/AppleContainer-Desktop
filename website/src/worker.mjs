// Cloudflare supplies this country from the incoming connection, not client input.
export function languageForCountry(country) {
  if (typeof country !== 'string' || !/^[A-Z]{2}$/.test(country) || country === 'XX') return null;
  if (['TW', 'HK', 'MO'].includes(country)) return 'zh-Hant';
  if (country === 'CN') return 'zh-Hans';
  return 'en';
}
// Workers static assets do not handle byte ranges. Scope this adapter to the
// published tutorial only, so locale detection and ordinary assets stay unchanged.
const tutorialPath = '/media/Container-Desk-1.1.0-Tutorial.zh-Hant.mp4';
export async function serveTutorial(request, assets) {
  if (!['GET', 'HEAD'].includes(request.method)) {
    return new Response(null, { status: 405, headers: { Allow: 'GET, HEAD' } });
  }
  const upstreamHeaders = new Headers(request.headers);
  upstreamHeaders.delete('Range');
  upstreamHeaders.delete('If-Range');
  const asset = await assets.fetch(new Request(request.url, { method: request.method, headers: upstreamHeaders }));
  if (asset.status !== 200) return asset;
  const headers = new Headers(asset.headers);
  headers.set('Accept-Ranges', 'bytes');
  const range = request.headers.get('Range');
  const validator = request.headers.get('If-Range');
  const modified = headers.get('Last-Modified');
  const validatorMatches = !validator || (!validator.startsWith('W/') && validator === headers.get('ETag')) ||
    (modified && Number.isFinite(Date.parse(validator)) && Date.parse(validator) >= Date.parse(modified));
  const match = range?.match(/^bytes=(\d*)-(\d*)$/i);
  // HEAD and unsupported/malformed ranges return the full representation metadata.
  if (request.method === 'HEAD') return new Response(null, { status: 200, headers });
  if (!match || (!match[1] && !match[2]) || !validatorMatches) return new Response(asset.body, { status: 200, headers });
  const bytes = await asset.arrayBuffer();
  const size = bytes.byteLength;
  let start, end;
  if (!match[1]) {
    const suffix = Number(match[2]);
    start = Number.isSafeInteger(suffix) && suffix > 0 ? Math.max(0, size - suffix) : size;
    end = size - 1;
  } else {
    start = Number(match[1]);
    end = match[2] ? Number(match[2]) : size - 1;
  }
  if (!Number.isSafeInteger(start) || !Number.isSafeInteger(end) || start >= size || start > end) {
    headers.set('Content-Range', `bytes */${size}`);
    headers.set('Content-Length', '0');
    return new Response(null, { status: 416, headers });
  }
  end = Math.min(end, size - 1);
  headers.set('Content-Range', `bytes ${start}-${end}/${size}`);
  headers.set('Content-Length', String(end - start + 1));
  return new Response(bytes.slice(start, end + 1), { status: 206, headers });
}
export default {
  async fetch(request, env) {
    if (new URL(request.url).pathname === tutorialPath) return serveTutorial(request, env.ASSETS);
    if (new URL(request.url).pathname !== '/api/locale') return env.ASSETS.fetch(request);
    const headers = {
      'Cache-Control': 'private, no-store',
      'X-Content-Type-Options': 'nosniff',
      'Content-Security-Policy': "default-src 'none'; frame-ancestors 'none'",
      'Referrer-Policy': 'no-referrer',
    };
    if (!['GET', 'HEAD'].includes(request.method)) {
      return new Response(null, { status: 405, headers: { ...headers, Allow: 'GET, HEAD' } });
    }
    const language = languageForCountry(request.cf?.country);
    // Never expose or store an IP address, city, or precise location.
    const response = Response.json({ language, source: language ? 'region' : 'browser' }, { headers });
    return request.method === 'HEAD' ? new Response(null, response) : response;
  },
};
