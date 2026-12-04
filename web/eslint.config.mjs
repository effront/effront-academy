// @ts-check
import withNuxt from './.nuxt/eslint.config.mjs'

export default withNuxt({
  rules: {
    'better-tailwindcss/no-restricted-classes': 'off',
    'better-tailwindcss/no-unknown-classes': 'off'
  }
})
