#!/usr/bin/env python3
"""Gera assets/custom/lexico_personalizado.json.

Uso:
    python3 tools/prepare_lexico_personalizado.py <lexico.xlsx> [saida]

Entradas:
  - Aba "Léxico" da planilha: coluna A (lema) e coluna C (Significado).
  - Corpus assets/corpora/rp2005.json.gz: todos os códigos de morfologia
    gregos do NT, descritos com as mesmas regras da coluna E da aba
    "Análise" (itens separados por " · ").

Saída: {"morfologia": {código: texto}, "significados": {lema: texto}}.
"""
import gzip, json, pathlib, re, sys
from openpyxl import load_workbook

CASO = {"N": "nominativo", "G": "genitivo", "D": "dativo", "A": "acusativo", "V": "vocativo"}
NUM = {"S": "singular", "P": "plural", "D": "dual"}
GEN = {"M": "masculino", "F": "feminino", "N": "neutro"}
TEMPO = {"P": "presente", "I": "imperfeito", "F": "futuro", "A": "aoristo",
         "R": "perfeito", "X": "perfeito", "L": "mais-que-perfeito", "Y": "mais-que-perfeito"}
VOZ = {"A": "ativa", "M": "média", "P": "passiva", "E": "média/passiva",
       "D": "média (depoente)", "O": "passiva (depoente)",
       "N": "média/passiva (depoente)", "Q": "impessoal"}
MODO = {"I": "indicativo", "S": "subjuntivo", "O": "optativo", "M": "imperativo",
        "N": "infinitivo", "P": "particípio", "R": "particípio imperativo"}
CLASSE = {"N": "Substantivo", "A": "Adjetivo", "T": "Artigo", "D": "Demonstrativo",
          "R": "Relativo", "F": "Pronome reflexivo", "P": "Pronome pessoal",
          "S": "Pronome possessivo", "K": "Pronome correlativo", "I": "Pronome interrogativo",
          "X": "Pronome indefinido", "Q": "Pronome correlativo interrogativo",
          "C": "Pronome recíproco", "PREP": "Preposição", "CONJ": "Conjunção",
          "ADV": "Advérbio", "PRT": "Partícula", "COND": "Conjunção condicional",
          "INJ": "Interjeição"}
ESPECIAL = {"PRI": "nome próprio indeclinável", "NUI": "numeral indeclinável",
            "LI": "letra indeclinável", "OI": "outra forma indeclinável",
            "C": "comparativo", "S": "superlativo", "ATT": "ático",
            "N": "negativa", "K": "correlativa", "I": "interrogativa", "M": "médio"}
NOMINAL = re.compile(r"^([123])?([NGDAV])([SPD])([MFN])?$")
VERBO = re.compile(r"^(2?)([PIFARXLY])([AMPEODNQ])([ISOMNPR])([A-Z0-9]*)$")


def cap(texto):
    return texto[:1].upper() + texto[1:]


def nominal(seg):
    m = NOMINAL.match(seg)
    if not m:
        return None
    itens = []
    if m[1]:
        itens.append(f"{m[1]}ª pessoa")
    itens += [CASO[m[2]], NUM[m[3]]] + ([GEN[m[4]]] if m[4] else [])
    return ", ".join(itens)


def descrever(codigo):
    if codigo == "ARAM":
        return "Aramaico"
    if codigo == "HEB":
        return "Hebreu"
    p = codigo.split("-")
    cat = p[0]
    if cat == "V":
        m = VERBO.match("".join(p[1:2]))
        if not m:
            return None
        t = TEMPO[m[2]]
        itens = ["Verbo", ("2º " + t) if m[1] else cap(t), cap(VOZ[m[3]]), cap(MODO[m[4]])]
        fim = m[5]
        if fim:
            if re.fullmatch(r"[123][SPD]", fim):
                itens.append(f"{fim[0]}ª pessoa, {NUM[fim[1]]}")
            else:
                n = nominal(fim)
                if not n:
                    return None
                itens.append(cap(n))
        for extra in p[2:]:
            n = nominal(extra)
            if re.fullmatch(r"[123][SPD]", extra):
                itens.append(f"{extra[0]}ª pessoa, {NUM[extra[1]]}")
            elif n:
                itens.append(cap(n))
            elif extra in ESPECIAL:
                itens.append(cap(ESPECIAL[extra]))
            else:
                return None
        return " · ".join(itens)
    if cat not in CLASSE:
        return None
    itens = [CLASSE[cat]]
    for seg in p[1:]:
        if cat == "S":
            m = re.fullmatch(r"([123])([SP])([NGDAV][SPD][MFN]?)", seg)
            if m:
                itens.append(f"{m[1]}ª pessoa, {NUM[m[2]]}")
                itens.append(cap(nominal(m[3])))
                continue
        n = nominal(seg)
        if n and cat in ("P", "F") and seg[0] in "123":
            itens.append(f"{seg[0]}ª pessoa")
            itens.append(cap(nominal(seg[1:])))
        elif n:
            itens.append(cap(n))
        elif cat in ("PRT", "CONJ", "COND") and seg in ("N", "K", "I"):
            itens[0] = f"{itens[0]} {ESPECIAL[seg]}"
        elif seg in ESPECIAL:
            itens.append(cap(ESPECIAL[seg]))
        else:
            return None
    return " · ".join(itens)


def numerar(significado):
    # a planilha já traz '1) ...; 2) ...'; sentido único fica sem numeração
    return significado.strip()


def main():
    xlsx = pathlib.Path(sys.argv[1])
    destino = pathlib.Path(sys.argv[2] if len(sys.argv) > 2 else "assets/custom/lexico_personalizado.json")
    ws = load_workbook(xlsx, data_only=True)["Léxico"]
    significados = {}
    for lema, _classe, sig, *_ in ws.iter_rows(min_row=2, values_only=True):
        if lema and sig and not str(lema).startswith("Total"):
            significados[str(lema).strip()] = numerar(str(sig))
    rp = json.load(gzip.open("assets/corpora/rp2005.json.gz"))
    codigos = sorted({m for v in rp for _f, _s, m in v[2]})
    morfologia = {}
    ignorados = []
    for c in codigos:
        d = descrever(c)
        (morfologia.__setitem__(c, d) if d else ignorados.append(c))
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(json.dumps({"morfologia": morfologia, "significados": significados},
                                  ensure_ascii=False, indent=0), encoding="utf-8")
    print(f"{len(morfologia)} códigos descritos, {len(ignorados)} ignorados, "
          f"{len(significados)} lemas -> {destino}")
    if ignorados:
        print("ignorados:", ", ".join(ignorados[:40]))


if __name__ == "__main__":
    main()
