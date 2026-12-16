---
name: stack-projeto
description: Convenções reais deste projeto (camadas, nomes, testes, erros, dados, telas), tiradas do código. Use junto com a skill de stack do núcleo ao planejar, implementar ou revisar.
---

## Camadas

- App.tsx monta os provedores e o RootNavigator. O navegador chama useAuth e passa as ações de entrada à tela por props (App.tsx:9, src/navigation/RootNavigator.tsx:127).
- No cadastro, useAuth combina services/auth e services/firestore, que usam o SDK Firebase modular (src/hooks/useAuth.ts:34, src/services/auth.ts:22, src/services/firestore.ts:100).
- O hook de coleta de uso combina a ponte native/UsoApps, a agregação de domain/usoApps e services/firestore (src/hooks/useColetaUsoApps.ts:3).

## Nomes

- Telas usam o sufixo Screen e hooks usam o prefixo use. As rotas SignIn e ForgotPassword são tipadas em RootStackParamList (src/screens/auth/SignInScreen.tsx:26, src/hooks/usePerfil.ts:46, src/navigation/RootNavigator.tsx:24).
- O Firestore usa users/{uid} e subcoleções como dailyLogs, essentialTasks e challenges. O ID em dailyLogs é a data (firestore.rules:5, firestore.rules:10).

## Testes

- Jest usa o preset React Native. A suíte de login renderiza a tela com NavigationContainer e Testing Library. A suíte do hook usa renderHook e simula os serviços com dados fictícios por caso (jest.config.js:9, src/screens/auth/SignInScreen.test.tsx:7, src/hooks/useAuth.test.ts:58).
- A suíte de auth chama as funções de services/auth com o Firebase simulado em __mocks__/@react-native-firebase/auth.js. Rode só esse arquivo com `npm test -- --runInBand --runTestsByPath src/services/auth.test.ts` (src/services/auth.test.ts:1).

## Erros e telas

- O hook traduz códigos de autenticação do Firebase para português. A tela de login exibe a mensagem no formulário e desabilita ações durante o envio (src/domain/authErrors.ts:17, src/hooks/useAuth.ts:46, src/screens/auth/SignInScreen.tsx:34, src/screens/auth/SignInScreen.tsx:91).
- O formulário usa TextField, PrimaryButton e SecondaryButton com o tema comum. O perfil recebe estado e ações de usePerfil e mostra o carregamento. A tela inicial distingue lista de tarefas vazia (src/screens/auth/SignInScreen.tsx:6, src/screens/perfil/PerfilScreen.tsx:81, src/screens/perfil/PerfilScreen.tsx:149, src/screens/HomeScreen.tsx:447).

## Dados

- firebase.json aponta para firestore.rules. As regras de users/{uid} e subcoleções conferem o UID autenticado. services/firestore retorna null para perfil ausente e usa writeBatch por página para limpar subcoleções (firebase.json:2, firestore.rules:5, src/services/firestore.ts:131, src/services/firestore.ts:826).
- Preferências locais usam chaves definidas em STORAGE_KEYS e serialização JSON em salvarItem e lerItem (src/utils/storage.ts:3, src/utils/storage.ts:27).
