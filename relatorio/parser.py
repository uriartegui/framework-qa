import xml.etree.ElementTree as ET
from datetime import datetime


class RobotOutputParser:
    """
    Lê o output.xml gerado pelo Robot Framework
    e estrutura os dados para o gerador de relatório.
    """

    def __init__(self, output_xml_path):
        self.path = output_xml_path
        self.tree = ET.parse(output_xml_path)
        self.root = self.tree.getroot()
        self._testes = []
        self._processar()

    def _processar(self):
        for suite in self.root.iter("suite"):
            suite_nome = suite.attrib.get("name", "Sem Suite")
            for test in suite.findall("test"):
                nome  = test.attrib.get("name", "Sem Nome")
                tags  = [t.text for t in test.findall(".//tag")]
                status_el = test.find("status")

                status    = status_el.attrib.get("status", "UNKNOWN")
                inicio    = status_el.attrib.get("starttime", "")
                fim       = status_el.attrib.get("endtime", "")
                mensagem  = status_el.text or ""

                duracao = self._calcular_duracao(inicio, fim)

                self._testes.append({
                    "suite":    suite_nome,
                    "cenario":  nome,
                    "status":   status,
                    "duracao":  duracao,
                    "tags":     tags,
                    "mensagem": mensagem.strip(),
                    "inicio":   inicio,
                })

    def _calcular_duracao(self, inicio, fim):
        """Calcula duração em segundos entre dois timestamps do Robot."""
        try:
            fmt = "%Y%m%d %H:%M:%S.%f"
            t1  = datetime.strptime(inicio, fmt)
            t2  = datetime.strptime(fim, fmt)
            return round((t2 - t1).total_seconds(), 2)
        except Exception:
            return 0.0

    def get_summary(self):
        """Retorna resumo geral da execução."""
        total    = len(self._testes)
        passou   = sum(1 for t in self._testes if t["status"] == "PASS")
        falhou   = total - passou
        percent  = round((passou / total * 100), 1) if total > 0 else 0

        return {
            "total":      total,
            "passou":     passou,
            "falhou":     falhou,
            "percentual": percent,
            "data_hora":  datetime.now().strftime("%d/%m/%Y %H:%M"),
        }

    def get_failures(self):
        """Retorna lista de falhas com causa e classificação."""
        falhas = []
        for t in self._testes:
            if t["status"] == "FAIL":
                falhas.append({
                    "suite":         t["suite"],
                    "cenario":       t["cenario"],
                    "mensagem":      t["mensagem"],
                    "duracao":       t["duracao"],
                    "classificacao": self._classificar_falha(t["mensagem"]),
                    "causa":         self._causa_provavel(t["mensagem"]),
                })
        return falhas

    def get_test_details(self):
        """Retorna todos os testes com detalhes completos."""
        return self._testes

    def _classificar_falha(self, mensagem):
        """Classifica a falha com base na mensagem de erro."""
        msg = mensagem.lower()
        if any(p in msg for p in ["element", "visible", "page should", "xpath", "css"]):
            return "Interface (UI)"
        if any(p in msg for p in ["connection", "timeout", "api", "status code"]):
            return "Ambiente / API"
        if any(p in msg for p in ["assert", "should be", "should contain", "expected"]):
            return "Regra de Negócio"
        return "Bug"

    def _causa_provavel(self, mensagem):
        """Retorna uma causa provável resumida."""
        if not mensagem:
            return "Sem mensagem de erro"
        return mensagem[:120] + ("..." if len(mensagem) > 120 else "")
