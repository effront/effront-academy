# Hardening de Dominio e Infraestrutura - Effront Academy

**Status**: Plano (nenhuma alteracao aplicada)
**Dominio**: effront.gg
**Servidor origem**: 189.12.99.116 (Hostinger KVM 2)
**Data**: 2026-12-06

---

## 1. Dominio intermediario e privacidade WHOIS

### Problema

Quando um dominio e registrado, os dados do proprietario (nome, email, endereco, telefone) ficam expostos publicamente no WHOIS, o que permite que atacantes identifiquem a pessoa responsavel e direcionem ataques de engenharia social, alem de vincular o dominio a outros ativos do mesmo proprietario.

### Privacidade WHOIS no TLD .gg

O TLD `.gg` (Guernsey) e gerenciado pela Island Networks, que permite redacao de dados WHOIS conforme GDPR por ser jurisdicao europeia, porem nem todos os registrars intermediarios aplicam essa protecao automaticamente. E necessario verificar se o registrar atual do `effront.gg` oferece WHOIS privacy e, caso contrario, considerar transferencia para um que ofereca.

### Recomendacoes

- **Cloudflare Registrar**: oferece WHOIS privacy gratuito e integrado para todos os TLDs suportados, sem custo adicional alem do preco de registro/renovacao. Se o TLD `.gg` for suportado pelo Cloudflare Registrar, transferir o dominio para la elimina a exposicao WHOIS e simplifica a integracao com o CDN.

- **Dominio intermediario (opcional, camada extra)**: registrar um segundo dominio (por exemplo em `.com` ou `.net`) que aponte para a infraestrutura real, enquanto `effront.gg` aponta apenas para o CDN. Isso cria uma camada de indirecao onde o dominio de operacao interna nao aparece em nenhum registro publico, dificultando a correlacao entre o dominio publico e o IP de origem. Essa abordagem so faz sentido se houver necessidade de ocultar completamente a relacao entre dominio e servidor, caso contrario a privacidade WHOIS no dominio principal ja e suficiente.

- **Verificacao imediata**: consultar `whois effront.gg` e verificar se dados pessoais estao expostos, pois se estiverem, o IP de origem ja pode ter sido correlacionado por servicos como SecurityTrails e Shodan.

---

## 2. Arquitetura de CDN duplo (edge + origem)

### Fluxo atual (sem CDN)

```
Usuario --> DNS (A record direto) --> 189.12.99.116 (Caddy) --> Containers
```

O IP de origem esta exposto diretamente no DNS, qualquer pessoa que resolva `effront.gg` ou `api.effront.gg` ve o IP real do servidor.

### Fluxo proposto (com Cloudflare)

```
Usuario --> Cloudflare Edge (PoP global)
              |
              | (conexao encriptada, Cloudflare Origin Pull mTLS)
              v
         189.12.99.116 (Caddy - aceita APENAS IPs Cloudflare)
              |
              v
         Containers (academy-web:3002, academy-api:3001)
```

### Camada 1 - Cloudflare Edge

O Cloudflare atua como reverse proxy na borda, recebendo todo o trafego do usuario e encaminhando para a origem. Com o modo proxy ativado (nuvem laranja nos registros DNS), o IP de origem fica completamente oculto, pois o DNS resolve para IPs do Cloudflare e nunca para `189.12.99.116`.

Beneficios incluidos:
- **Cache de assets estaticos** (JS, CSS, imagens, fontes) reduz carga na origem
- **Protecao DDoS** (camadas 3, 4 e 7) absorve ataques volumetricos antes que cheguem ao servidor
- **WAF basico** (plano gratuito) bloqueia padroes de ataque conhecidos
- **Anycast global** melhora latencia para usuarios distantes do servidor

### Camada 2 - Caddy na origem

O Caddy continua funcionando como reverse proxy na origem, mas agora com uma funcao adicional: validar que as conexoes vem exclusivamente do Cloudflare, rejeitando qualquer tentativa de acesso direto ao IP.

