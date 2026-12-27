import { useNuxtApp } from '#app'

// Helper de getCachedData para useAsyncData: reusa o payload ja carregado entre
// navegacoes no cliente, evitando refetch (e os 2-3s de espera) ao revisitar uma
// pagina. O clearNuxtData() no login/logout (useAuth) garante o isolamento por
// conta, entao cachear aqui e seguro.
export function usePayloadCache() {
  const nuxtApp = useNuxtApp()
  return (key: string) => Reflect.get(nuxtApp.payload.data, key) ?? Reflect.get(nuxtApp.static.data, key)
}
