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

  // Componentes sem prefixo de diretorio: os existentes ja sao chatos (flat) e
  // os de weblab/ ficam acessiveis pelo nome do arquivo (WebLabRunner etc).
  components: [
    { path: '~/components', pathPrefix: false }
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
      scan: true,
      // Glyphs de marca usados dinamicamente (LabCard), o scan nao pega nomes
      // vindos de um Map, entao empacotamos explicitamente pra funcionar offline.
      icons: [
        'simple-icons:php',
        'simple-icons:nodedotjs',
        'simple-icons:express',
        'simple-icons:angular',
        'simple-icons:react',
        'simple-icons:vuedotjs',
        'simple-icons:openjdk',
        'simple-icons:spring',
        'simple-icons:python',
        'simple-icons:django',
        'simple-icons:flask',
        'simple-icons:ruby',
        'simple-icons:rubyonrails',
        'simple-icons:go',
        'simple-icons:mysql',
        'simple-icons:sqlite',
        'simple-icons:postgresql',
        'simple-icons:mongodb',
        'simple-icons:apache',
        'simple-icons:nginx',
        'simple-icons:wordpress',
        'simple-icons:docker'
      ]
    }
  }
})
