// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  modules: [
    '@pinia/nuxt',
    '@nuxt/eslint',
    '@nuxt/ui'
  ],

  devtools: {
    enabled: true
  },

  css: [
    '~/assets/css/main.css',
    '~/assets/css/privacy.css'
  ],

  ui: {
    eslint: {
      rules: {
        'no-unknown-classes': 'error',
        'no-conflicting-classes': 'error',
        'no-palette-colors': 'error'
      }
    }
  },

  runtimeConfig: {
    apiInternal: process.env.API_INTERNAL_URL || 'http://localhost:3001/api',
    public: {
      apiBase: '/api'
    }
  },

  routeRules: {
    '/': { prerender: false }
  },

  devServer: {
    port: 3002
  },

  compatibilityDate: '2026-06-30',

  nitro: {
    devProxy: {
      '/api/': {
        target: process.env.API_URL || 'http://localhost:3001/api/',
        changeOrigin: true
      }
    },
    routeRules: {
      '/api/**': {
        proxy: (process.env.API_URL || 'http://localhost:3001') + '/api/**'
      }
    }
  },

  eslint: {
    config: {
      stylistic: {
        commaDangle: 'never',
        braceStyle: '1tbs'
      }
    }
  },

  icon: {
    serverBundle: 'remote',
    clientBundle: {
      scan: true
    }
  }
})