Essa arquitetura de "CDN duplo" significa que ha duas camadas de TLS e proxy: Cloudflare termina o TLS do usuario e abre uma nova conexao TLS para a origem (Caddy), que por sua vez roteia para os containers internos. O modo **Full (Strict)** no Cloudflare garante que ambas as conexoes sao verificadas criptograficamente.

### Cloudflare Authenticated Origin Pull (mTLS)

Alem de restringir por IP, o Cloudflare pode apresentar um certificado cliente ao se conectar a origem, e o Caddy valida esse certificado para garantir que a conexao vem realmente do Cloudflare e nao de um atacante que conseguiu um IP da faixa Cloudflare.

Configuracao no Caddy para validar o certificado cliente:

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

Todos os registros A e AAAA que apontam para `189.12.99.116` devem estar com proxy ativado (nuvem laranja) no painel do Cloudflare, incluindo:

| Registro | Tipo | Valor | Proxy |
|----------|------|-------|-------|
| `effront.gg` | A | 189.12.99.116 | Sim (proxied) |
| `api.effront.gg` | A | 189.12.99.116 | Sim (proxied) |
| `labs.effront.gg` | A | 189.12.99.116 | Sim (proxied) |
| `www.effront.gg` | CNAME | effront.gg | Sim (proxied) |

Nenhum registro deve ficar em modo "DNS only" (nuvem cinza), pois isso expoe o IP real.

### Registros de email (MX, SPF, DMARC)

Registros MX sao a fonte mais comum de vazamento de IP de origem, pois nao podem ser proxied pelo Cloudflare. Se o MX apontar para o mesmo servidor (`189.12.99.116`), qualquer pessoa pode descobrir o IP real fazendo `dig MX effront.gg`.

**Regra absoluta**: nunca hospedar email no mesmo IP do servidor web.

Opcoes recomendadas para email:
- **Google Workspace** (pago, robusto) - MX aponta para `aspmx.l.google.com`
- **Zoho Mail** (plano gratuito para 1 dominio) - MX aponta para `mx.zoho.com`
- **Cloudflare Email Routing** (gratuito, apenas encaminhamento) - MX aponta para Cloudflare, que redireciona para outro email pessoal

Registros recomendados:

```dns
; MX (exemplo com Cloudflare Email Routing)
effront.gg.  MX  10  isaac.mx.cloudflare.net.
effront.gg.  MX  20  linda.mx.cloudflare.net.
effront.gg.  MX  30  amir.mx.cloudflare.net.

; SPF - referenciar APENAS o provedor de email, NUNCA o IP do servidor
effront.gg.  TXT  "v=spf1 include:_spf.mx.cloudflare.net ~all"

; DMARC - relatorios de autenticacao de email
_dmarc.effront.gg.  TXT  "v=DMARC1; p=quarantine; rua=mailto:dmarc@effront.gg; pct=100"

; DKIM - configurado pelo provedor de email (varia por provedor)
```

### Subdominios perigosos

Subdominios como `mail.effront.gg`, `smtp.effront.gg`, `ftp.effront.gg` ou `direct.effront.gg` sao frequentemente escaneados por ferramentas de reconhecimento. Nao criar nenhum subdominio que aponte diretamente para o IP sem proxy, e remover qualquer subdominio legado que faca isso.

### Vazamento historico de IP

