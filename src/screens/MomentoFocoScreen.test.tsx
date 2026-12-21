import React from 'react';
import { fireEvent, render, screen, waitFor } from '@testing-library/react-native';
import { MomentoFocoScreen } from './MomentoFocoScreen';

jest.mock('../services/firestore');
jest.mock('../services/analytics');

const { registrarSessaoFocoNoDia } = require('../services/firestore');

const tarefa = { id: 'tarefa-1', titulo: 'Abrir o material', essencial: false, concluida: false };

describe('MomentoFocoScreen', () => {
  it('CT-03: inicia e encerra o foco voluntário e registra a sessão da tarefa', async () => {
    const onMarcar = jest.fn();
    const onFechar = jest.fn();
    registrarSessaoFocoNoDia.mockClear();
    await render(
      <MomentoFocoScreen uid="uid-1" tarefa={tarefa} onEstouTravado={jest.fn()}
        onMarcarTarefaComoFeita={onMarcar} onFechar={onFechar} />,
    );
    expect(screen.getByRole('button', { name: '5 min' }).props.accessibilityState).toEqual({ selected: true });
    expect(screen.queryByText(/Bloqueio de apps/)).toBeNull();
    await fireEvent.press(screen.getByText('2 min'));
    await fireEvent.press(screen.getByText('Iniciar momento de foco'));
    expect(screen.getByText('Só 2 minutos. Pode parar depois.')).toBeTruthy();
    await fireEvent.press(screen.getByText('Parar aqui'));
    await waitFor(() => expect(registrarSessaoFocoNoDia).toHaveBeenCalledWith(
      'uid-1',
      expect.any(String),
      expect.objectContaining({
        tarefaId: tarefa.id,
        origem: 'home',
        duracaoPlanejadaSeg: 120,
        resultado: 'parou',
      }),
    ));
    expect(registrarSessaoFocoNoDia).toHaveBeenCalledTimes(1);
    expect(onFechar).toHaveBeenCalledTimes(1);
    expect(onMarcar).not.toHaveBeenCalled();
  });

  it('oferece ajuda antes de iniciar', async () => {
    const onEstouTravado = jest.fn();
    await render(
      <MomentoFocoScreen uid="uid-1" tarefa={tarefa} onEstouTravado={onEstouTravado}
        onMarcarTarefaComoFeita={jest.fn()} onFechar={jest.fn()} />,
    );
    await fireEvent.press(screen.getByText('Estou travado'));
    expect(onEstouTravado).toHaveBeenCalledTimes(1);
  });

  it('fecha a escolha de duração ao usar o botão voltar do Android antes de iniciar', async () => {
    const onFechar = jest.fn();
    await render(
      <MomentoFocoScreen uid="uid-1" tarefa={tarefa} onEstouTravado={jest.fn()}
        onMarcarTarefaComoFeita={jest.fn()} onFechar={onFechar} />,
    );
    await fireEvent(screen.getByTestId('momento-foco-modal'), 'requestClose');
    expect(onFechar).toHaveBeenCalledTimes(1);
  });
});
