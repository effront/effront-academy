export default defineNuxtRouteMiddleware(() => {
  const { user } = useAuth()
  // Plano máximo (max) = tier complete. Rotas restritas voltam para /ferramentas.
  if (user.value?.tier !== 'complete') {
    return navigateTo('/ferramentas')
  }
})
