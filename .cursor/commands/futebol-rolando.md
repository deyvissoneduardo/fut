# Objetivo

Criar regra de negocio com sqflite para não perde estado e nem dados quando aplicativo ficar em segundo plano ou fechar. Elabora o prompt para implementação dessa feature e salve em: `.cursor/prompts`

## Deve 
* Instalar `sqlflite`
* Criar Database com tabelas para lista de nomes, lista de times, historicos.
* Deve manter todas as funcionalidades existentes com a nova feature de salvar local
* Deve ter variavel com nome de `fute_rolando`
    * quando `true`: ir para `lib/app/modules/home/home_page.dart`e permitir tudo que essa pagina possiu como funcionalidade
    * quando `false`: ir para `lib/app/modules/home/page/list_time_page.dart` carregando do banco o ultimo estado salvo, isso incliu: dividedLists e historico
* Quando clicar no botão *Sortear* em `lib/app/modules/home/home_page.dart` deve setar `fute_rolando` para `false`
* Na tela `lib/app/modules/home/page/list_time_page.dart` na appBar deve ter iconButton para setar `fute_rolando` para `true`
* Deve seguir padrão de arquitetura do projeto
* Database deve ser Singleton
* Deve criar camadas de repositorios com interfaces seguindo as regras do projeto
* Deve criar testes unitarios e widgets e garantir que funcione
* Deve criar prompt detalhado com passo a passo da implementação dessa feature em ordem de importancia

## Não Deve 
* Não deve fazer commits
* Não deve criar comentarios desnecessaris
* Não deve implementar nada antes da minha aprovação