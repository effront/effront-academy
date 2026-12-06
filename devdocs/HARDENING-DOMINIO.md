# Hardening de Domínio e Infraestrutura - Effront Academy

**Status**: Plano (nenhuma alteração aplicada)
**Domínio**: effront.gg
**Servidor origem**: ***REDACTED*** (Hostinger KVM 2)
**Data**: 2026-12-06

---

## 1. Domínio intermediario e privacidade WHOIS

### Problema

Quando um domínio é registrado, os dados do proprietário (nome, email, endereço, telefone) ficam expostos públicamente no WHOIS, o que permite que atacantes identifiquem a pessoa responsável e direcionem ataques de engenharia social, além de vincular o domínio a outros ativos do mesmo proprietário.

### Privacidade WHOIS no TLD .gg

O TLD `.gg` (Guernsey) é gerenciado pela Island Networks, que permite redação de dados WHOIS conforme GDPR por ser jurisdição europeia, porém nem todos os registrars intermediarios aplicam essa proteção automáticamente. É necessário verificar se o registrar atual do `effront.gg` oferece WHOIS privacy e, caso contrário, considerar transferência para um que ofereça.

### Recomendações

- **Cloudflare Registrar**: oferece WHOIS privacy gratuito e integrado para todos os TLDs suportados, sem custo adicional além do preço de registro/renovação. Se o TLD `.gg` for suportado pelo Cloudflare Registrar, transferir o domínio para la elimina a exposição WHOIS e simplifica a integração com o CDN.

- **Domínio intermediario (opcional, camada extra)**: registrar um segundo domínio (por exemplo em `.com` ou `.net`) que aponte para a infraestrutura real, enquanto `effront.gg` aponta apenas para o CDN. Isso cria uma camada de indireção onde o domínio de operação interna não aparece em nenhum registro público, dificultando a correlação entre o domínio público é o IP de origem. Essa abordagem só faz sentido se houver necessidade de ocultar completamente a relacao entre domínio e servidor, caso contrário a privacidade WHOIS no domínio principal já é suficiente.

- **Verificação imediata**: consultar `whois effront.gg` e verificar se dados pessoais estão expostos, pois se estiverem, o IP de origem já pode ter sido correlacionado por servicos como SecurityTrails e Shodan.

---

## 2. Arquitetura de CDN duplo (edge + origem)

### Fluxo atual (sem CDN)

```
Usuário --> DNS (A record direto) --> ***REDACTED*** (Caddy) --> Containers
```

O IP de origem está exposto diretamente no DNS, qualquer pessoa que resolva `effront.gg` ou `api.effront.gg` ve o IP real do servidor.

### Fluxo proposto (com Cloudflare)

```
Usuário --> Cloudflare Edge (PoP global)
              |
              | (conexão encriptada, Cloudflare Origin Pull mTLS)
              v
         ***REDACTED*** (Caddy - aceita APENAS IPs Cloudflare)
              |
              v
         Containers (academy-web:3002, academy-api:3001)
```

### Camada 1 - Cloudflare Edge

O Cloudflare atua como reverse proxy na borda, recebendo todo o tráfego do usuário e encaminhando para a origem. Com o modo proxy ativado (nuvem laranja nos registros DNS), o IP de origem fica completamente oculto, pois o DNS resolve para IPs do Cloudflare e nunca para `***REDACTED***`.

Benefícios incluidos:
- **Cache de assets estáticos** (JS, CSS, imagens, fontes) reduz carga na origem
- **Proteção DDoS** (camadas 3, 4 e 7) absorve ataques volumétricos antes que cheguem ao servidor
- **WAF básico** (plano gratuito) bloqueia padrões de ataque conhecidos
- **Anycast global** melhora latencia para usuários distantes do servidor

### Camada 2 - Caddy na origem

O Caddy continua funcionando como reverse proxy na origem, mas agora com uma função adicional: validar que as conexões vem exclusivamente do Cloudflare, rejeitando qualquer tentativa de acesso direto ao IP.

