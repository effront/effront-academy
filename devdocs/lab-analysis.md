# Effront Academy - Analise de Labs e Proposta de Labs Proprios

Documento gerado em 2026-12-08. Analise do estado atual dos labs, mapeamento do material CatSec (207 writeups TryHackMe), gap analysis e proposta de labs proprios para a plataforma.

---

## Estado Atual

### Lab Templates Existentes

| Template | Imagem Docker | RAM | Portas | Dificuldade | Categoria |
|----------|--------------|-----|--------|-------------|-----------|
| DVWA | vulnerables/web-dvwa | 200MB | 80 | beginner | web |
| Juice Shop | bkimminich/juice-shop | 300MB | 3000 | intermediate | web |
| WebGoat | webgoat/webgoat | 400MB | 8080, 9090 | beginner | web |

**Limitacoes dos templates atuais:**
- Todos sao projetos open-source conhecidos e amplamente documentados (solucoes facilmente encontraveis online)
- Todos sao categoria "web" - zero cobertura de infra, privesc, crypto, forense, rede
- Nao tem sistema de flags (os challenges sao internos de cada app, nao integrados com a plataforma)
- Nao tem vinculo direto com aulas especificas (lab_sessions tem lesson_id mas nenhum template e mapeado)
- DVWA e WebGoat sao "beginner" mas cobrem topicos avancados internamente, dificuldade nao granular

### Schema do LabTemplate

```
lab_templates (UUID):
  - name (string, NOT NULL)
  - docker_image (string, NOT NULL, UNIQUE)
  - ram_limit (integer, default 300)
  - exposed_ports (jsonb, default [])
  - description (text)
  - difficulty (string: beginner/intermediate/advanced)
  - category (string)
  - timestamps
```

**Campos ausentes para labs proprios:**
- `flag_hash` ou `flags` (jsonb) - para validacao de flags
- `lesson_id` ou `course_module_id` - vinculo direto com conteudo
- `instructions` ou `objectives` (text/jsonb) - briefing do lab
- `time_limit` (integer) - tempo maximo do lab
- `solution_available` (boolean) - se hint/solucao esta disponivel
- `xp_reward` (integer) - XP por completar
- `prerequisites` (jsonb) - labs anteriores necessarios
- `tags` (jsonb) - para busca/filtro

### Modulos e Aulas do Curriculo

| # | Modulo | Aulas | Topicos Cobertos | Labs Necessarios |
|---|--------|-------|------------------|------------------|
| 1 | Fundamentos de Seguranca | 4 | CIA triad, atacantes, metodologias, legalidade | Nenhum (teoria) |
| 2 | Reconhecimento e Enumeracao | 4 | OSINT, Nmap, DNS enum, Web enum | Nmap scan, DNS enum, dir bruteforce |
| 3 | Vulnerabilidades Web | 5 | OWASP Top 10, XSS, SQLi, SSRF, IDOR | SQLi lab, XSS lab, SSRF lab, IDOR lab |
| 4 | Exploracao de Infraestrutura | 4 | Shells reversos, privesc Linux/Windows, pivoting | Shell lab, privesc Linux, privesc Windows |
| 5 | Pos-Exploracao e Persistencia | 5 | Persistencia Linux/Windows, lateral movement, evasao, exfiltracao | Post-exploitation lab |
| 6 | Redes e Protocolos | 5 | OSI/TCP-IP, Wireshark, ARP spoofing, DNS attacks, Wi-Fi | Wireshark lab, MITM lab |
| 7 | Forense e Resposta a Incidentes | 5 | Logs, forense de memoria, disco, threat hunting, SIEM | Volatility lab, log analysis lab |
| 8 | Criptografia, TLS e PQC | 26 | AES, RSA, ECC, TLS, padding oracle, JWT, PQC | ECB/CBC lab, RSA/ECC lab, auditoria TLS lab, padding oracle lab, handshake hibrido lab |

