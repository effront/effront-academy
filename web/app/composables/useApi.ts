export function useApi() {
  const config = useRuntimeConfig()

  function getBaseURL() {
    if (import.meta.server) {
      return (process.env.API_URL || 'http://localhost:3001') + '/api'
    }
    return config.public.apiBase as string
  }

  async function $api<T>(path: string, opts: Parameters<typeof $fetch>[1] = {}) {
    const headers: Record<string, string> = {
      Accept: 'application/json',
    }

    if (import.meta.server) {
      const event = useRequestEvent()
      const cookie = event?.node?.req?.headers?.cookie
      if (cookie) {
        headers.cookie = cookie
      }
    }

    return $fetch<T>(path, {
      baseURL: getBaseURL(),
      credentials: 'include',
      headers: {
        ...headers,
        ...(opts.headers as Record<string, string>)
      },
      ...opts
    })
  }

  return { $api }
}