Essa arquitetura de "CDN duplo" significa que ha duas camadas de TLS e proxy: Cloudflare termina o TLS do usuário e abre uma nova conexão TLS para a origem (Caddy), que por sua vez roteia para os containers internos. O modo **Full (Strict)** no Cloudflare garante que ambas as conexões são verificadas criptograficamente.

### Cloudflare Authenticated Origin Pull (mTLS)

Além de restringir por IP, o Cloudflare pode apresentar um certificado cliente ao se conectar a origem, é o Caddy valida esse certificado para garantir que a conexão vem realmente do Cloudflare e não de um atacante que conseguiu um IP da faixa Cloudflare.

Configuração no Caddy para validar o certificado cliente:

```caddy
{
    servers {
        trusted_proxies cloudflare
    }
}

effront.gg {
    tls /etc/caddy/certs/origin.pem /etc/caddy/certs/origin-key.pem {
        client_auth {
            mode require_and_verify
            trusted_ca_cert_file /etc/caddy/certs/cloudflare-origin-pull-ca.pem
        }
    }
    reverse_proxy academy-web:3002
}

api.effront.gg {
    tls /etc/caddy/certs/origin.pem /etc/caddy/certs/origin-key.pem {
        client_auth {
            mode require_and_verify
            trusted_ca_cert_file /etc/caddy/certs/cloudflare-origin-pull-ca.pem
        }
    }
    reverse_proxy academy-api:3001
}
```

---

## 3. Eliminar registros DNS que vazam o IP de origem

### Registros A/AAAA

Todos os registros A e AAAA que apontam para `***REDACTED***` devem estar com proxy ativado (nuvem laranja) no painel do Cloudflare, incluindo:

| Registro | Tipo | Valor | Proxy |
|----------|------|-------|-------|
| `effront.gg` | A | ***REDACTED*** | Sim (proxied) |
| `api.effront.gg` | A | ***REDACTED*** | Sim (proxied) |
| `labs.effront.gg` | A | ***REDACTED*** | Sim (proxied) |
| `www.effront.gg` | CNAME | effront.gg | Sim (proxied) |

Nenhum registro deve ficar em modo "DNS only" (nuvem cinza), pois isso expoe o IP real.

### Registros de email (MX, SPF, DMARC)

Registros MX são a fonte mais comum de vazamento de IP de origem, pois não podem ser proxied pelo Cloudflare. Se o MX apontar para o mesmo servidor (`***REDACTED***`), qualquer pessoa pode descobrir o IP real fazendo `dig MX effront.gg`.

**Regra absoluta**: nunca hospedar email no mesmo IP do servidor web.

Opções recomendadas para email:
- **Google Workspace** (pago, robusto) - MX aponta para `aspmx.l.google.com`
- **Zoho Mail** (plano gratuito para 1 domínio) - MX aponta para `mx.zoho.com`
- **Cloudflare Email Routing** (gratuito, apenas encaminhamento) - MX aponta para Cloudflare, que redireciona para outro email pessoal

Registros recomendados:

```dns
; MX (exemplo com Cloudflare Email Routing)
effront.gg.  MX  10  isaac.mx.cloudflare.net.
effront.gg.  MX  20  linda.mx.cloudflare.net.
effront.gg.  MX  30  amir.mx.cloudflare.net.

; SPF - referênciar APENAS o provedor de email, NUNCA o IP do servidor
effront.gg.  TXT  "v=spf1 include:_spf.mx.cloudflare.net ~all"

; DMARC - relatórios de autenticação de email
_dmarc.effront.gg.  TXT  "v=DMARC1; p=quarantine; rua=mailto:dmarc@effront.gg; pct=100"

; DKIM - configurado pelo provedor de email (varia por provedor)
```

### Subdomínios perigosos

Subdomínios como `mail.effront.gg`, `smtp.effront.gg`, `ftp.effront.gg` ou `direct.effront.gg` sao frequentemente escaneados por ferramentas de reconhecimento. Não criar nenhum subdomínio que aponte diretamente para o IP sem proxy, e remover qualquer subdomínio legado que faca isso.

### Vazamento histórico de IP

