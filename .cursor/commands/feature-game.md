# Objetivo

Elabora prompt para criação do modulo de `games`. O prompt deve ser salvo em `.cursor/prompt` levando em consideração pacotes que deverão ser incorporados ao projeto, regras de negocios, exemplos quando possivel, para que seja analisado antes da implementação.

## endpoints:
* GET: `/api/games` => Retorna lista de todos os jogos ordenados por data (apenas ADMIN/SUPER_ADMIN)
* POST: `/api/games` => Cria um novo jogo (apenas ADMIN/SUPER_ADMIN)
* GET: `/api/games/{id}` => Retorna um jogo pelo ID (apenas ADMIN/SUPER_ADMIN)
* GET: `/api/games/{id}/release` => Inicia o jogo, bloqueando novas confirmacoes (apenas ADMIN/SUPER_ADMIN)
**SÃO ENDPOINTS AUNTENTICADOS USE O TOKEN DE `lib/app/data/repositories/auth_repository_impl.dart` PARA AUTORIZA**

# DEVE IMPLEMENTA O AUTHORIZATION BEARER TOKEN EM ONRESPONSE `lib/app/core/network/interceptors/logging_interceptor.dart`


## Deve
* Deve sempre seguir rules e padrão do projeto
* Deve criar modulos de games com screens e widgetes necessarios seguindo tema ja configurado e melhores praticas de UI/UX do material 3
* Deve serguir padrao de `either` em todos repositorios
* Deve criar modulos de `games` apos o `login`e antes de `home_page`
* Deve criar botão para aparecer um showAdaptiveDialog para criar jogo(POST: `/api/games`)
* Deve Calendario para escolher `startDate`, **sempre da data atual pra frente**
* Deve usar pacotes para selecioar hora `startHour`
* Deve aparecer messagem de sucesso ou error usando o padrao do `lib/app/core/helpers/snackbar_service.dart` ao chamar POST: `/api/games`
* Deve lista todos os jogos, mas permitir acessar somente da data atual e futuros, remover da lista jogos anterior a data atual
* Deve aparecer messagem de sucesso ou error usando o padrao do `lib/app/core/helpers/snackbar_service.dart` ao chamar `/api/games/{id}/release`
* Deve Criar testes de widgets e unitarios com dados mocados

### Exemplo de endpoints
* GET: `/api/games` => retorno:  [{
  "id": "58aAE5Ff-66a7-e5FE-527F-7E2dEF13EA52",
  "gameDate": "2022-03-10T12:15:50-04:00",
  "released": true,
  "createdAt": "2022-03-10T12:15:50-04:00",
  "updatedAt": "2022-03-10T12:15:50-04:00"
},{
  "id": "C4dB8C8F-E5D9-dF7b-9cdf-B5B8BfF2C86B",
  "gameDate": "2022-03-10T12:15:50-04:00",
  "released": true,
  "createdAt": "2022-03-10T12:15:50-04:00",
  "updatedAt": "2022-03-10T12:15:50-04:00"
}]
* POST: `/api/games` => body: {
  "startDate": "2026-02-28",
  "startHour": "21:30"
} => retorno: {
  "id": "C4dB8C8F-E5D9-dF7b-9cdf-B5B8BfF2C86B",
  "gameDate": "2022-03-10T12:15:50-04:00",
  "released": true,
  "createdAt": "2022-03-10T12:15:50-04:00",
  "updatedAt": "2022-03-10T12:15:50-04:00",
  "message": "string"
}
* GET: `api/games/364DFBB8-aF8D-DEcD-4383-04CE17e6A871` =>retorno {
  "id": "5D83FD0b-AE3C-272a-8B90-2BBaA64Cc5E4",
  "gameDate": "2022-03-10T12:15:50-04:00",
  "released": true,
  "createdAt": "2022-03-10T12:15:50-04:00",
  "updatedAt": "2022-03-10T12:15:50-04:00"
}
* GET: `/api/games/5D83FD0b-AE3C-272a-8B90-2BBaA64Cc5E4/release`=> retorno: {
  "id": "5D83FD0b-AE3C-272a-8B90-2BBaA64Cc5E4",
  "gameDate": "2022-03-10T12:15:50-04:00",
  "released": true,
  "createdAt": "2022-03-10T12:15:50-04:00",
  "updatedAt": "2022-03-10T12:15:50-04:00"
}