**Total: 58 aulas, 8 modulos, 6 trilhas**

### Arquitetura de Provisionamento

- Lab server: 189.12.99.116 (Hostinger KVM 2)
- Orchestrator: FastAPI + Docker SDK rodando em host network
- Isolacao: WireGuard VPN com subnets /24 por usuario (10.13.X.0/24)
- Comunicacao: Rails -> HTTP com Bearer token -> orchestrator
- Containers rodam na bridge network do Docker, roteados via iptables/WireGuard
- Sesoes tem expires_at com cleanup job (LabCleanupJob via Sidekiq)

---

## Material Disponivel (CatSec Writeups)

### Categorizacao por Area (207 writeups)

#### 1. Vulnerabilidades Web (38 writeups)
**Topicos cobertos:** SQLi (error-based, boolean-based, union-based, blind, automacao com sqlmap), XSS (stored, reflected, DOM-based, filter evasion, keylogger, port scanning via XSS), XXE (in-band, OOB, leitura de arquivos), SSRF (basic, bypass filters, decimal/hex encoding, port scanning, file reading), LFI (path traversal, null byte, log poisoning), upload vulnerabilities (client-side bypass, server-side bypass, extension filter, magic number, MIME type), command injection (blind, active), IDOR, CSP bypass, CSRF

**Writeups chave:**
- SQL Injection - 596 linhas, cobre error-based, boolean-based, union-based, sqlmap
- Cross-site Scripting - 323 linhas, stored/reflected/DOM, filter evasion, BeEF
- XXE - 299 linhas, DTD, entity injection, file reading
- SSRF - 285 linhas, payloads, bypass filters, port scanning, file reading
- LFI / LFI Basics - path traversal, SSH key extraction
- Upload Vulnerabilities - 787 linhas, client/server bypass, magic numbers, RCE
- Injection - command injection basico/blind/active
- Content Security Policy - 317 linhas, bypass CSP, JSONP, exfiltration
- OWASP Top 10 / OWASP Juice Shop / WebAppSec 101 / ZTH Web 2 / ZTH Obscure Web Vulns

**Scripts/ferramentas incluidos:**
- `ssrf.sh` e `ip2dh.py` (SSRF bypass com decimal/hex)
- `revshell.js` e `revshell.jpg` (upload vuln payloads)
- Payloads XSS com cookie stealing e keylogger

#### 2. Privilege Escalation (12 writeups)
**Topicos cobertos:** Linux privesc (SUID/GUID, crontab, PATH variable, kernel exploits, NFS, stored passwords, sudo bypass, buffer overflow), Windows privesc, service exploits (MySQL UDF), misconfigured binaries

**Writeups chave:**
- Linux PrivEsc - 1295 linhas, 11 tecnicas diferentes
- Common Linux Privesc / Linux PrivEsc Arena
- Sudo Buffer Overflow / Sudo Security Bypass
- Windows PrivEsc Arena
- Linux Local Enumeration / Linux Challenges

**Scripts/ferramentas incluidos:**
- `shell.elf` (payload compilado)
- `hash.txt` (hashes para cracking)

#### 3. Criptografia e Hashing (5 writeups)
**Topicos cobertos:** Symmetric/asymmetric encryption, RSA, Diffie-Hellman, PGP/GPG, AES, SSH keys, password cracking, hash identification

**Writeups chave:**
- Encryption - Crypto 101 - 392 linhas, RSA, DH, PGP, quantum
- Hashing - Crypto 101 - hash cracking, hashcat, john
- Crack the hash - pratica de cracking

**Scripts/ferramentas incluidos:**
- `gpg.zip`, `message.gpg`, `idrsa.id_rsa` (exercicios praticos)
- Hash files para cracking

#### 4. Reconhecimento e OSINT (12 writeups)
**Topicos cobertos:** Nmap scanning, Google dorking, Shodan, OSINT, Sublist3r, Nessus, web scanning (nikto, dirb, gobuster), geolocalizacao, Burp Suite

