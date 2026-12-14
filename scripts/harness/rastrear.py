#!/usr/bin/env python3
"""Rastreabilidade CT -> teste -> evidência, sem LLM. Confere a "Matriz de rastreabilidade" do plano.md.

Uso:
  python3 scripts/harness/rastrear.py docs/specs/001-login --fatia 2   # fecha a fatia 2 (exige evidência)
  python3 scripts/harness/rastrear.py docs/specs/001-login             # todas as fatias marcadas [x]
  python3 scripts/harness/rastrear.py docs/specs/001-login --final     # todos os CT da spec (antes da revisão)

Por CT no escopo confere: o arquivo de teste existe; uma linha de teste (não comentário) leva o ID do CT;
o teste não está pulado (skip, xit, @Disabled, xfail, todo) e não há `.only`; a evidência `arquivo:linha`
aponta para um trecho que leva o ID; a evidência diz `vermelho:` ou `sem vermelho:` com o motivo.
Confere também, contra a base da branch, se arquivo de teste perdeu asserções (a menos que o plano.md
tenha uma linha `teste removido: <arquivo> — motivo`).
Saída 0 ok | 1 problemas.
"""
from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
PULADO = re.compile(
    r"\.skip\b|\bxit\(|\bxtest\(|\bxdescribe\(|@Disabled|@Ignore\b|pytest\.mark\.(skip|xfail)|\bxfail\b|\.todo\(|\bt\.Skip\(|\bpending\(",
)
TESTE_CAMINHO = re.compile(
    r"\.(test|spec)\.[a-z]+$|(^|/)(tests?|__tests__)/|(^|/)test_[^/]*\.py$|_test\.(py|go)$|Test\.(java|kt)$",
)
ASSERCAO = re.compile(r"\b(it|test)\(|\bexpect\(|\bassert|\bdef test_|@Test\b")
COMENTARIO = ("//", "#", "*", "/*", "--")


def padrao_id(ct: str) -> re.Pattern[str]:
    n = int(re.search(r"\d+", ct).group())  # type: ignore[union-attr]
    return re.compile(rf"(?<![A-Za-z])ct[-_ ]?0*{n}(?!\d)", re.I)


def secao(texto: str, titulo: str) -> str:
    m = re.search(rf"^##\s+{titulo}.*?$(.*?)(?=^##\s|\Z)", texto, re.M | re.S | re.I)
    return m.group(1) if m else ""


def linhas_matriz(plano: str) -> list[dict[str, str]]:
    linhas = []
    for l in secao(plano, "Matriz de rastreabilidade").splitlines():
        cel = [c.strip() for c in l.strip().strip("|").split("|")]
        if l.lstrip().startswith("|") and re.fullmatch(r"CT-\d+", cel[0] if cel else "") and len(cel) >= 6:
            linhas.append(dict(zip(("ct", "fatia", "arquivo", "entra", "confere", "evidencia"), cel)))
    return linhas


def fatias_fechadas(plano: str) -> set[int]:
    return {int(n) for n in re.findall(r"^###\s*\[[xX]\]\s*Fatia\s+0*(\d+)", plano, re.M)}


