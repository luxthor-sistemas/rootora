import { useEffect, useState } from 'react';
import { AppState } from 'react-native';
import { temAcessoUso } from '../native/UsoApps';

interface UseAcessoUsoResultado {
  /** true só quando o acesso de uso está concedido ao Rootora no sistema. */
  concedido: boolean;
  carregando: boolean;
  falha: boolean;
}

/**
 * Status real do acesso de uso (HU-02). A concessão é manual nas
 * configurações do Android, então reavalia quando o app volta ao primeiro
 * plano.
 */
export function useAcessoUso(): UseAcessoUsoResultado {
  const [estado, setEstado] = useState<UseAcessoUsoResultado>({
    concedido: false,
    carregando: true,
    falha: false,
  });

  useEffect(() => {
    let ultimaConsulta = 0;

    async function verificar() {
      const consulta = ++ultimaConsulta;
      setEstado(anterior => ({ ...anterior, carregando: true }));
      const resultado = await temAcessoUso().then(
        concedido => ({ concedido, falha: false }),
        () => ({ concedido: false, falha: true }),
      );
      if (consulta === ultimaConsulta) {
        setEstado({ ...resultado, carregando: false });
      }
    }

    verificar();
    const subscription = AppState.addEventListener('change', estado => {
      if (estado === 'active') {
        verificar();
      }
    });
    return () => {
      ultimaConsulta++;
      subscription.remove();
    };
  }, []);

  return estado;
}