**Writeups chave:**
- Nmap - scanning completo
- Google Dorking / Shodan.io / OhSINT / Geolocating Images
- Burp Suite / OWASP ZAP / Web Scanning
- Sublist3r

#### 5. Redes e Protocolos (8 writeups)
**Topicos cobertos:** Modelo OSI, TCP/IP, DNS, SMB, FTP, NFS, SSH, telnet, Wireshark, Wi-Fi hacking

**Writeups chave:**
- Introductory Networking - modelo OSI/TCP-IP
- Network Services - SMB, telnet, FTP
- Wireshark 101 - analise de pacotes
- Wifi Hacking 101 - WPA/WPA2

#### 6. CTF Machines / Boot2Root (95+ writeups)
**Topicos cobertos:** Enumeracao completa, exploitacao, privesc, cada machine e um cenario end-to-end. Cobrem web vulns, service exploitation, Linux/Windows privesc, steganografia, forense basica

**Writeups chave (por tecnica predominante):**
- **Web + RCE:** Vulnversity, RootMe, Pickle Rick, LazyAdmin, Bolt, Blog, Daily Bugle, Ignite, CMesS, Thompson
- **Active Directory:** Attacktive Directory, Zero Logon, Ra/Ra 2
- **Windows:** Blue (EternalBlue), Ice (Icecast), Retro, Relevant, Iron Corp
- **Steganografia:** CC Steganography, Musical Stego, Madness, Cicada-3301
- **Reverse Engineering:** Reverse Engineering, Reversing ELF, CC Ghidra, CC Radare2, Intro to x86-64
- **Forense:** Forensics, Investigating Windows, Overpass 2 - Hacked
- **Multi-vetor:** Internal, Skynet, Mr Robot CTF, Kenobi, GoldenEye, HaskHell, Mindgames

#### 7. Fundamentos e Ferramentas (20 writeups)
**Topicos cobertos:** Linux basico, Python, JavaScript, Vim, tmux, Metasploit, Hydra, PS Empire, Kali setup, metodologia pentest

**Writeups chave:**
- Learn Linux / Linux Challenges / Ninja Skills / The find command
- Intro to Python / JavaScript Basics
- Metaspliot / Hydra / PS Empire
- CC Pen Testing / Getting Started / Starting Out In Cyber Sec

#### 8. Pos-Exploracao e Persistencia (5 writeups)
**Topicos cobertos:** Post-exploitation basico, persistencia, PS Empire, Tor, lateral movement

**Writeups chave:**
- Post-Exploitation Basics / Persistence
- PS Empire

#### 9. Malware e Reverse Engineering (8 writeups)
**Topicos cobertos:** Malware analysis basico, reverse engineering, Ghidra, Radare2, x86-64 assembly, ELF binaries

**Writeups chave:**
- Basic Malware RE / MAL Malware Introductory / History of Malware
- CC Ghidra / CC Radare2 / Reverse Engineering / Reversing ELF
- Intro to x86-64

**Scripts/ferramentas incluidos:**
- `crackme1.bin`, `crackme2.bin`, `crackme3.bin` (binarios para RE)

---

## Gap Analysis

### Modulos SEM Cobertura de Lab

| Modulo | Status Lab | Material CatSec Disponivel |
|--------|-----------|---------------------------|
| Fundamentos de Seguranca | N/A (teoria pura) | Sim (Getting Started, Starting Out) |
| Reconhecimento e Enumeracao | NENHUM lab | Forte (Nmap, Sublist3r, Google Dorking, Web Scanning) |
| Vulnerabilidades Web | Apenas generico (DVWA/JuiceShop/WebGoat) | Muito forte (SQLi, XSS, XXE, SSRF, LFI, Upload, Injection, CSP) |
| Exploracao de Infraestrutura | NENHUM lab | Forte (Linux PrivEsc, What the Shell, 50+ machines) |
| Pos-Exploracao e Persistencia | NENHUM lab | Medio (Post-Exploitation Basics, Persistence, PS Empire) |
| Redes e Protocolos | NENHUM lab | Medio (Introductory Networking, Wireshark 101, Wifi Hacking) |
| Forense e Resposta a Incidentes | NENHUM lab | Medio (Forensics, Investigating Windows) |
| Criptografia, TLS e PQC | NENHUM lab (5 aulas tem lab_type: "guided" mas sem template) | Medio (Encryption/Hashing Crypto 101, Crack the hash) |

