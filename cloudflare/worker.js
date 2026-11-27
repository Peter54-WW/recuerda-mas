// Intermediario de Recuerda Más en Cloudflare Workers.
//
// Algunas redes bloquean *.supabase.co. La app se conecta a este Worker
// (…workers.dev) y él reenvía la petición a Supabase por la red de
// Cloudflare. Solo deja pasar las rutas que usa la app (cuentas y datos),
// así que no sirve como proxy para otros sitios. No guarda nada.

const DESTINO = 'ahktgvaeaebgciodmdya.supabase.co';
const RUTAS_PERMITIDAS = ['/auth/v1/', '/rest/v1/'];

export default {
  async fetch(request) {
    const url = new URL(request.url);

    if (!RUTAS_PERMITIDAS.some((ruta) => url.pathname.startsWith(ruta))) {
      return new Response('No encontrado', { status: 404 });
    }

    url.protocol = 'https:';
    url.hostname = DESTINO;
    url.port = '';

    return fetch(new Request(url, request));
  },
};
