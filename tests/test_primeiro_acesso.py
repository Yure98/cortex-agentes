"""Configuração do escritório e peças em Word. Dados fictícios."""
import importlib.util
import io
import json
import os
import re
import struct
import subprocess
import sys
import tempfile
import unittest
import zipfile
import zlib
from pathlib import Path
from xml.etree import ElementTree as ET

ROOT = Path(__file__).parents[1]
CT = 'application/vnd.openxmlformats-officedocument.wordprocessingml.'
NS = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:v="urn:schemas-microsoft-com:vml"'
DADOS = {'nome': 'Helena Prado Exemplo', 'oab_numero': '12345', 'oab_uf': 'se', 'escritorio': 'Prado & Exemplo Advocacia', 'endereco': 'Rua de Exemplo, 100',
         'cidade': 'Aracaju', 'uf': 'SE', 'cep': '49000000', 'telefone': '(79) 0000-0000', 'email': 'contato@exemplo.com.br',
         'vara': '5ª Vara Federal, Juizado Especial, Aracaju', 'tribunal': 'TRF5', 'sistema': 'Astrea'}
P = '<w:p><w:r><w:t>{}</w:t></w:r></w:p>'
FIG = '<w:p><w:r><w:pict><v:shape id="x"/></w:pict></w:r></w:p>'


def carregar(pasta):
    spec = importlib.util.spec_from_file_location('escritorio_teste', ROOT / 'core/escritorio.py')
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    m.PASTA = Path(pasta)
    return m


def word(caminho, corpo, partes=None, rels='', principal='document.main', tipo=CT):
    with zipfile.ZipFile(caminho, 'w') as z:
        over = ''.join(f'<Override PartName="/{n}" ContentType="{CT}{"header" if "header" in n else "footer"}+xml"/>' for n in (partes or {}) if n.endswith('.xml'))
        z.writestr('[Content_Types].xml', f'<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Override PartName="/word/document.xml" ContentType="{tipo}{principal}+xml"/>{over}</Types>')
        z.writestr('_rels/.rels', '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"/>')
        z.writestr('word/_rels/document.xml.rels', f'<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">{rels}</Relationships>')
        z.writestr('word/document.xml', f'<w:document {NS}><w:body>{corpo}</w:body></w:document>')
        for n, x in (partes or {}).items():
            z.writestr(n, x)
    return caminho