Mesmo apos migrar para Cloudflare, o IP `189.12.99.116` pode ja estar indexado em:
- **SecurityTrails** - historico completo de DNS
- **Shodan** - scan de portas e banners
- **Censys** - certificados TLS emitidos (Let's Encrypt logs publicos incluem o IP)
- **DNSHistory** / **ViewDNS** - registros historicos

Mitigacoes pos-migracao:
- Se possivel, solicitar novo IP a Hostinger (nem sempre viavel em VPS)
- Garantir que o firewall bloqueia todo acesso direto ao IP (secao 5)
- Substituir o certificado Let's Encrypt por Cloudflare Origin CA, que nao aparece em Certificate Transparency logs publicos
- Monitorar periodicamente se o IP aparece vinculado ao dominio em ferramentas de OSINT

---

## 4. Certificado gerenciado no edge

### Situacao atual

O Caddy usa ACME (Let's Encrypt) para obter certificados TLS automaticamente, o que funciona bem mas tem implicacoes de seguranca:

- Certificados emitidos pelo Let's Encrypt aparecem em **Certificate Transparency (CT) logs** publicos, permitindo que qualquer pessoa descubra todos os dominios e subdominios associados ao IP
- O ACME challenge requer que o servidor seja acessivel na porta 80/443 diretamente, o que complica o bloqueio de IPs nao-Cloudflare
- Se o Cloudflare estiver no caminho, o challenge HTTP-01 pode falhar dependendo da configuracao

### Certificado no edge (Cloudflare Universal SSL)

O Cloudflare emite automaticamente um certificado para o dominio no edge (entre usuario e Cloudflare), sem necessidade de configuracao. No plano gratuito, e um certificado compartilhado (SAN com outros dominios), e no plano pago (Advanced Certificate Manager, US$10/mes) e um certificado dedicado.

### Certificado de origem (Cloudflare Origin CA)

Para a conexao entre Cloudflare e o servidor de origem, o Cloudflare oferece um **Origin CA certificate** com validade de ate 15 anos, que tem as seguintes vantagens:

- **Nao aparece em CT logs** (pois e uma CA privada do Cloudflare)
- **Validade longa** (nao precisa renovar a cada 90 dias)
- **So e valido para conexoes vindas do Cloudflare** (nao funciona se acessado diretamente, o que e uma feature de seguranca)
- **Elimina a necessidade de ACME** no Caddy (configuracao mais simples e estavel)

### Geracao do certificado Origin CA

No painel do Cloudflare:
1. SSL/TLS -> Origin Server -> Create Certificate
2. Selecionar RSA (2048) ou ECDSA
3. Hostnames: `effront.gg`, `*.effront.gg`
4. Validade: 15 anos
5. Salvar o certificado (.pem) e a chave privada (.key)

### Configuracao no Caddy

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

Com isso o Caddy nao precisa mais fazer ACME challenges, apenas serve o certificado de origem estatico.

### Modo SSL no Cloudflare

Configurar como **Full (Strict)**:
- **Full**: Cloudflare verifica que a origem tem TLS, mas aceita certificados autoassinados
- **Full (Strict)**: Cloudflare verifica que o certificado de origem e valido (Origin CA ou CA publica) - **usar este**
- **Flexible**: Cloudflare conecta na origem sem TLS (inseguro, nunca usar)

---

## 5. Hardening adicional

### 5.1 Firewall no servidor de origem

A medida mais critica e garantir que o servidor so aceita conexoes do Cloudflare nas portas HTTP/HTTPS, bloqueando todo acesso direto.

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

        # Conexoes estabelecidas
        ct state established,related accept

        # SSH - restringir a IPs especificos (substituir pelo IP de casa/VPN)
        tcp dport 22 ip saddr { INSERIR_IP_ADMIN_AQUI } accept

        # HTTP/HTTPS - apenas Cloudflare
        tcp dport { 80, 443 } ip saddr @cloudflare_ipv4 accept
        tcp dport { 80, 443 } ip6 saddr @cloudflare_ipv6 accept

        # ICMP basico (ping)
        icmp type echo-request limit rate 10/second accept
        icmpv6 type { echo-request, nd-neighbor-solicit, nd-router-advert, nd-neighbor-advert } accept

        # WireGuard VPN (porta padrao 51820/UDP)
        udp dport 51820 accept

        # Log e drop do resto
        log prefix "nftables-drop: " limit rate 5/minute
        drop
    }

    chain forward {
        type filter hook forward priority 0; policy drop;
        # Docker gerencia forward rules via iptables/nftables proprio
        ct state established,related accept
    }

    chain output {
        type filter hook output priority 0; policy accept;
    }
}
```

**Importante**: as faixas de IP do Cloudflare mudam ocasionalmente, e preciso manter esse conjunto atualizado. Cloudflare publica a lista em `https://www.cloudflare.com/ips-v4` e `https://www.cloudflare.com/ips-v6`. Criar um cron job semanal que atualiza o conjunto automaticamente.

### 5.2 WAF e rate limiting no Cloudflare

