import {
  appsPorTempoDesc,
  diasComUsoApps,
  formatarDuracao,
  reflexaoSemanal,
  segundosPorNomeApp,
  somarAberturasRedes,
  somarSegundosRedes,
} from './resumoRedes';
import { UsoApps } from './types';

// Segunda-feira real (14/out/2026) — mesma semana usada nos cenários da HU.
const SEGUNDA = new Date(2026, 9, 19);

describe('HU-08 · Tempo nas redes e reflexão da semana', () => {
  describe('formatarDuracao (RN05)', () => {
    it('semana sem nenhum uso medido: "0 min"', () => {
      expect(formatarDuracao(0)).toBe('0 min');
    });

    it('menos de 1 minuto: "menos de 1 min"', () => {
      expect(formatarDuracao(30)).toBe('menos de 1 min');
    });

    it('só minutos: "52 min"', () => {
      expect(formatarDuracao(52 * 60)).toBe('52 min');
    });

    it('hora cheia, sem minutos: "1h"', () => {
      expect(formatarDuracao(60 * 60)).toBe('1h');
    });

    it('horas e minutos arredondados pra baixo: "6h 40min"', () => {
      expect(formatarDuracao(6 * 3600 + 40 * 60 + 59)).toBe('6h 40min');
    });
  });

  describe('somarSegundosRedes (RN02, RN14)', () => {
    it('soma só pacotes da lista curada, ignorando chaves de horário irmãs no mesmo mapa', () => {
      const usoApps = {
        'com.instagram.android': { segundos: 100, aberturas: 2 },
        'com.whatsapp': { segundos: 999, aberturas: 99 },
        primeiroUsoDia: '2026-10-19T08:00:00',
        ultimoUsoAntesPausaLonga: '2026-10-19T22:00:00',
      } as unknown as UsoApps;

      expect(somarSegundosRedes([{ usoApps }])).toBe(100);
    });

    it('log sem usoApps conta como zero', () => {
      expect(somarSegundosRedes([{}])).toBe(0);
    });
  });

  describe('somarAberturasRedes (RN10)', () => {
    it('soma aberturas só dos pacotes curados', () => {
      const usoApps: UsoApps = {
        'com.instagram.android': { segundos: 100, aberturas: 3 },
        'com.zhiliaoapp.musically': { segundos: 50, aberturas: 2 },
      };
      expect(somarAberturasRedes([{ usoApps }])).toBe(5);
    });
  });

  describe('segundosPorNomeApp / appsPorTempoDesc (RN08)', () => {
    it('Cenário 7: agrupa os 2 pacotes do TikTok e soma Instagram, ordenado do maior pro menor', () => {
      const usoApps: UsoApps = {
        'com.zhiliaoapp.musically': { segundos: 15 * 60, aberturas: 1 },
        'com.ss.android.ugc.trill': { segundos: 15 * 60, aberturas: 1 },
        'com.instagram.android': { segundos: 20 * 60, aberturas: 1 },
      };
      const porNome = segundosPorNomeApp([{ usoApps }]);
      expect(porNome).toEqual({ TikTok: 30 * 60, Instagram: 20 * 60 });
      expect(appsPorTempoDesc(porNome)).toEqual([
        { nome: 'TikTok', segundos: 30 * 60 },
        { nome: 'Instagram', segundos: 20 * 60 },
      ]);
    });
  });

  describe('diasComUsoApps (RN06, RN10)', () => {
    it('conta só dias com o campo usoApps presente', () => {
      expect(
        diasComUsoApps([{ usoApps: {} }, {}, { usoApps: { 'com.instagram.android': { segundos: 1, aberturas: 1 } } }]),
      ).toBe(2);
    });
  });

  describe('reflexaoSemanal (RN10)', () => {
    const semanaAnteriorComBase = [
      { data: '2026-10-12', usoApps: { 'com.instagram.android': { segundos: 3600, aberturas: 3 } } },
      { data: '2026-10-13', usoApps: { 'com.instagram.android': { segundos: 3600, aberturas: 3 } } },
      { data: '2026-10-14', usoApps: { 'com.instagram.android': { segundos: 3600 * 3, aberturas: 10 } } },
      { data: '2026-10-15', usoApps: { 'com.instagram.android': { segundos: 3600, aberturas: 3 } } },
      { data: '2026-10-16', usoApps: { 'com.instagram.android': { segundos: 0, aberturas: 0 } } },
    ];

    it('Cenário 10/12: com base de 4+ dias, devolve período, total, app principal, média, dia mais longo e aberturas — sem proposta de desafio', () => {
      const dados = reflexaoSemanal(semanaAnteriorComBase, SEGUNDA);

      expect(dados).not.toBeNull();
      expect(dados?.periodoLabel).toBe('Semana de 12 a 18 de out');
      expect(dados?.duracaoTotal).toBe('6h');
      expect(dados?.appPrincipalTexto).toBe('O Instagram ficou com mais da metade.');
      expect(dados?.diaMaisLongoAbreviado).toBe('qua');
      expect(dados?.totalAberturas).toBe(19);
      expect(dados).not.toHaveProperty('desafio');
      expect(dados).not.toHaveProperty('proposta');
    });

    it('Cenário 11: sem base de 4 dias, não mostra a reflexão', () => {
      expect(reflexaoSemanal(semanaAnteriorComBase.slice(0, 3), SEGUNDA)).toBeNull();
    });
  });
});
