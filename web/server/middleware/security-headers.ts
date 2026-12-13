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
    'connect-src \'self\''
  ].join('; ')

  setHeader(event, 'Content-Security-Policy', csp)
  setHeader(event, 'Permissions-Policy', 'camera=(), microphone=(), geolocation=()')
  setHeader(event, 'X-Content-Type-Options', 'nosniff')
  setHeader(event, 'Referrer-Policy', 'strict-origin-when-cross-origin')
})
