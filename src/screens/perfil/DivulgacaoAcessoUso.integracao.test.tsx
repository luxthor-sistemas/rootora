import React from 'react';
import { AppState } from 'react-native';
import { act, fireEvent, render, screen } from '@testing-library/react-native';
import { DivulgacaoAcessoUsoScreen } from './DivulgacaoAcessoUsoScreen';

jest.mock('../../hooks/useConsentimentoAcessoUso', () => ({
  useConsentimentoAcessoUso: () => ({ permitir: () => Promise.resolve(true) }),
}));
jest.mock('../../native/UsoApps');
const { temAcessoUso } = require('../../native/UsoApps');

const aviso = 'O acesso de uso está desligado. Você pode continuar usando o Rootora.';

it('CT-06: ignora resposta antiga enquanto verifica a concessão no retorno', async () => {
  let resolverAntiga: (valor: boolean) => void = () => {};
  let resolverAtual: (valor: boolean) => void = () => {};
  temAcessoUso.mockReturnValueOnce(new Promise(resolve => { resolverAntiga = resolve; }));
  temAcessoUso.mockReturnValueOnce(new Promise(resolve => { resolverAtual = resolve; }));
  const ouvintes: Array<(estado: string) => void> = [];
  jest.spyOn(AppState, 'addEventListener').mockImplementation(((_tipo: string, fn: (estado: string) => void) => {
    ouvintes.push(fn);
    return { remove: jest.fn() };
  }) as never);
  await render(<DivulgacaoAcessoUsoScreen uid="uid-1" onVoltar={jest.fn()} />);
  await fireEvent.press(screen.getByText('Permitir acesso de uso'));
  await act(async () => { ouvintes.forEach(fn => fn('active')); });
  await act(async () => { resolverAntiga(false); });
  expect(screen.queryByText(aviso)).toBeNull();
  await act(async () => { resolverAtual(true); });
  expect(screen.queryByText(aviso)).toBeNull();
});

it('CT-06: falha da ponte não anuncia recusa e permite nova verificação', async () => {
  temAcessoUso.mockReset();
  temAcessoUso.mockResolvedValueOnce(false);
  temAcessoUso.mockRejectedValueOnce(new Error('falha nativa'));
  temAcessoUso.mockResolvedValueOnce(false);
  const ouvintes: Array<(estado: string) => void> = [];
  jest.spyOn(AppState, 'addEventListener').mockImplementation(((_tipo: string, fn: (estado: string) => void) => {
    ouvintes.push(fn);
    return { remove: jest.fn() };
  }) as never);
  await render(<DivulgacaoAcessoUsoScreen uid="uid-1" onVoltar={jest.fn()} />);
  await fireEvent.press(screen.getByText('Permitir acesso de uso'));
  await act(async () => { ouvintes.forEach(fn => fn('active')); });
  expect(screen.queryByText(aviso)).toBeNull();
  await act(async () => { ouvintes.forEach(fn => fn('active')); });
  expect(screen.getByText(aviso)).toBeTruthy();
});