def png(w=300, h=100):
    def c(t, d):
        return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    return b'\x89PNG\r\n\x1a\n' + c(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + c(b'IDAT', zlib.compress((b'\0' + b'\x2f\x5b\xff' * w) * h)) + c(b'IEND', b'')


class PrimeiroAcesso(unittest.TestCase):
    def setUp(self):
        self.t = tempfile.TemporaryDirectory(prefix='cortex ação ')
        self.addCleanup(self.t.cleanup)
        self.base = Path(self.t.name)
        self.m = carregar(self.base / 'Cortex')

    def ler(self, arquivo):
        """Todas as partes precisam ser XML válido."""
        with zipfile.ZipFile(arquivo) as z:
            self.assertIsNone(z.testzip())
            partes = {n: z.read(n) for n in z.namelist()}
        for n, b in partes.items():
            if n.endswith(('.xml', '.rels')):
                ET.fromstring(b)
        return partes, self.m.texto(partes['word/document.xml'].decode())

    def test_estado_diz_o_que_falta(self):
        r = self.m.estado()
        self.assertFalse(r['configurado'])
        self.assertTrue(any('Vara' in x for x in r['faltam']))
        self.m.salvar(DADOS)
        self.assertEqual(self.m.estado()['faltam'], ['Papel timbrado, ou a escolha de seguir sem ele'])
        self.m.gerar_timbrado()
        self.assertTrue(self.m.estado()['configurado'])
        self.m.arq_timbrado().unlink()
        self.assertFalse(self.m.estado()['configurado'])

    def test_salvar_normaliza_e_preserva(self):
        d = self.m.salvar(DADOS)
        self.assertEqual((d['oab_numero'], d['oab_uf'], d['cep']), ('12.345', 'SE', '49000-000'))
        d = self.m.salvar({'vara': '7ª Vara Federal'})
        self.assertEqual((d['nome'], d['vara']), (DADOS['nome'], '7ª Vara Federal'))
        self.assertIn('5ª Vara', (self.m.PASTA / 'escritorio.anterior.json').read_text(encoding='utf-8'))
        self.assertEqual(self.m.validar({'oab_numero': '12.345'})['oab_numero'], '12.345')

    def test_recusa_campo_estranho_e_valor_invalido(self):
        for ruim in ({'senha': 'x'}, {'cpf': '1'}, {'oab_uf': 'XX'}, {'oab_numero': 'SE 15'}, {'email': 'sem arroba'}, {'cep': '49'}, {'sistema': 'Qualquer'}, {'tamanho': '40'}, {'nome': 'a' * 200}):
            with self.assertRaises(ValueError, msg=str(ruim)):
                self.m.salvar(ruim)
        self.assertFalse(self.m.arq_config().exists())

    def test_nao_sobrescreve_claude_md_da_pessoa(self):
        self.m.PASTA.mkdir(parents=True)
        c = self.m.PASTA / 'CLAUDE.md'; c.write_text('minhas regras', encoding='utf-8')
        self.m.salvar(DADOS)
        self.assertEqual(c.read_text(encoding='utf-8'), 'minhas regras')

    def test_timbrado_gerado_com_logo(self):
        self.m.salvar(DADOS)
        logo = self.base / 'logo.png'; logo.write_bytes(png())
        self.m.gerar_timbrado(logo)
        r = self.m.gerar_peca('# PETIÇÃO\n\nTexto & dados.', 'Peça de teste', 'aprovada')
        partes, t = self.ler(r['arquivo'])
        self.assertIn('word/media/logo.png', partes)
        self.assertIn('Texto & dados.', t)
        self.assertIn(b'Rua de Exemplo', partes['word/footer1.xml'])
        (self.base / 'x.png').write_bytes(b'nada')
        with self.assertRaises(ValueError):
            self.m.gerar_timbrado(self.base / 'x.png')

    def test_timbrado_no_cabecalho_descarta_texto_do_corpo(self):
        self.m.salvar(DADOS)
        h = f'<w:hdr {NS}>{P.format("PRADO ADVOCACIA")}</w:hdr>'
        rel = '<Relationship Id="rId9" Type="header" Target="header1.xml"/><Relationship Id="rId8" Type="header" Target="header2.xml"/>'
        sec1 = '<w:p><w:pPr><w:sectPr><w:headerReference w:type="default" r:id="rId9"/><w:headerReference w:type="first" r:id="rId8"/><w:pgSz w:w="11906" w:h="16838"/><w:titlePg/></w:sectPr></w:pPr></w:p>'
        a = word(self.base / 't.docx', FIG + P.format('sobra de texto antigo') + sec1 + '<w:sectPr><w:type w:val="continuous"/><w:pgSz w:w="11906" w:h="16838"/><w:docGrid w:linePitch="360"/></w:sectPr>', {'word/header1.xml': h, 'word/header2.xml': h}, rel)
        r = self.m.guardar_timbrado(a)
        self.assertEqual(r['timbre_em'], 'cabeçalho ou rodapé'); self.assertTrue(r['avisos'])
        partes, t = self.ler(self.m.gerar_peca('Conteúdo novo.', 'x', 'aprovada')['arquivo'])
        x = partes['word/document.xml'].decode()
        self.assertNotIn('sobra', t); self.assertIn('Conteúdo novo.', t)
        self.assertEqual(x.count('<w:sectPr'), 1); self.assertIn('rId9', x); self.assertIn('rId8', x)
        self.assertLess(x.index('<w:titlePg'), x.index('<w:docGrid')); self.assertIn('<w:pict>', x)

    def test_marcador_e_timbre_no_corpo(self):
        self.m.salvar(DADOS)
        a = word(self.base / 'm.docx', P.format('TOPO') + '<w:p><w:r><w:t>{{PETI</w:t></w:r><w:r><w:t>CAO}}</w:t></w:r></w:p>' + P.format('FIM') + '<w:sectPr/>')
        self.assertEqual(self.m.guardar_timbrado(a)['timbre_em'], 'marcador')
        _, t = self.ler(self.m.gerar_peca('Meio.', 'x', 'aprovada')['arquivo'])
        self.assertEqual([x for x in t.split('\n') if x], ['TOPO', 'Meio.', 'FIM'])
        b = word(self.base / 'b.docx', FIG + P.format('Prado Advocacia') + '<w:p/><w:p/>')
        r = self.m.guardar_timbrado(b)
        self.assertEqual(r['timbre_em'], 'corpo da página'); self.assertTrue(r['avisos'])
        self.assertTrue((self.m.PASTA / 'papel-timbrado.anterior.docx').is_file())

    def test_recusas_do_timbrado_nao_apagam_o_atual(self):
        self.m.salvar(DADOS); self.m.gerar_timbrado()
        antes = self.m.arq_timbrado().read_bytes()
        casos = [word(self.base / 'vazio.docx', '<w:p/><w:sectPr/>'), word(self.base / 'peca.docx', P.format('texto da petição ' * 80)),
                 word(self.base / 'macro.docx', P.format('A'), {'word/vbaProject.bin': 'x'})]
        for n in ('a.pdf', 'a.doc', 'falso.docx'):
            (self.base / n).write_bytes(b'nada'); casos.append(self.base / n)
        for c in casos + [self.base / 'nao-existe.docx']:
            with self.assertRaises(ValueError, msg=str(c)):
                self.m.guardar_timbrado(c)
        self.assertEqual(self.m.arq_timbrado().read_bytes(), antes)

    def test_dotx_vira_documento(self):
        self.m.salvar(DADOS)
        self.m.guardar_timbrado(word(self.base / 'm.dotx', P.format('TOPO') + P.format('{{PETICAO}}'), principal='template.main'))
        partes, _ = self.ler(self.m.gerar_peca('a', 'x')['arquivo'])
        self.assertNotIn(b'template.main', partes['[Content_Types].xml'])

    def test_minuta_marca_pendencia_e_nao_sobrescreve(self):
        self.m.salvar({**DADOS, 'fonte': 'Arial', 'tamanho': '11.5'})
        d = self.m.ler_config(); d['timbrado'] = 'sem'; self.m.gravar(d)
        md = '# TÍTULO\n\n## I. FATOS\n\nEm **negrito com [PREENCHER: data]** e *itálico*, 2 * 3 e <tag>.\n\n> Citação\n\n| A | B |\n|---|---|\n| 1 | 2 |\n\na) item\n\n[[espaco]]\n[[quebra]]\n\n::direita Fim'
        r = self.m.gerar_peca(md, 'Ação: Fulana / 2026')
        self.assertEqual(r['pendencias'], ['[PREENCHER: data]']); self.assertTrue(r['arquivo'].endswith('-MINUTA.docx'))
        partes, t = self.ler(r['arquivo']); x = partes['word/document.xml'].decode()
        self.assertIn('MINUTA BLOQUEADA', t); self.assertIn('<tag>', t); self.assertNotIn('**', t); self.assertIn('2 * 3', t)
        for q in ('w:highlight w:val="yellow"', '<w:tbl>', '<w:br w:type="page"/>', 'w:ascii="Arial"', '<w:sz w:val="23"/>', 'w:left="2268"'):
            self.assertIn(q, x)
        self.assertNotEqual(self.m.gerar_peca(md, 'Ação: Fulana / 2026')['arquivo'], r['arquivo'])
        self.assertNotIn('MINUTA BLOQUEADA', self.ler(self.m.gerar_peca(md, 'y', 'aprovada')['arquivo'])[1])
        with self.assertRaises(ValueError):
            self.m.gerar_peca('  \n', 'z', 'aprovada')

    def test_linha_de_comando(self):
        env = {**os.environ, 'CORTEX_PASTA': str(self.base / 'cli')}
        def rodar(*a, entrada=None):
            return subprocess.run([sys.executable, str(ROOT / 'core/escritorio.py'), *map(str, a)], input=entrada, capture_output=True, encoding='utf-8', env=env)
        r = rodar('salvar', '--dados', '-', entrada='\ufeff' + json.dumps(DADOS, ensure_ascii=False)); self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(rodar('timbrado', '--gerar').returncode, 0)
        r = json.loads(rodar('teste').stdout); self.assertIn('5ª Vara', self.ler(r['arquivo'])[1])
        self.assertTrue(json.loads(rodar('estado').stdout)['configurado'])
        r = rodar('timbrado', 'nada.pdf'); self.assertEqual(r.returncode, 2); self.assertIn('[CONFERIR]', r.stderr); self.assertNotIn('Traceback', r.stderr)

    def test_janela_e_programa_usam_as_mesmas_opcoes(self):
        j = (ROOT / 'instalador/janela.ps1').read_text(encoding='utf-8-sig')
        for o in self.m.SISTEMAS + self.m.BENEFICIOS:
            self.assertIn(f"'{o}'", j)
        self.assertIn("'" + ' '.join(self.m.UFS) + "'", j)
        for n in ('janela.ps1', 'instalar.ps1'):
            b = (ROOT / 'instalador' / n).read_bytes()
            self.assertTrue(b.startswith(b'\xef\xbb\xbf'), 'o PowerShell 5.1 precisa do BOM para ler acentos')

    @unittest.skipUnless(sys.platform == 'win32', 'ajuste só no Windows')
    def test_instrucoes_apontam_para_o_python_da_instalacao(self):
        dest = self.base / '.claude'
        r = subprocess.run([sys.executable, str(ROOT / 'scripts/install.py'), '--dest', str(dest)], capture_output=True, encoding='utf-8', env={**os.environ, 'PYTHONUTF8': '1'})
        self.assertEqual(r.returncode, 0, r.stderr)
        exe = Path(sys.executable).as_posix()
        for p in dest.glob('skills/**/*.md'):
            t = p.read_text(encoding='utf-8')
            self.assertIsNone(re.search(r'(?<![\w/."-])python3? [\w./~-]+\.py\b', t), p)
        self.assertIn(f'"{exe}" .cortex/escritorio.py', (dest / 'skills/configurar-escritorio/SKILL.md').read_text(encoding='utf-8'))


if __name__ == '__main__':
    unittest.main()
