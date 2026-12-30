// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  modules: [
    '@pinia/nuxt',
    '@nuxt/eslint',
    '@nuxt/ui'
  ],

  // Componentes sem prefixo de diretorio: os existentes ja sao chatos (flat) e
  // os de weblab/ ficam acessiveis pelo nome do arquivo (WebLabRunner etc).
  components: [
    { path: '~/components', pathPrefix: false }
  ],

  devtools: {
    enabled: true
  },

  css: [
    '~/assets/css/main.css',
    '~/assets/css/privacy.css',
    '@xterm/xterm/css/xterm.css'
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
    // Agente de lab (lab-orchestrator): usados SO no servidor (Nitro) pra fazer
    // proxy do websocket do terminal real. O token nunca chega ao browser.
    labAgentWsUrl: process.env.LAB_AGENT_WS_URL || 'ws://127.0.0.1:8000',
    labAgentToken: process.env.LAB_SERVER_TOKEN || '',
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
    experimental: {
      websocket: true
    },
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

  // Libs pesadas do grafo do /cerebro (client-only via dynamic import): pre-
  // empacotadas pelo Vite no start, senao a primeira visita paga a compilacao
  // sob demanda (stall de alguns segundos em dev). Em prod ja vao no bundle.
  vite: {
    optimizeDeps: {
      include: ['cytoscape', 'cytoscape-fcose']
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
    serverBundle: 'local',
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
        'simple-icons:docker',
        // Icones do desktop do WebLab, usados via :name dinamico (catalogo/abas),
        // que o scan tambem nao pega - empacotados pra funcionar offline.
        'lucide:globe',
        'lucide:bug',
        'lucide:terminal',
        'lucide:target',
        'lucide:repeat',
        'lucide:crosshair',
        'lucide:binary',
        'lucide:git-compare',
        'lucide:network',
        'lucide:radio',
        'lucide:monitor',
        'lucide:rotate-ccw',
        'lucide:info',
        'lucide:arrow-left',
        'lucide:arrow-right',
        'lucide:rotate-cw',
        'lucide:lock',
        'lucide:power',
        'lucide:download',
        'lucide:radar',
        'lucide:server',
        'lucide:chevrons-left',
        'lucide:file-text',
        'lucide:arrow-up'
      ]
    }
  }
})