### Topicos dos Writeups SEM Modulo Correspondente

| Topico | Writeups | Sugestao |
|--------|----------|----------|
| Active Directory | Attacktive Directory, Zero Logon, Ra/Ra 2 | Novo modulo ou aula em Infra |
| Steganografia | CC Steganography, Musical Stego, Madness | Aula em Forense ou modulo CTF |
| Reverse Engineering | 5 writeups + binarios | Novo modulo ou aula em Infra |
| Malware Analysis | 3 writeups | Aula em Forense |
| Printer/IoT Hacking | Printer Hacking 101 | Futuro |

### Tipos de Lab Ausentes

1. **Labs focados em topico unico** - Cada lab deveria cobrir UMA vulnerabilidade especifica com progressao de dificuldade
2. **Labs de infraestrutura** - Nenhum lab de privesc, shell, service exploitation
3. **Labs de rede** - Nenhum lab de Wireshark, MITM, packet analysis
4. **Labs de forense** - Nenhum lab de memory forensics, disk forensics, log analysis
5. **Labs de crypto** - As 5 aulas "lab" do modulo crypto nao tem templates Docker
6. **Sistema de flags** - Nenhum lab tem validacao de flag integrada com a plataforma
7. **Labs progressivos** - Nao existe conceito de lab que evolui com o aluno

---

## Proposta de Labs Proprios

### Prioridade 1 - Vulnerabilidades Web (alinhado com modulo mais popular)

