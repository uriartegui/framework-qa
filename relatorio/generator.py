import os
import json
from datetime import datetime
from openpyxl import Workbook
from openpyxl.styles import (
    PatternFill, Font, Alignment, Border, Side
)


class RelatorioQA:
    """
    Gera relatórios de execução em Excel, JSON e Markdown
    a partir dos dados do RobotOutputParser.
    """

    COR_VERDE     = "C6EFCE"
    COR_VERMELHO  = "FFC7CE"
    COR_AMARELO   = "FFEB9C"
    COR_CABECALHO = "1F4E79"
    COR_TEXTO_CB  = "FFFFFF"

    def __init__(self, parser):
        self.parser  = parser
        self.resumo  = parser.get_summary()
        self.falhas  = parser.get_failures()
        self.detalhes = parser.get_test_details()
        os.makedirs("relatorio/output", exist_ok=True)

    # ─────────────────────────────────────────
    # EXCEL
    # ─────────────────────────────────────────

    def gerar_excel(self, output_path="relatorio/output/relatorio.xlsx"):
        wb = Workbook()

        self._aba_resumo(wb)
        self._aba_detalhes(wb)
        self._aba_falhas(wb)

        wb.save(output_path)
        print(f"[RELATORIO] Excel gerado: {output_path}")
        return output_path

    def _estilo_cabecalho(self, cell):
        cell.font      = Font(bold=True, color=self.COR_TEXTO_CB, size=11)
        cell.fill      = PatternFill("solid", fgColor=self.COR_CABECALHO)
        cell.alignment = Alignment(horizontal="center", vertical="center")

    def _borda(self):
        lado = Side(style="thin")
        return Border(left=lado, right=lado, top=lado, bottom=lado)

    def _aba_resumo(self, wb):
        ws = wb.active
        ws.title = "Resumo"

        ws.column_dimensions["A"].width = 30
        ws.column_dimensions["B"].width = 20

        titulo = ws.cell(1, 1, "RELATÓRIO DE EXECUÇÃO QA")
        titulo.font      = Font(bold=True, size=14, color=self.COR_CABECALHO)
        titulo.alignment = Alignment(horizontal="center")
        ws.merge_cells("A1:B1")

        dados = [
            ("Data / Hora",       self.resumo["data_hora"]),
            ("Total de Testes",   self.resumo["total"]),
            ("Passou",            self.resumo["passou"]),
            ("Falhou",            self.resumo["falhou"]),
            ("Percentual OK",     f"{self.resumo['percentual']}%"),
        ]

        for i, (label, valor) in enumerate(dados, start=3):
            c_label = ws.cell(i, 1, label)
            c_valor = ws.cell(i, 2, valor)
            c_label.font   = Font(bold=True)
            c_label.border = self._borda()
            c_valor.border = self._borda()
            c_valor.alignment = Alignment(horizontal="center")

            if label == "Passou":
                c_valor.fill = PatternFill("solid", fgColor=self.COR_VERDE)
            elif label == "Falhou" and valor > 0:
                c_valor.fill = PatternFill("solid", fgColor=self.COR_VERMELHO)

    def _aba_detalhes(self, wb):
        ws = wb.create_sheet("Detalhes")

        colunas = ["Suite", "Cenário", "Status", "Duração (s)", "Tags"]
        larguras = [25, 45, 12, 14, 30]

        for i, (col, larg) in enumerate(zip(colunas, larguras), start=1):
            ws.column_dimensions[ws.cell(1, i).column_letter].width = larg
            c = ws.cell(1, i, col)
            self._estilo_cabecalho(c)

        for linha, teste in enumerate(self.detalhes, start=2):
            ws.cell(linha, 1, teste["suite"])
            ws.cell(linha, 2, teste["cenario"])
            ws.cell(linha, 3, teste["status"])
            ws.cell(linha, 4, teste["duracao"])
            ws.cell(linha, 5, ", ".join(teste["tags"]))

            cor = self.COR_VERDE if teste["status"] == "PASS" else self.COR_VERMELHO
            for col in range(1, 6):
                c = ws.cell(linha, col)
                c.fill   = PatternFill("solid", fgColor=cor)
                c.border = self._borda()

    def _aba_falhas(self, wb):
        ws = wb.create_sheet("Falhas")

        colunas = ["Suite", "Cenário", "Classificação", "Causa Provável", "Duração (s)"]
        larguras = [25, 40, 20, 55, 14]

        for i, (col, larg) in enumerate(zip(colunas, larguras), start=1):
            ws.column_dimensions[ws.cell(1, i).column_letter].width = larg
            c = ws.cell(1, i, col)
            self._estilo_cabecalho(c)

        if not self.falhas:
            ws.cell(2, 1, "Nenhuma falha encontrada ✓").font = Font(
                bold=True, color="375623"
            )
            return

        for linha, falha in enumerate(self.falhas, start=2):
            ws.cell(linha, 1, falha["suite"])
            ws.cell(linha, 2, falha["cenario"])
            ws.cell(linha, 3, falha["classificacao"])
            ws.cell(linha, 4, falha["causa"])
            ws.cell(linha, 5, falha["duracao"])
            for col in range(1, 6):
                c = ws.cell(linha, col)
                c.fill   = PatternFill("solid", fgColor=self.COR_VERMELHO)
                c.border = self._borda()

    # ─────────────────────────────────────────
    # JSON
    # ─────────────────────────────────────────

    def gerar_json(self, output_path="relatorio/output/relatorio.json"):
        dados = {
            "resumo":   self.resumo,
            "detalhes": self.detalhes,
            "falhas":   self.falhas,
        }
        with open(output_path, "w", encoding="utf-8") as f:
            json.dump(dados, f, ensure_ascii=False, indent=2)

        print(f"[RELATORIO] JSON gerado: {output_path}")
        return output_path

    # ─────────────────────────────────────────
    # MARKDOWN (card para GitHub)
    # ─────────────────────────────────────────

    def gerar_card_github(self, output_path="relatorio/output/relatorio.md"):
        r = self.resumo
        linhas = [
            "## Relatório de Execução QA\n",
            f"**Data:** {r['data_hora']}  ",
            f"**Total:** {r['total']} | "
            f"**Passou:** {r['passou']} | "
            f"**Falhou:** {r['falhou']} | "
            f"**OK:** {r['percentual']}%\n",
        ]

        if self.falhas:
            linhas.append("### Falhas encontradas\n")
            linhas.append("| Suite | Cenário | Classificação | Causa |")
            linhas.append("|-------|---------|---------------|-------|")
            for f in self.falhas:
                linhas.append(
                    f"| {f['suite']} | {f['cenario']} "
                    f"| {f['classificacao']} | {f['causa'][:60]}... |"
                )
        else:
            linhas.append("**Todos os testes passaram!**")

        with open(output_path, "w", encoding="utf-8") as f:
            f.write("\n".join(linhas))

        print(f"[RELATORIO] Markdown gerado: {output_path}")
        return output_path


# ─────────────────────────────────────────
# Execução direta
# ─────────────────────────────────────────

if __name__ == "__main__":
    import sys
    from relatorio.parser import RobotOutputParser

    xml = sys.argv[1] if len(sys.argv) > 1 else "relatorio/output/output.xml"

    if not __import__("os").path.exists(xml):
        print(f"[ERRO] Arquivo não encontrado: {xml}")
        sys.exit(1)

    parser    = RobotOutputParser(xml)
    relatorio = RelatorioQA(parser)

    relatorio.gerar_excel()
    relatorio.gerar_json()
    relatorio.gerar_card_github()

    print("\n[RELATORIO] Todos os relatórios gerados em relatorio/output/")
