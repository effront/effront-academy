#!/usr/bin/env python3
"""Gate de paridade com o Codacy a partir de um relatorio SARIF.

O Codacy cloud so barra uma PR por issues NOVAS (nas linhas do diff), nunca pelas
pre-existentes (a main tem centenas). O analisador do Codacy, porem, reporta o
repo inteiro. Este script cruza os resultados do SARIF com as linhas adicionadas
no diff base...head e falha apenas quando um achado cai numa linha nova - mesma
semantica do check da cloud, mas rodando no nosso CI antes do merge.

Uso:
  codacy_sarif_gate.py --sarif <arquivo.sarif> --base <sha> --head <sha>

Sem dependencias externas (stdlib apenas), Python 3.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from collections import defaultdict

# Cabecalho de hunk unificado: @@ -a,b +c,d @@ (o lado +c,d sao as linhas novas).
HUNK_RE = re.compile(r"^@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@")


def added_lines_by_file(base: str, head: str) -> dict[str, set[int]]:
    """Mapa arquivo -> conjunto de linhas adicionadas/alteradas no diff."""
    out = subprocess.run(
        ["git", "diff", "--unified=0", "--no-color", f"{base}", f"{head}"],
        capture_output=True,
        text=True,
        check=True,
    ).stdout

    added: dict[str, set[int]] = defaultdict(set)
    current: str | None = None
    for line in out.splitlines():
        if line.startswith("+++ "):
            path = line[4:].strip()
            current = None if path == "/dev/null" else path[2:] if path.startswith("b/") else path
        elif line.startswith("@@") and current is not None:
            match = HUNK_RE.match(line)
            if not match:
                continue
            start = int(match.group(1))
            count = 1 if match.group(2) is None else int(match.group(2))
            for offset in range(count):
                added[current].add(start + offset)
    return added


def normalize(uri: str) -> str:
    """Normaliza o caminho do SARIF para o formato relativo do git diff."""
    cleaned = uri
    if cleaned.startswith("file://"):
        cleaned = cleaned[len("file://"):]
    for prefix in ("./", "/"):
        if cleaned.startswith(prefix):
            cleaned = cleaned[len(prefix):]
    return cleaned


def sarif_findings(sarif_path: str) -> list[dict]:
    """Extrai (file, line, rule, message) de cada resultado do SARIF."""
    with open(sarif_path, encoding="utf-8") as handle:
        report = json.load(handle)

    findings: list[dict] = []
    for run in report.get("runs", []):
        for result in run.get("results", []):
            rule = result.get("ruleId", "?")
            message = (result.get("message") or {}).get("text", "")
            for location in result.get("locations", []):
                phys = location.get("physicalLocation", {})
                uri = (phys.get("artifactLocation") or {}).get("uri")
                line = (phys.get("region") or {}).get("startLine")
                if uri and line:
                    findings.append({"file": normalize(uri), "line": int(line), "rule": rule, "message": message})
    return findings


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--sarif", required=True)
    parser.add_argument("--base", required=True)
    parser.add_argument("--head", required=True)
    args = parser.parse_args()

    added = added_lines_by_file(args.base, args.head)
    findings = sarif_findings(args.sarif)

    def changed_file_for(uri: str) -> str | None:
        # O SARIF pode trazer o caminho absoluto do runner (/github/workspace/...),
        # entao casamos o caminho relativo do git por igualdade ou sufixo.
        for changed in added:
            if uri == changed or uri.endswith("/" + changed):
                return changed
        return None

    offending = []
    for item in findings:
        changed = changed_file_for(item["file"])
        if changed and item["line"] in added[changed]:
            offending.append({**item, "file": changed})

    if not offending:
        total = len(findings)
        print(f"Codacy gate OK: nenhum achado nas linhas alteradas (o repo tem {total} no total, fora do diff).")
        return 0

    print("Codacy encontrou issues NAS LINHAS QUE ESTA PR ALTERA:\n")
    for item in sorted(offending, key=lambda it: (it["file"], it["line"])):
        print(f"  {item['file']}:{item['line']}  [{item['rule']}]  {item['message']}")
    print(f"\nTotal: {len(offending)} issue(s) nova(s). Corrija antes do merge (ou dispense FP no Codacy).")
    return 1


if __name__ == "__main__":
    sys.exit(main())
