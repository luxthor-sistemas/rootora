#!/usr/bin/env python3
"""Roteiro de aceite do responsável, gerado dos CA da spec (sem LLM).

Uso: python3 scripts/harness/aceite.py docs/specs/001-login

Imprime um checklist curto: cada CA em Dado/Quando/Então, com os CT que o provam e a tela do protótipo, para o
responsável percorrer o app (ou o protótipo, lado a lado) e confirmar "é isso que eu pedi". É o único portão que
valida a feature do ponto de vista de quem pediu; a revisão do QA confere o código contra a spec, não a spec contra a intenção.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 1
    pasta = Path(sys.argv[1])
    spec_p = pasta / "spec.md"
    if not spec_p.is_file():
        print(f"sem {spec_p}")
        return 1
    spec = spec_p.read_text(encoding="utf-8")
    titulo = spec.splitlines()[0].lstrip("# ").strip() if spec else pasta.name

    cts: dict[str, list[str]] = {}
    for m in re.finditer(r"^\|\s*(CT-\d+)\s*\|([^|]*)\|", spec, re.M):
        for ca in re.findall(r"CA-\d+", m.group(2)):
            cts.setdefault(ca, []).append(m.group(1))

    cas = re.findall(r"^-\s*\*\*(CA-\d+)\s*(?:\(([^)]*)\))?[^*]*\*\*\s*(.*)$", spec, re.M)
    if not cas:
        print("nenhum CA encontrado na spec")
        return 1

    print(f"# Aceite — {titulo}\n")
    proto = pasta / "prototipo.html"
    if proto.is_file():
        print(f"Protótipo para comparar lado a lado: {proto}\n")
    print("Percorra no app rodando (ou no ambiente de teste). Marque cada item; item sem marca precisa de decisão antes do PR.\n")
    for ca, rotulo, corpo in cas:
        corpo = re.sub(r"\s*\((RN-[\d, RN-]+)\)\.?\s*$", "", corpo).strip()
        prova = ", ".join(cts.get(ca, [])) or "sem CT"
        print(f"- [ ] **{ca}**{f' ({rotulo})' if rotulo else ''}: {corpo}\n      provado por: {prova}")
    print("\nResultado: [ ] aceito  [ ] aceito com ressalva (anote)  [ ] recusado (volte à spec ou a uma fatia)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