**Regras WAF recomendadas (plano gratuito)**:
- Ativar o "Cloudflare Managed Ruleset" (protecao contra SQLi, XSS, RCE, LFI)
- Ativar o "OWASP Core Ruleset" com sensibilidade media
- Criar regra customizada para bloquear requests com `User-Agent` vazio ou suspeito

**Rate limiting**:
- `api.effront.gg/api/v1/sessions` (login): maximo 10 requests/minuto por IP
- `api.effront.gg/api/v1/registrations` (registro): maximo 5 requests/minuto por IP
- `api.effront.gg/api/v1/*` (API geral): maximo 120 requests/minuto por IP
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

**CSP para o frontend** (effront.gg) deve ser mais permissivo para permitir scripts e estilos do Nuxt, configurar com `default-src 'self'` e adicionar excecoes conforme necessario.

### 5.4 Ocultar versoes de software

No Caddy, o header `Server: Caddy` ja e removido com `header -Server` acima.

No Puma (Rails), adicionar ao `config/puma.rb`:

```ruby
# Nao expor versao do Puma no header Server
# Puma ja nao envia por padrao em modo API-only, mas garantir:
lowlevel_error_handler do |e, env, status, headers, body|
  headers.delete("Server")
  [status, headers, body]
end
```

No `config/environments/production.rb`, garantir que Rails nao exponha informacoes de debug:

```ruby
config.consider_all_requests_local = false
config.action_dispatch.show_exceptions = :rescuable
```

### 5.5 Protecao adicional contra enumeracao

- **Desabilitar listagem de diretorio** (Caddy nao faz isso por padrao, mas verificar)
- **Rate limit em endpoints de enumeracao** (login, registro, reset de senha)
- **Respostas genericas** em erros de autenticacao ("credenciais invalidas" em vez de "usuario nao encontrado" vs "senha incorreta")

---

## 6. Plano de migracao (passo a passo)

Ordem de execucao projetada para zero downtime, cada etapa e reversivel.

### Etapa 1 - Preparacao (sem impacto em producao)

1. **Verificar WHOIS atual**: executar `whois effront.gg` e documentar quais dados estao expostos
2. **Ativar WHOIS privacy** no registrar atual, se disponivel
3. **Criar conta Cloudflare** (plano gratuito) em `dash.cloudflare.com`
4. **Adicionar dominio** `effront.gg` ao Cloudflare - ele vai escanear os registros DNS existentes
5. **Revisar registros importados** pelo Cloudflare, garantir que todos os registros necessarios foram detectados, ajustando manualmente qualquer registro faltante

### Etapa 2 - Gerar certificados de origem (sem impacto)

6. **Gerar Cloudflare Origin CA certificate** no painel SSL/TLS -> Origin Server, com hostnames `effront.gg` e `*.effront.gg`, validade 15 anos
7. **Salvar** o certificado em `/etc/caddy/certs/origin.pem` e a chave em `/etc/caddy/certs/origin-key.pem` no servidor
8. **Baixar** o certificado CA do Cloudflare para Authenticated Origin Pull de `https://developers.cloudflare.com/ssl/origin-configuration/authenticated-origin-pull/`, salvar em `/etc/caddy/certs/cloudflare-origin-pull-ca.pem`

### Etapa 3 - Preparar Caddy (sem impacto ainda)

9. **Fazer backup** do Caddyfile atual: `cp /etc/caddy/Caddyfile /etc/caddy/Caddyfile.bak.$(date +%Y%m%d)`
10. **Criar novo Caddyfile** com as configuracoes de TLS usando Origin CA e mTLS (conforme secoes 2 e 4), mas NAO aplicar ainda
11. **Validar** a sintaxe do novo Caddyfile: `caddy validate --config /etc/caddy/Caddyfile.new`

### Etapa 4 - Migrar DNS para Cloudflare (janela critica - 5 a 10 minutos)

