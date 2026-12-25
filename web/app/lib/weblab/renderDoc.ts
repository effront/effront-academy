// Monta o documento srcdoc do iframe do WebLab: corpo sanitizado + CSP estrita
// com nonce + shim confiavel (escrito por nos, nunca pelo pack). Vive fora dos
// SFCs para nao confundir o parser Vue com as sequencias de tag em string, e
// contem apenas construcao de texto - nenhuma execucao.

import { sanitizeDoc } from './sanitizeDoc'

const BASE_STYLE = [
  'body{font-family:system-ui,sans-serif;margin:0;padding:1.25rem;background:#0a0a0a;color:#d4d4d8;line-height:1.6}',
  'h1{font-size:1.25rem;color:#fff;margin:0 0 .75rem}a{color:#60a5fa}',
  'form{display:flex;flex-direction:column;gap:.5rem;max-width:20rem;margin:.75rem 0}',
  'label{display:flex;flex-direction:column;gap:.25rem;font-size:.8rem;color:#a1a1aa}',
  'input{padding:.4rem .6rem;border:1px solid #27272a;border-radius:6px;background:#18181b;color:#e4e4e7}',
  'button{padding:.45rem .9rem;border:0;border-radius:6px;background:#10b981;color:#042f2e;font-weight:600;cursor:pointer;width:fit-content}',
  'ul{padding-left:1.1rem}li{margin:.3rem 0}.error{color:#f87171}'
].join('')

// Shim confiavel. __NONCE__ e trocado em runtime. Intercepta <a> e <form> e
// avisa o pai por postMessage; o pai valida source + nonce + type.
const SHIM = [
  '(function(){var N="__NONCE__";',
  'function send(m,p,b){parent.postMessage({type:"weblab:navigate",nonce:N,method:m,path:p,body:b},"*");}',
  'document.addEventListener("click",function(e){var t=e.target;var a=t&&t.closest?t.closest("a[href]"):null;if(!a)return;e.preventDefault();send("GET",a.getAttribute("href")||"/");});',
  'document.addEventListener("submit",function(e){e.preventDefault();var f=e.target;var m=(f.getAttribute("method")||"GET").toUpperCase();var p=f.getAttribute("action")||"/";var b={};new FormData(f).forEach(function(v,k){b[k]=String(v);});send(m,p,b);});',
  // Mesmo bloqueio de menu de contexto do resto do app: o iframe e um contexto
  // separado, entao o contextmenu nao chega no document do pai sozinho; o shim
  // bloqueia o menu nativo e avisa o pai, que dispara o RightClickGuard.
  'document.addEventListener("contextmenu",function(e){e.preventDefault();parent.postMessage({type:"weblab:contextmenu",nonce:N,x:e.clientX,y:e.clientY},"*");});',
  '})();'
].join('')

const SCRIPT_CLOSE = '</' + 'script>'

export function buildIframeDoc(bodyHtml: string, nonce: string): string {
  const body = sanitizeDoc(bodyHtml)
  const csp = `default-src 'none'; script-src 'nonce-${nonce}'; style-src 'unsafe-inline'; img-src data:; form-action 'none'; base-uri 'none'`
  const shim = SHIM.replace(/__NONCE__/g, nonce)
  return [
    '<!DOCTYPE html><html><head><meta charset="utf-8">',
    `<meta http-equiv="Content-Security-Policy" content="${csp}">`,
    `<style>${BASE_STYLE}</style></head><body>`,
    body,
    `<script nonce="${nonce}">${shim}${SCRIPT_CLOSE}`,
    '</body></html>'
  ].join('')
}