def git(*args: str) -> str:
    r = subprocess.run(["git", *args], cwd=RAIZ, capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ""


def base_da_branch() -> str:
    r = subprocess.run(
        ["bash", str(RAIZ / "scripts/harness/base.sh"), "merge-base", str(RAIZ)],
        cwd=RAIZ, capture_output=True, text=True,
    )
    return r.stdout.strip() if r.returncode == 0 else ""


def conferir_teste(linha: dict[str, str], erros: list[str]) -> None:
    ct, pad = linha["ct"], padrao_id(linha["ct"])
    arquivos = [a.strip("` ") for a in re.split(r"[,;]", linha["arquivo"]) if a.strip("` ")]
    achou = False
    if not arquivos or linha["arquivo"].strip("` ") in ("", "-"):
        erros.append(f"{ct}: matriz sem arquivo de teste")
        return
    for arq in arquivos:
        p = RAIZ / arq
        if not p.is_file():
            erros.append(f"{ct}: arquivo de teste não existe: {arq}")
            continue
        linhas = p.read_text(encoding="utf-8", errors="replace").splitlines()
        if any(".only(" in l for l in linhas):
            erros.append(f"{arq}: `.only` no arquivo desliga os outros testes")
        for i, l in enumerate(linhas):
            if pad.search(l) and not l.strip().startswith(COMENTARIO):
                achou = True
                contexto = "\n".join(linhas[max(0, i - 3): i + 1])
                if PULADO.search(contexto):
                    erros.append(f"{ct}: teste pulado ou marcado como esperado-falhar em {arq}:{i + 1}")
    if not achou:
        erros.append(f"{ct}: nenhum teste com o ID no nome em {', '.join(arquivos)}")


def conferir_evidencia(linha: dict[str, str], erros: list[str]) -> None:
    ct, ev = linha["ct"], linha["evidencia"]
    if not ev or ev.startswith("["):
        erros.append(f"{ct}: evidência vazia (arquivo:linha e vermelho)")
        return
    m = re.search(r"([\w./@\\-]+):(\d+)", ev.replace("`", ""))
    if not m:
        erros.append(f"{ct}: evidência sem arquivo:linha")
    else:
        p, n = RAIZ / m.group(1), int(m.group(2))
        if not p.is_file():
            erros.append(f"{ct}: evidência aponta para arquivo inexistente: {m.group(1)}")
        else:
            linhas = p.read_text(encoding="utf-8", errors="replace").splitlines()
            trecho = linhas[max(0, n - 4): n + 3]
            if n > len(linhas) or not any(padrao_id(ct).search(l) for l in trecho):
                erros.append(f"{ct}: evidência {m.group(1)}:{n} não leva o ID do CT")
    if not re.search(r"vermelho", ev, re.I):
        erros.append(f"{ct}: evidência sem 'vermelho: <teste> falhou com ...' ou 'sem vermelho: <motivo>'")
    elif re.search(r"sem vermelho\s*:?\s*$", ev, re.I):
        erros.append(f"{ct}: 'sem vermelho' precisa do motivo")


def testes_enfraquecidos(plano: str, erros: list[str]) -> None:
    base = base_da_branch()
    if not base:
        erros.append("base de integração não encontrada; não foi possível verificar testes enfraquecidos")
        return
    nomes = git("diff", "--name-only", base).split()
    for arq in nomes:
        if not TESTE_CAMINHO.search(arq):
            continue
        diff = git("diff", "-U0", base, "--", arq)
        tirou = sum(1 for l in diff.splitlines() if l.startswith("-") and not l.startswith("---") and ASSERCAO.search(l))
        pos = sum(1 for l in diff.splitlines() if l.startswith("+") and not l.startswith("+++") and ASSERCAO.search(l))
        if tirou > pos and not re.search(rf"teste removido:.*{re.escape(Path(arq).name)}", plano, re.I):
            erros.append(
                f"{arq}: perdeu asserções ({tirou} removidas, {pos} novas). Se for intencional, "
                f"registre no plano.md: 'teste removido: {Path(arq).name} — motivo'"
            )


def main() -> int:
    args = sys.argv[1:]
    if not args or args[0].startswith("-"):
        print(__doc__)
        return 1
    pasta = Path(args[0])
    final = "--final" in args
    fatia = int(args[args.index("--fatia") + 1]) if "--fatia" in args else None
    plano_p, spec_p = pasta / "plano.md", pasta / "spec.md"
    if not plano_p.is_file():
        print(f"{pasta.name}: sem plano.md (nada a rastrear)")
        return 0
    plano = plano_p.read_text(encoding="utf-8")
    if spec_p.is_file() and re.search(r"\*\*Status:\*\*\s*conclu[ií]da", spec_p.read_text(encoding="utf-8"), re.I):
        print(f"{pasta.name}: spec concluída (nada a rastrear)")
        return 0
    matriz = linhas_matriz(plano)
    fechadas = fatias_fechadas(plano)
    erros: list[str] = []

    if final and spec_p.is_file():
        cts_spec = sorted(set(re.findall(r"^\|\s*(CT-\d+)\s*\|", spec_p.read_text(encoding="utf-8"), re.M)))
        no_plano = {l["ct"] for l in matriz}
        erros += [f"{ct}: está na spec mas não na matriz do plano" for ct in cts_spec if ct not in no_plano]

    if fatia is not None:
        escopo = [l for l in matriz if l["fatia"].lstrip("0") == str(fatia)]
        if not escopo:
            erros.append(f"matriz sem CT na fatia {fatia}")
    elif final:
        escopo = matriz
    else:
        escopo = [l for l in matriz if l["fatia"].isdigit() and int(l["fatia"]) in fechadas]
        if fechadas and not matriz:
            erros.append("plano.md tem fatia fechada mas não tem a 'Matriz de rastreabilidade' (veja docs/specs/_modelo/plano.md)")

    for linha in escopo:
        conferir_teste(linha, erros)
        if fatia is not None or final or linha["fatia"].isdigit() and int(linha["fatia"]) in fechadas:
            conferir_evidencia(linha, erros)
    testes_enfraquecidos(plano, erros)

    for e in dict.fromkeys(erros):
        print(f"{pasta.name}: {e}")
    if erros:
        print(f"\nrastrear: {len(set(erros))} problema(s).", file=sys.stderr)
        return 1
    print(f"rastrear: {len(escopo)} CT conferido(s).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