12. **No registrar atual**, alterar os nameservers para os fornecidos pelo Cloudflare (ex: `anna.ns.cloudflare.com`, `bob.ns.cloudflare.com`)
13. **Aguardar propagacao** - o Cloudflare mostra status "Active" quando detectar os nameservers, pode levar de minutos a 24 horas, mas geralmente e rapido
14. **Verificar** que o dominio esta ativo no Cloudflare: `dig effront.gg` deve retornar IPs do Cloudflare
15. **Garantir** que todos os registros A/AAAA estao com proxy ativado (nuvem laranja)

### Etapa 5 - Configurar SSL no Cloudflare

16. **Definir modo SSL** como "Full" (nao "Strict" ainda, pois o Caddy ainda usa Let's Encrypt)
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
25. **Atualizar Caddyfile** para exigir certificado cliente do Cloudflare (configuracao `client_auth` da secao 2)
26. **Recarregar Caddy** e verificar
27. **Testar** acesso direto ao IP (`curl -k https://189.12.99.116`) - deve falhar com erro de certificado cliente

### Etapa 8 - Bloquear firewall

28. **Aplicar regras nftables** (secao 5.1) em modo permissivo primeiro (log sem drop) por 24 horas para identificar trafego legitimo que possa ser bloqueado
29. **Verificar logs** para garantir que nenhum trafego legitimo sera bloqueado
30. **Ativar policy drop** no firewall
31. **Testar** acesso direto ao IP nas portas 80/443 - deve ser bloqueado
32. **Testar** acesso via Cloudflare - deve funcionar normalmente
33. **Testar** SSH - deve funcionar do IP admin

### Etapa 9 - Configurar email (se aplicavel)

34. **Configurar Cloudflare Email Routing** ou provedor externo de email
35. **Remover** qualquer registro MX que aponte para `189.12.99.116`
36. **Adicionar** registros SPF, DKIM e DMARC conforme secao 3
37. **Testar** envio e recebimento de email

### Etapa 10 - WAF e seguranca no edge

38. **Ativar** Cloudflare Managed Ruleset no WAF
39. **Configurar rate limiting** nos endpoints criticos (login, registro)
40. **Ativar Bot Fight Mode**
41. **Adicionar security headers** via Caddy ou Cloudflare Transform Rules
42. **Testar** que a aplicacao funciona normalmente com todas as protecoes ativas

### Etapa 11 - Validacao final

43. **Verificar** que `dig effront.gg` retorna apenas IPs Cloudflare
44. **Verificar** que `dig MX effront.gg` nao expoe o IP de origem
45. **Consultar** SecurityTrails e Shodan para ver se o IP historico ainda aparece vinculado
46. **Testar** todos os fluxos da aplicacao (login, registro, aulas, trilhas, certificados)
47. **Monitorar** logs do Cloudflare e do Caddy por 48 horas para detectar anomalias

---

## Resumo de custos

| Item | Custo |
|------|-------|
| Cloudflare plano gratuito (CDN, DDoS, WAF basico, DNS) | Gratuito |
| Cloudflare Email Routing | Gratuito |
| WHOIS privacy (Cloudflare Registrar) | Incluso no registro |
| Origin CA certificate | Gratuito |
| Advanced Certificate Manager (certificado dedicado no edge) | US$10/mes (opcional) |
| Cloudflare Pro (WAF avancado, mais regras de rate limit) | US$20/mes (opcional) |

O plano gratuito do Cloudflare cobre todas as necessidades basicas de seguranca descritas neste documento, os planos pagos adicionam funcionalidades avancadas mas nao sao obrigatorios para a protecao inicial.

---

## Rollback

Caso algo de errado durante a migracao:

1. **DNS**: alterar nameservers de volta para o registrar original (propagacao pode levar horas)
2. **Caddy**: restaurar backup do Caddyfile com `cp /etc/caddy/Caddyfile.bak.* /etc/caddy/Caddyfile && caddy reload`
3. **Firewall**: limpar regras com `nft flush ruleset` e restaurar politica padrao
4. **SSL**: se o Cloudflare estiver ativo, mudar modo para "Flexible" temporariamente enquanto restaura o Let's Encrypt no Caddy

Cada etapa do plano pode ser revertida independentemente, e nenhuma etapa depende de outra de forma irreversivel.