| # | Nome | Topico | Dificuldade | Base CatSec | Descricao |
|---|------|--------|-------------|-------------|-----------|
| W1 | Effront SQLi Lab | SQL Injection | beginner | SQL Injection, Jurassic Park | App Flask com login form e search vulneraveis. 3 flags: auth bypass ('OR 1=1), union-based data extraction, blind SQLi para dump de tabela secreta |
| W2 | Effront XSS Arena | Cross-Site Scripting | beginner | Cross-site Scripting | App Express com blog/comentarios. 4 flags: stored XSS (alert), reflected XSS (cookie steal), DOM-based XSS, filter evasion |
| W3 | Effront XXE Reader | XML External Entity | intermediate | XXE | App que processa XML uploads (ex: importador de notas fiscais). 2 flags: leitura de /etc/passwd via entity, SSRF interno via XXE |
| W4 | Effront SSRF Scanner | Server-Side Request Forgery | intermediate | SSRF | App com funcao de preview de URL. 3 flags: port scan interno, leitura de metadados (simulado), acesso a servico interno |
| W5 | Effront Upload Lab | File Upload + RCE | intermediate | Upload Vulnerabilities | App com upload de avatar com filtros progressivos. 3 flags: client-side bypass, server-side extension bypass, magic number bypass para RCE |
| W6 | Effront LFI Explorer | Local File Inclusion | beginner | LFI, LFI Basics, Inclusion | App PHP com parametro de pagina vulneravel. 3 flags: /etc/passwd, SSH key, log poisoning para RCE |
| W7 | Effront Command Injection | OS Command Injection | beginner | Injection | App com ferramenta de ping/lookup. 2 flags: blind injection (sleep), active injection (read flag file) |
| W8 | Effront IDOR Lab | Insecure Direct Object Reference | beginner | (varios CTFs) | API REST com endpoints vulneraveis. 2 flags: acesso a perfil de outro usuario, download de arquivo restrito |

### Prioridade 2 - Exploracao de Infraestrutura

| # | Nome | Topico | Dificuldade | Base CatSec | Descricao |
|---|------|--------|-------------|-------------|-----------|
| I1 | Effront PrivEsc Linux | Privilege Escalation Linux | intermediate | Linux PrivEsc, Common Linux Privesc | VM Debian com 6 caminhos para root: SUID, crontab, sudo miscfg, PATH hijack, NFS, kernel exploit. Cada caminho = 1 flag |
| I2 | Effront Shell Lab | Shells e Payloads | beginner | What the Shell | App vulneravel a RCE onde aluno pratica reverse shell, bind shell, upgrade de shell. 2 flags |
| I3 | Effront Service Exploit | Service Exploitation | intermediate | Kenobi, Dav, Res | Maquina com servicos vulneraveis (FTP anonimo, Redis exposto, SMB miscfg). 3 flags progressivas |

### Prioridade 3 - Redes e Forense

| # | Nome | Topico | Dificuldade | Base CatSec | Descricao |
|---|------|--------|-------------|-------------|-----------|
| N1 | Effront Packet Lab | Wireshark e Analise de Trafego | beginner | Wireshark 101, Introductory Networking | Container servindo pcap files para analise. Flags extraidas dos pacotes (credenciais, arquivos, DNS queries) |
| F1 | Effront Log Forensics | Analise de Logs | beginner | Forensics, Investigating Windows | Container com logs de Apache, auth.log, syslog de incidente simulado. Flags respondendo perguntas sobre o ataque |
| F2 | Effront Memory Lab | Forense de Memoria | intermediate | Forensics | Container com memory dump e Volatility instalado. Flags: PID de processo malicioso, conexoes de rede, credenciais em memoria |

### Prioridade 4 - Criptografia (complemento ao modulo existente)

| # | Nome | Topico | Dificuldade | Base CatSec | Descricao |
|---|------|--------|-------------|-------------|-----------|
| C1 | Effront ECB Lab | ECB vs CBC | beginner | Encryption Crypto 101 | App que usa ECB para cookies/tokens. Flag: manipular bloco ECB para escalar privilegio |
| C2 | Effront Hash Lab | Hash Cracking | beginner | Crack the hash, Hashing Crypto 101 | Container com hashes para cracking usando hashcat/john. 5 flags de dificuldade crescente |
| C3 | Effront JWT Lab | JWT Attacks | intermediate | (varios CTFs) | API com autenticacao JWT vulneravel. Flags: none algorithm, weak secret, kid injection |

### Prioridade 5 - Labs Multi-vetor (CTF-style)

| # | Nome | Topico | Dificuldade | Base CatSec | Descricao |
|---|------|--------|-------------|-------------|-----------|
| M1 | Effront Recon Challenge | Enumeracao Completa | beginner | Nmap, Web Scanning, Sublist3r | Maquina com multiplos servicos para enumerar. 3 flags encontradas via port scan, dir busting, DNS enum |
| M2 | Effront Boot2Root | Full Pentest | advanced | Internal, Mr Robot, Skynet | Maquina completa: recon -> web exploit -> shell -> privesc -> root flag. 2 flags (user + root) |

### Arquitetura Tecnica dos Labs Proprios

**Dockerfile Pattern:**
```dockerfile
FROM python:3.11-slim  # ou node:20-slim, php:8.2-apache
WORKDIR /app
COPY app/ .
COPY flags/ /flags/
RUN chmod 400 /flags/*
EXPOSE 80
CMD ["python", "server.py"]
```

**Sistema de Flags:**
- Cada lab tem N flags no formato `EFFRONT{hash_unico_por_instancia}`
- Flags geradas dinamicamente no startup do container usando variavel de ambiente `FLAG_SEED` (unico por session)
- Validacao: aluno submete flag via API -> Rails compara com hash esperado -> XP concedido
- Previne compartilhamento de flags entre alunos

**Scoring:**
- Cada flag tem peso em XP (definido no LabTemplate.flags jsonb)
- Tempo bonus: completar antes do tempo estimado = XP extra
- Hints disponiveis com penalidade de XP (ex: -20% por hint usado)

**Base Images por Categoria:**
- Web labs: `python:3.11-slim` (Flask) ou `node:20-slim` (Express) ou `php:8.2-apache`
- Infra labs: `debian:12-slim` com servicos configurados
- Forense labs: `ubuntu:22.04` com ferramentas (volatility, sleuthkit)
- Network labs: `alpine:3.18` servindo pcap files via HTTP
- Crypto labs: `python:3.11-slim` com pycryptodome

---

## Proximos Passos

### 1. Evolucao do Schema (migration)

```ruby
# Adicionar campos ao LabTemplate
add_column :lab_templates, :flags, :jsonb, default: []
add_column :lab_templates, :instructions, :text
add_column :lab_templates, :time_limit_minutes, :integer, default: 60
add_column :lab_templates, :xp_reward, :integer, default: 0
add_column :lab_templates, :tags, :jsonb, default: []
add_column :lab_templates, :course_module_id, :uuid
add_reference :lab_templates, :course_module, type: :uuid, foreign_key: true, null: true

# Criar tabela de flag submissions
create_table :flag_submissions, id: :uuid do |t|
  t.references :user, null: false, foreign_key: true, type: :uuid
  t.references :lab_session, null: false, foreign_key: true, type: :uuid
  t.string :flag_key, null: false
  t.boolean :correct, default: false
  t.integer :xp_awarded, default: 0
  t.integer :hints_used, default: 0
  t.timestamps
end
add_index :flag_submissions, [:user_id, :lab_session_id, :flag_key], unique: true
```

### 2. API de Validacao de Flags

```
POST /api/v1/labs/:session_id/submit_flag
  body: { flag: "EFFRONT{...}" }
  response: { correct: true, xp_awarded: 50, flags_remaining: 2 }
```

### 3. Ordem de Implementacao Sugerida

**Fase 1 (MVP - 2 semanas):**
1. Migration do schema (flags, instructions, xp_reward)
2. API de submit flag
3. UI de submit flag na pagina de lab
4. Primeiro lab proprio: W1 (SQLi Lab) - Flask app simples
5. Segundo lab proprio: W7 (Command Injection) - mais simples de buildar
6. Seeds atualizados com novos templates

**Fase 2 (1 mes):**
7. W2 (XSS Arena), W6 (LFI Explorer), W8 (IDOR Lab)
8. I2 (Shell Lab)
9. Geracao dinamica de flags por sessao
10. Sistema de hints com penalidade de XP

**Fase 3 (2 meses):**
11. W3 (XXE), W4 (SSRF), W5 (Upload)
12. I1 (PrivEsc Linux), I3 (Service Exploit)
13. C1 (ECB Lab), C3 (JWT Lab)
14. M1 (Recon Challenge)

**Fase 4 (3 meses):**
15. N1 (Packet Lab), F1 (Log Forensics), F2 (Memory Lab)
16. C2 (Hash Lab)
17. M2 (Boot2Root)
18. Sistema de ranking por lab/categoria

### 4. Build e Deploy de Labs

- Dockerfiles no repo principal em `docker/labs/`
- CI builda e pusha para registry privado (GitHub Container Registry)
- Orchestrator puxa imagem do registry ao provisionar
- Versionamento: cada lab tem tag semantica (ex: `effront-sqli:1.0.0`)

### 5. Testes de Qualidade

Cada lab deve ter:
- Walkthrough interno documentando todos os caminhos para cada flag
- Tempo estimado de completacao testado com usuario real
- Verificacao de que nenhuma flag e acessivel sem explorar a vulnerabilidade
- Container healthcheck funcional
- RAM testada (nao exceder limite do template)