Mesmo após migrar para Cloudflare, o IP `***REDACTED***` pode já estár indexado em:
- **SecurityTrails** - histórico completo de DNS
- **Shodan** - scan de portas e banners
- **Censys** - certificados TLS emitidos (Let's Encrypt logs públicos incluem o IP)
- **DNSHistory** / **ViewDNS** - registros históricos

Mitigações pos-migração:
- Se possivel, solicitar novo IP a Hostinger (nem sempre viável em VPS)
- Garantir que o firewall bloqueia todo acesso direto ao IP (seção 5)
- Substituir o certificado Let's Encrypt por Cloudflare Origin CA, que não aparece em Certificate Transparency logs públicos
- Monitorar periodicamente se o IP aparece vinculado ao domínio em ferramentas de OSINT

---

## 4. Certificado gerenciado no edge

### Situação atual

O Caddy usa ACME (Let's Encrypt) para obter certificados TLS automáticamente, o que funciona bem mas tem implicações de segurança:

- Certificados emitidos pelo Let's Encrypt aparecem em **Certificate Transparency (CT) logs** públicos, permitindo que qualquer pessoa descubra todos os domínios e subdomínios associados ao IP
- O ACME challenge requer que o servidor seja acessível na porta 80/443 diretamente, o que complica o bloqueio de IPs nao-Cloudflare
- Se o Cloudflare estiver no caminho, o challenge HTTP-01 pode falhar dependendo da configuração

### Certificado no edge (Cloudflare Universal SSL)

O Cloudflare emite automáticamente um certificado para o domínio no edge (entre usuário e Cloudflare), sem necessidade de configuração. No plano gratuito, é um certificado compartilhado (SAN com outros domínios), e no plano pago (Advanced Certificate Manager, US$10/mes) é um certificado dedicado.

### Certificado de origem (Cloudflare Origin CA)

Para a conexão entre Cloudflare é o servidor de origem, o Cloudflare oferece um **Origin CA certificate** com validade de ate 15 anos, que tem as seguintes vantagens:

- **Não aparece em CT logs** (pois é uma CA privada do Cloudflare)
- **Validade longa** (não precisa renovar a cada 90 dias)
- **Só é válido para conexões vindas do Cloudflare** (não funciona se acessado diretamente, o que é uma feature de segurança)
- **Elimina a necessidade de ACME** no Caddy (configuração mais simples e estável)

### Geração do certificado Origin CA

No painel do Cloudflare:
1. SSL/TLS -> Origin Server -> Create Certificate
2. Selecionar RSA (2048) ou ECDSA
3. Hostnames: `effront.gg`, `*.effront.gg`
4. Validade: 15 anos
5. Salvar o certificado (.pem) é a chave privada (.key)

### Configuração no Caddy

```caddy
effront.gg {
    tls /etc/caddy/certs/origin.pem /etc/caddy/certs/origin-key.pem
    reverse_proxy academy-web:3002
}

api.effront.gg {
    tls /etc/caddy/certs/origin.pem /etc/caddy/certs/origin-key.pem
    reverse_proxy academy-api:3001
}
```

Com isso o Caddy não precisa mais fazer ACME challenges, apenas serve o certificado de origem estático.

### Modo SSL no Cloudflare

Configurar como **Full (Strict)**:
- **Full**: Cloudflare verifica que a origem tem TLS, mas aceita certificados autoassinados
- **Full (Strict)**: Cloudflare verifica que o certificado de origem é válido (Origin CA ou CA pública) - **usar este**
- **Flexible**: Cloudflare conecta na origem sem TLS (inseguro, nunca usar)

---

## 5. Hardening adicional

### 5.1 Firewall no servidor de origem

A medida mais crítica e garantir que o servidor só aceita conexões do Cloudflare nas portas HTTP/HTTPS, bloqueando todo acesso direto.

**Script nftables** (substituto moderno do iptables):

```bash
#!/usr/bin/nft -f

flush ruleset

table inet filter {
    set cloudflare_ipv4 {
        type ipv4_addr
        flags interval
        elements = {
            173.245.48.0/20,
            103.21.244.0/22,
            103.22.200.0/22,
            103.31.4.0/22,
            141.101.64.0/18,
            108.162.192.0/18,
            190.93.240.0/20,
            188.114.96.0/20,
            197.234.240.0/22,
            198.41.128.0/17,
            162.158.0.0/15,
            104.16.0.0/13,
            104.24.0.0/14,
            172.64.0.0/13,
            131.0.72.0/22
        }
    }

    set cloudflare_ipv6 {
        type ipv6_addr
        flags interval
        elements = {
            2400:cb00::/32,
            2606:4700::/32,
            2803:f800::/32,
            2405:b500::/32,
            2405:8100::/32,
            2a06:98c0::/29,
            2c0f:f248::/32
        }
    }

    chain input {
        type filter hook input priority 0; policy drop;

        # Loopback
        iif lo accept

        # Conexões estabelecidas
        ct state established,related accept

        # SSH - restringir a IPs específicos (substituir pelo IP de casa/VPN)
        tcp dport 22 ip saddr { INSERIR_IP_ADMIN_AQUI } accept

        # HTTP/HTTPS - apenas Cloudflare
        tcp dport { 80, 443 } ip saddr @cloudflare_ipv4 accept
        tcp dport { 80, 443 } ip6 saddr @cloudflare_ipv6 accept

        # ICMP básico (ping)
        icmp type echo-request limit rate 10/second accept
        icmpv6 type { echo-request, nd-neighbor-solicit, nd-router-advert, nd-neighbor-advert } accept

        # WireGuard VPN (porta padrão 51820/UDP)
        udp dport 51820 accept

        # Log e drop do resto
        log prefix "nftables-drop: " limit rate 5/minute
        drop
    }

    chain forward {
        type filter hook forward priority 0; policy drop;
        # Docker gerencia forward rules via iptables/nftables próprio
        ct state established,related accept
    }

    chain output {
        type filter hook output priority 0; policy accept;
    }
}
```

**Importante**: as faixas de IP do Cloudflare mudam ocasionalmente, é preciso manter esse conjunto atualizado. Cloudflare pública a lista em `https://www.cloudflare.com/ips-v4` e `https://www.cloudflare.com/ips-v6`. Criar um cron job semanal que atualiza o conjunto automáticamente.

### 5.2 WAF e rate limiting no Cloudflare

**Regras WAF recomendadas (plano gratuito)**:
- Ativar o "Cloudflare Managed Ruleset" (proteção contra SQLi, XSS, RCE, LFI)
- Ativar o "OWASP Core Ruleset" com sensibilidade media
- Criar regra customizada para bloquear requests com `User-Agent` vazio ou suspeito

**Rate limiting**:
- `api.effront.gg/api/v1/sessions` (login): máximo 10 requests/minuto por IP
- `api.effront.gg/api/v1/registrations` (registro): máximo 5 requests/minuto por IP
- `api.effront.gg/api/v1/*` (API geral): máximo 120 requests/minuto por IP
- Resposta em caso de excesso: 429 Too Many Requests com Retry-After header

**Bot management (plano gratuito)**:
- Ativar "Bot Fight Mode" para bloquear bots automatizados conhecidos
- Configurar challenge page para requests suspeitos (Turnstile/managed challenge)

### 5.3 Security headers

Configurar via Cloudflare Transform Rules ou diretamente no Caddy:

```caddy
(security_headers) {
    header {
        Strict-Transport-Security "max-age=31536000; includeSubDomains; preload"
        X-Content-Type-Options "nosniff"
        X-Frame-Options "SAMEORIGIN"
        Referrer-Policy "strict-origin-when-cross-origin"
        Permissions-Policy "camera=(), microphone=(), geolocation=(), payment=()"
        X-XSS-Protection "0"
        -Server
        -X-Powered-By
    }
}

effront.gg {
    import security_headers
    # ... resto da config
}

api.effront.gg {
    import security_headers
    header {
        Content-Security-Policy "default-src 'none'; frame-ancestors 'none'"
    }
    # ... resto da config
}
```

**CSP para o frontend** (effront.gg) deve ser mais permissivo para permitir scripts e estilos do Nuxt, configurar com `default-src 'self'` e adicionar exceções conforme necessário.

### 5.4 Ocultar versões de software

No Caddy, o header `Server: Caddy` já é removido com `header -Server` acima.

No Puma (Rails), adicionar ao `config/puma.rb`:

```ruby
# Não expor versão do Puma no header Server
# Puma já não envia por padrão em modo API-only, mas garantir:
lowlevel_error_handler do |e, env, status, headers, body|
  headers.delete("Server")
  [status, headers, body]
end
```

No `config/environments/production.rb`, garantir que Rails não exponha informações de debug:

```ruby
config.consider_all_requests_local = false
config.action_dispatch.show_exceptions = :rescuable
```

### 5.5 Proteção adicional contra enumeração

- **Desabilitar listagem de diretorio** (Caddy não faz isso por padrão, mas verificar)
- **Rate limit em endpoints de enumeração** (login, registro, reset de senha)
- **Respostas genericas** em erros de autenticação ("credenciais inválidas" em vez de "usuário não encontrado" vs "senha incorreta")

---

## 6. Plano de migração (passo a passo)

Ordem de execução projetada para zero downtime, cada etapa e reversível.

### Etapa 1 - Preparação (sem impacto em produção)

1. **Verificar WHOIS atual**: executar `whois effront.gg` e documentar quais dados estão expostos
2. **Ativar WHOIS privacy** no registrar atual, se disponível
3. **Criar conta Cloudflare** (plano gratuito) em `dash.cloudflare.com`
4. **Adicionar domínio** `effront.gg` ao Cloudflare - ele vai escanear os registros DNS existentes
5. **Revisar registros importados** pelo Cloudflare, garantir que todos os registros necessários foram detectados, ajustando manualmente qualquer registro faltante

### Etapa 2 - Gerar certificados de origem (sem impacto)

6. **Gerar Cloudflare Origin CA certificate** no painel SSL/TLS -> Origin Server, com hostnames `effront.gg` e `*.effront.gg`, validade 15 anos
7. **Salvar** o certificado em `/etc/caddy/certs/origin.pem` é a chave em `/etc/caddy/certs/origin-key.pem` no servidor
8. **Baixar** o certificado CA do Cloudflare para Authenticated Origin Pull de `https://developers.cloudflare.com/ssl/origin-configuration/authenticated-origin-pull/`, salvar em `/etc/caddy/certs/cloudflare-origin-pull-ca.pem`

### Etapa 3 - Preparar Caddy (sem impacto ainda)

9. **Fazer backup** do Caddyfile atual: `cp /etc/caddy/Caddyfile /etc/caddy/Caddyfile.bak.$(date +%Y%m%d)`
10. **Criar novo Caddyfile** com as configurações de TLS usando Origin CA e mTLS (conforme seções 2 e 4), mas NAO aplicar ainda
11. **Validar** a sintaxe do novo Caddyfile: `caddy validate --config /etc/caddy/Caddyfile.new`

### Etapa 4 - Migrar DNS para Cloudflare (janela crítica - 5 a 10 minutos)

12. **No registrar atual**, alterar os nameservers para os fornecidos pelo Cloudflare (ex: `anna.ns.cloudflare.com`, `bob.ns.cloudflare.com`)
13. **Aguardar propagação** - o Cloudflare mostra status "Active" quando detectar os nameservers, pode levar de minutos a 24 horas, mas geralmente e rápido
14. **Verificar** que o domínio está ativo no Cloudflare: `dig effront.gg` deve retornar IPs do Cloudflare
15. **Garantir** que todos os registros A/AAAA estão com proxy ativado (nuvem laranja)

### Etapa 5 - Configurar SSL no Cloudflare

16. **Definir modo SSL** como "Full" (não "Strict" ainda, pois o Caddy ainda usa Let's Encrypt)
17. **Verificar** que o site funciona normalmente atraves do Cloudflare
18. **Ativar** "Always Use HTTPS" e "Automatic HTTPS Rewrites" no painel

### Etapa 6 - Trocar certificado no Caddy

19. **Aplicar novo Caddyfile** com Origin CA: `cp /etc/caddy/Caddyfile.new /etc/caddy/Caddyfile`
20. **Recarregar Caddy**: `caddy reload --config /etc/caddy/Caddyfile` (reload graceful, sem downtime)
21. **Verificar** que o site continua funcionando
22. **Mudar modo SSL** no Cloudflare para "Full (Strict)"
23. **Verificar** novamente que tudo funciona com o modo estrito

### Etapa 7 - Ativar Authenticated Origin Pull

24. **Ativar** "Authenticated Origin Pulls" no painel Cloudflare (SSL/TLS -> Origin Server)
25. **Atualizar Caddyfile** para exigir certificado cliente do Cloudflare (configuração `client_auth` da seção 2)
26. **Recarregar Caddy** e verificar
27. **Testar** acesso direto ao IP (`curl -k https://***REDACTED***`) - deve falhar com erro de certificado cliente

### Etapa 8 - Bloquear firewall

28. **Aplicar regras nftables** (seção 5.1) em modo permissivo primeiro (log sem drop) por 24 horas para identificar tráfego legitimo que possa ser bloqueado
29. **Verificar logs** para garantir que nenhum tráfego legitimo sera bloqueado
30. **Ativar policy drop** no firewall
31. **Testar** acesso direto ao IP nas portas 80/443 - deve ser bloqueado
32. **Testar** acesso via Cloudflare - deve funcionar normalmente
33. **Testar** SSH - deve funcionar do IP admin

### Etapa 9 - Configurar email (se aplicavel)

34. **Configurar Cloudflare Email Routing** ou provedor externo de email
35. **Remover** qualquer registro MX que aponte para `***REDACTED***`
36. **Adicionar** registros SPF, DKIM e DMARC conforme seção 3
37. **Testar** envio e recebimento de email

### Etapa 10 - WAF e segurança no edge

38. **Ativar** Cloudflare Managed Ruleset no WAF
39. **Configurar rate limiting** nos endpoints críticos (login, registro)
40. **Ativar Bot Fight Mode**
41. **Adicionar security headers** via Caddy ou Cloudflare Transform Rules
42. **Testar** que a aplicação funciona normalmente com todas as protecoes ativas

### Etapa 11 - Validação final

43. **Verificar** que `dig effront.gg` retorna apenas IPs Cloudflare
44. **Verificar** que `dig MX effront.gg` não expoe o IP de origem
45. **Consultar** SecurityTrails e Shodan para ver se o IP histórico ainda aparece vinculado
46. **Testar** todos os fluxos da aplicação (login, registro, aulas, trilhas, certificados)
47. **Monitorar** logs do Cloudflare e do Caddy por 48 horas para detectar anomalias

---

## Resumo de custos

| Item | Custo |
|------|-------|
| Cloudflare plano gratuito (CDN, DDoS, WAF básico, DNS) | Gratuito |
| Cloudflare Email Routing | Gratuito |
| WHOIS privacy (Cloudflare Registrar) | Incluso no registro |
| Origin CA certificate | Gratuito |
| Advanced Certificate Manager (certificado dedicado no edge) | US$10/mes (opcional) |
| Cloudflare Pro (WAF avançado, mais regras de rate limit) | US$20/mes (opcional) |

O plano gratuito do Cloudflare cobre todas as necessidades básicas de segurança descritas neste documento, os planos pagos adicionam funcionalidades avançadas mas não são obrigatórios para a proteção inicial.

---

## Rollback

Caso algo de errado durante a migração:

1. **DNS**: alterar nameservers de volta para o registrar original (propagação pode levar horas)
2. **Caddy**: restaurar backup do Caddyfile com `cp /etc/caddy/Caddyfile.bak.* /etc/caddy/Caddyfile && caddy reload`
3. **Firewall**: limpar regras com `nft flush ruleset` e restaurar politica padrão
4. **SSL**: se o Cloudflare estiver ativo, mudar modo para "Flexible" temporariamente enquanto restaura o Let's Encrypt no Caddy

Cada etapa do plano pode ser revertida independentemente, e nenhuma etapa depende de outra de forma irreversível.
