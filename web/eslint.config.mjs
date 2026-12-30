// @ts-check
import withNuxt from './.nuxt/eslint.config.mjs'

export default withNuxt({
  rules: {
    'better-tailwindcss/no-restricted-classes': 'off',
    'better-tailwindcss/no-unknown-classes': 'off'
  }
}).append({
  // Regras type-aware de correcao que o Codacy roda e a nossa config nao tinha,
  // por isso issues passavam aqui e so apareciam na cloud. Escopo nos .ts (logica
  // e composables); .vue type-aware fica coberto pelo gate do Codacy no CI. A
  // no-unnecessary-condition fica de fora de proposito: e barulhenta e pressiona
  // remover guardas defensivos legitimos (ex.: validacao de JSON vindo do storage).
  // So o codigo da app (que esta no tsconfig do Nuxt); configs da raiz e testes
  // ficam fora do project service. Testes tambem sao excluidos no Codacy
  // (.codacy.yml: web/**/__tests__/**), entao ficam de fora aqui para paridade.
  files: ['app/**/*.ts'],
  ignores: ['**/__tests__/**'],
  languageOptions: {
    parserOptions: {
      projectService: true,
      tsconfigRootDir: import.meta.dirname
    }
  },
  rules: {
    '@typescript-eslint/no-floating-promises': 'error',
    '@typescript-eslint/no-misused-promises': 'error',
    '@typescript-eslint/no-confusing-void-expression': 'error'
  }
})
