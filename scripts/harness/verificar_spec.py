#!/usr/bin/env python3
"""Confere a coerência de uma spec (e do plano, se existir) antes de planejar, implementar ou revisar.

Uso:
  python3 scripts/harness/verificar_spec.py docs/specs/001-login   # uma feature
  python3 scripts/harness/verificar_spec.py                        # todas (menos _modelo)

Falha (saída 1) se encontrar: placeholder ou dúvida em aberto, RN sem fonte ou nunca usada, CA sem CT,
CA de erro sem a mensagem exata, CT apontando para CA inexistente, CT sem "Entra por" e "Confere" (ou sem
"Prova", no formato antigo), recurso por ID sem CT de isolamento, ameaça sem controle, tela sem protótipo ou
sem estados, protótipo de spec "Sem tela.", CA e CT da spec ausentes do plano, arquivo a alterar que não existe.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
PLACEHOLDER = re.compile(
    r"\bTBD\b|\bTODO\b|\ba definir\b|\[PREENCHER|AAAA-MM-DD|\bNNN\b|\[regra objetiva|\[cenário\]|\[título\]",
    re.IGNORECASE,
)
ID_CA = re.compile(r"\*\*(CA-\d+)")
LINHA_RN = re.compile(r"^\|\s*(RN-\d+)\s*\|([^|]*)\|([^|]*)\|", re.M)
LINHA_CT = re.compile(r"^\|\s*(CT-\d+)\s*\|(.*)\|\s*$", re.M)
ISOLAMENTO = re.compile(r"tenant|isolamento|outro (usu[áa]rio|dono|cliente|empresa|propriet[áa]rio)", re.I)
RECURSO_POR_ID = re.compile(r"SEG-10|\{id\}|:id\b|\bpor ID\b", re.I)
VAZIO = re.compile(r"^\s*(\[.*\])?\s*$")


def secao(texto: str, titulo_regex: str) -> str:
    m = re.search(rf"^##\s+\d*\.?\s*{titulo_regex}.*?$(.*?)(?=^##\s|\Z)", texto, re.M | re.S | re.I)
    return m.group(1) if m else ""


def conferir(pasta: Path) -> list[str]:
    erros: list[str] = []
    novos: list[str] = []  # regras de testabilidade: não valem para spec já concluída (escrita antes delas)
    spec_p = pasta / "spec.md"
    if not spec_p.exists():
        return [f"{pasta}: falta spec.md"]
    spec = spec_p.read_text(encoding="utf-8")
    concluida = bool(re.search(r"\*\*Status:\*\*\s*conclu[ií]da", spec, re.I))

    for n, linha in enumerate(spec.splitlines(), 1):
        if PLACEHOLDER.search(linha):
            erros.append(f"spec.md:{n}: placeholder ou pendência: {linha.strip()[:90]}")
    if re.search(r"^##.*d[úu]vidas em aberto", spec, re.M | re.I):
        corpo = secao(spec, r"d[úu]vidas em aberto")
        if corpo.strip() and not re.fullmatch(r"\s*(nenhuma\.?|-)\s*", corpo, re.I):
            erros.append("spec.md: seção 'Dúvidas em aberto' não está vazia")

    for rn, _regra, fonte in LINHA_RN.findall(spec):
        if VAZIO.match(fonte):
            erros.append(f"spec.md: {rn} sem fonte")

    cas = sorted(set(ID_CA.findall(spec)))
    if not cas:
        erros.append("spec.md: nenhum critério de aceite (**CA-01 ...**)")
    secao_ca = secao(spec, r"crit[ée]rios de aceite")
    for m in re.finditer(r"^-\s*\*\*(CA-\d+)([^*]*)\*\*(.*)$", secao_ca, re.M):
        ca, rotulo, corpo = m.groups()
        if re.search(r"erro|inv[áa]lid|recus", rotulo, re.I) and not re.search(r"[\"“”']", corpo):
            novos.append(f"spec.md: {ca} é de erro mas não cita a mensagem exata entre aspas")

    for rn, _regra, _fonte in LINHA_RN.findall(spec):
        if len(re.findall(rf"\b{rn}\b", spec)) < 2:
            novos.append(f"spec.md: {rn} não é usada por nenhum CA, estado ou tela")

    cts = [(m.group(1), [c.strip() for c in m.group(2).split("|")]) for m in LINHA_CT.finditer(spec)]
    if not cts:
        erros.append("spec.md: nenhum cenário de teste (linha | CT-01 | CA-01 | cenário | entra por | confere |)")
    cobertos: set[str] = set()
    for ct, cel in cts:
        refs = re.findall(r"CA-\d+", cel[0]) if cel else []
        if not refs:
            erros.append(f"spec.md: {ct} não aponta para nenhum CA")
        for r in refs:
            if r not in cas:
                erros.append(f"spec.md: {ct} aponta para {r}, que não existe")
            cobertos.add(r)
        if len(cel) >= 4:  # formato novo: CA | cenário | entra por | confere
            if VAZIO.match(cel[2]):
                novos.append(f"spec.md: {ct} sem 'Entra por' (porta de produção do teste)")
            if VAZIO.match(cel[3]):
                novos.append(f"spec.md: {ct} sem 'Confere' (efeito observável)")
        elif len(cel) < 3 or VAZIO.match(cel[2]):  # formato antigo: CA | cenário | prova
            erros.append(f"spec.md: {ct} sem 'Prova'")
    for ca in cas:
        if ca not in cobertos:
            erros.append(f"spec.md: {ca} sem cenário de teste")
    if RECURSO_POR_ID.search(spec) and not any(ISOLAMENTO.search(" ".join(cel[1:2])) for _ct, cel in cts):
        novos.append("spec.md: há acesso por ID (SEG-10) mas nenhum CT de isolamento entre tenants/donos")

    # Ameaças: toda linha preenchida precisa de controle, e o controle citado tem de existir.
    for linha in secao(spec, r"permiss").splitlines():
        cel = [c.strip() for c in linha.strip().strip("|").split("|")]
        if linha.lstrip().startswith("|") and len(cel) == 2 and cel[0] and not set(cel[0]) <= set("-: ") and cel[0] != "Ameaça":
            if not cel[1]:
                novos.append(f"spec.md: ameaça sem controle: {cel[0][:70]}")
            for ref in re.findall(r"\b(?:CA|RN)-\d+", cel[1]):
                if ref.startswith("CA") and ref not in cas or ref.startswith("RN") and not re.search(rf"^\|\s*{ref}\s*\|", spec, re.M):
                    novos.append(f"spec.md: ameaça cita {ref}, que não existe")

    # Tela: quem decide é a seção Telas (o campo "Tela:" do cabeçalho, de specs antigas, só precisa concordar).
    tem_secao_telas = bool(re.search(r"^##\s+\d*\.?\s*telas", spec, re.M | re.I))
    telas = secao(spec, r"telas")
    sem_tela = bool(re.search(r"sem tela|n[ãa]o se aplica", telas, re.I))
    tem_tela = tem_secao_telas and bool(telas.strip()) and not sem_tela
    cabecalho = re.search(r"\*\*Tela:\*\*\s*(sim|n[ãa]o)", spec, re.I)
    if cabecalho and not tem_secao_telas:
        tem_tela = cabecalho.group(1).lower() == "sim"
    elif cabecalho and (cabecalho.group(1).lower() == "sim") != tem_tela:
        erros.append(f"spec.md: o cabeçalho diz 'Tela: {cabecalho.group(1)}', mas a seção Telas diz o contrário")
    if not tem_secao_telas and not cabecalho:
        novos.append("spec.md: falta a seção Telas (escreva \"Sem tela.\" se não houver)")
    proto = (pasta / "prototipo.html").exists()
    if tem_tela and not proto:
        erros.append("spec.md tem tela, mas falta prototipo.html na pasta da spec")
    if sem_tela and proto:
        erros.append("spec.md diz \"Sem tela.\", mas existe prototipo.html na pasta")
    if tem_tela:
        linhas_tela = [
            [c.strip() for c in l.strip().strip("|").split("|")]
            for l in secao(spec, r"telas").splitlines()
            if l.lstrip().startswith("|") and not re.fullmatch(r"[\s|:-]+", l)
        ][1:]  # sem o cabeçalho
        if not any(len(c) >= 4 and c[0] and c[2] and c[3] for c in linhas_tela):
            novos.append("spec.md: tem tela, mas a seção Telas não tem tela com estados e CA preenchidos")

    plano_p = pasta / "plano.md"
    if plano_p.exists():
        plano = plano_p.read_text(encoding="utf-8")
        # Impacto: todo arquivo a alterar existe no repositório (o que não existe vai em "Criar").
        for linha in re.findall(r"^\s*-\s*\*\*Alterar:\*\*(.*)$", plano, re.M):
            for caminho in re.findall(r"`([^`\s]+)`", linha):
                if not any(c in caminho for c in "*?<>[") and not (RAIZ / caminho).exists():
                    novos.append(f"plano.md: 'Alterar' cita {caminho}, que não existe (é 'Criar'?)")
        for n, linha in enumerate(plano.splitlines(), 1):
            if PLACEHOLDER.search(linha):
                erros.append(f"plano.md:{n}: placeholder ou pendência: {linha.strip()[:90]}")
        for ca in cas:
            if not re.search(rf"\b{ca}\b", plano):
                erros.append(f"plano.md: {ca} não está em nenhuma fatia")
        for ct, _cel in cts:
            if not re.search(rf"\b{ct}\b", plano):
                novos.append(f"plano.md: {ct} não está na matriz de rastreabilidade nem em nenhuma fatia")
        if not re.search(r"^###\s*\[[ xX]\]\s*Fatia", plano, re.M):
            erros.append("plano.md: nenhuma fatia no formato '### [ ] Fatia 01 · tag — título'")
    return erros if concluida else erros + novos


def main() -> int:
    if len(sys.argv) > 1:
        pastas = [Path(a) for a in sys.argv[1:]]
    else:
        pastas = sorted(p for p in (RAIZ / "docs" / "specs").iterdir() if p.is_dir() and not p.name.startswith("_"))
    total = 0
    for pasta in pastas:
        erros = conferir(pasta)
        total += len(erros)
        for e in erros:
            print(f"{pasta.name}: {e}")
    if total:
        print(f"\n{total} problema(s). Corrija antes de seguir.", file=sys.stderr)
        return 1
    print(f"Specs coerentes ({len(pastas)}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
