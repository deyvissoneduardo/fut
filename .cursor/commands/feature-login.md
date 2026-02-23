# Objetivo

Elaborar prompt seguindo rules e padrao do projeto para **Implementar a feature de login**. salve em `.cursor/prompt` para analise antes da imlementação


## Deve
* Deve criar o modulo de auth com `login_screen.dart`, `login_view_model.dart`, e caso necessario criar pasta de widgets
* Deve criar pagina de login com e-mail, senha e botão para acessar
* Deve criar estados com enum
* Deve atualizar tela de acordos com os estados
* Deve criar testes de widgets
* Deve analisar `lib/app/data/repositories/auth_repository_impl.dart` e checar se esta de acordo com os padrão do projeto, caso haja necessidade
* Deve salvar token local para requisições futuras
* Deve Salvar uuid do usuario
* Deve Chamar home page quando sucesso
* Deve mostrar mensagem de error quando falha
* Criar testes unitarios para garantir que funcione
* Exemplo resposta `auth/login`: {
  "token": "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJpc3MiOiJodHRwczovL2Z1dGVib2wuY29tIiwic3ViIjoiNDViOTk3NTMtMDBjNy00OTFlLTg2NGEtZTViNWRhZDU3N2FkIiwidXBuIjoiZHVkdUBmdXRlYm9sLmNvbSIsImZ1bGxOYW1lIjoiRWR1YXJkbyIsInByb2ZpbGUiOiJBRE1JTiIsImdyb3VwcyI6WyJBRE1JTiJdLCJpYXQiOjE3NzE4NjgzNDEsImV4cCI6MTc3MTk1NDc0MSwianRpIjoiYmYwZjY2NGItMmExNy00M2I3LTk2N2UtMTZkNDYwNDA5MjdhIn0.yQNZLN6M8_NM0gq9WggfZoDyiEF6ZC6j9Q6T7Xijqjki5Pq62l-iPE3HYj-I8HVepjs86CXkPjaSIhw9Oy8-Kce2evXYix1uH2pX65f4QMjxBN1juCXWCM4OmrrLcfUkJgj3ET-d7dwKycVvfhjti92YDTrDcGtIx6pjkbNJViToMpO57avylECHC2PA2tK_SGwQu7uJ6_akVO2ldCtPWVw0bHSI1tJiLd5BJ2Kg_Y_RwYoNHSXdQ0Yg27QJvquRKJ6m_oR7Sxo-I5LWCL1Uo4ov5DO4_-SbfjTLHxv6ay2Zi4qERcH2NKeRXINEf1gIrzewbHRlYBMm1pfWNngMLA",
  "type": "Bearer",
  "expiresIn": 86400,
  "user": {
    "id": "45b99753-00c7-491e-864a-e5b5dad577ad",
    "fullName": "Eduardo",
    "email": "dudu@futebol.com",
    "profile": "ADMIN"
  }
}
