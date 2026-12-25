export default defineEventHandler((event) => {
  if (event.path.startsWith('/api/')) {
    return
  }

  const csp = [
    'default-src \'self\'',
    'script-src \'self\' \'unsafe-inline\' \'wasm-unsafe-eval\'',
    'style-src \'self\' \'unsafe-inline\' https://fonts.googleapis.com',
    'img-src \'self\' data: https:',
    'font-src \'self\' data: https://fonts.gstatic.com',
    'connect-src \'self\'',
    'object-src \'none\'',
    'base-uri \'self\'',
    'form-action \'self\'',
    'frame-ancestors \'none\''
  ].join('; ')

  setHeader(event, 'Content-Security-Policy', csp)
  // HSTS tambem no SSR/HTML (so a API Rails enviava); o 301 http->https do nginx
  // de borda ainda precisa cobrir o seu, tratado no sync do nginx do host.
  setHeader(event, 'Strict-Transport-Security', 'max-age=63072000; includeSubDomains')
  setHeader(event, 'Permissions-Policy', 'camera=(), microphone=(), geolocation=()')
  setHeader(event, 'X-Content-Type-Options', 'nosniff')
  setHeader(event, 'Referrer-Policy', 'strict-origin-when-cross-origin')
})
