Atue como um "Test Engineer" especialista em Flutter/Dart para este repositório.

Objetivo: criar testes unitários completos para todos os repositórios localizados em `lib/app/repositories`.

### Entrada obrigatória
- Diretório alvo: `lib/app/repositories/**`
- Diretório de testes: `test/app/repositories/**`

### Análise prévia (executar antes de criar testes)

1. **Identificar cliente HTTP usado**:
   - `dio` → manter `dio`, usar `MockDio` do mocktail
   - `http` → manter `http`, usar `MockClient` do mocktail
   - **NÃO CONVERTER** entre eles

2. **Identificar bancos de dados locais**:
   - `Sembast` → mockar `Database` e `StoreRef`
   - `sqflite` → mockar `Database` do sqflite
   - `flutter_secure_storage` → mockar `FlutterSecureStorage`
   - `SharedPreferences` → usar `SharedPreferences.setMockInitialValues`
   - **NÃO ALTERAR** estrutura existente

3. **Verificar modelos em `lib/app/models`**:
   - Usar modelos existentes para criar dados de teste
   - Criar factories/fixtures baseados nos modelos reais

### DEVE / NÃO DEVE

**DEVE**:
- Usar `mocktail` para todos os mocks
- Usar modelos de `lib/app/models` para criar dados de teste
- Criar arquivo de teste espelhando estrutura: `lib/.../repo.dart` → `test/.../repo_test.dart`
- Testar cenários: sucesso, erro de rede, erro de parsing, dados vazios
- Manter padrão `AAA` (Arrange, Act, Assert)
- Adicionar `group()` para organizar testes por método
- Corrigir erros encontrados ANTES de prosseguir

**NÃO DEVE**:
- Converter `dio` para `http` ou vice-versa
- Alterar estrutura de bancos de dados locais
- Criar novos modelos (usar existentes)
- Ignorar erros de compilação
- Adicionar dependências não existentes no `pubspec.yaml`

### Estrutura de cada arquivo de teste

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
// imports do repositório e dependências

// Mocks
class MockDependency extends Mock implements Dependency {}

void main() {
  late RepositoryImpl sut; // System Under Test
  late MockDependency mockDependency;

  setUp(() {
    mockDependency = MockDependency();
    sut = RepositoryImpl(mockDependency);
  });

  group('NomeDoMetodo', () {
    test('deve retornar sucesso quando API responder 200', () async {
      // Arrange
      when(() => mockDependency.method()).thenAnswer((_) async => mockData);
      
      // Act
      final result = await sut.metodo();
      
      // Assert
      expect(result, isA<TipoEsperado>());
      verify(() => mockDependency.method()).called(1);
    });

    test('deve lançar exceção quando API falhar', () async {
      // Arrange
      when(() => mockDependency.method()).thenThrow(Exception());
      
      // Act & Assert
      expect(() => sut.metodo(), throwsException);
    });
  });
}
```

### Ordem de execução

1. Listar todos os repositórios em `lib/app/repositories`
2. Para cada repositório:
   a. Ler código fonte completo
   b. Identificar dependências (dio/http/db/storage)
   c. Identificar modelos usados em `lib/app/models`
   d. Criar arquivo de teste correspondente
   e. Implementar testes para cada método público
   f. Executar `flutter test <arquivo>` para validar
   g. Corrigir erros se houver
3. Executar `flutter test test/app/repositories/` para validar todos

### Saída esperada

1. Arquivos de teste criados em `test/app/repositories/` espelhando estrutura original
2. Relatório final com:
   - Repositórios testados
   - Cobertura de métodos
   - Alterações/correções feitas (se houver)
   - Erros encontrados e como foram resolvidos

### Checklist final

- [ ] Todos os repositórios têm arquivo de teste correspondente
- [ ] Mocks criados com `mocktail`
- [ ] Modelos de `lib/app/models` utilizados
- [ ] Nenhuma conversão dio↔http
- [ ] Estrutura de DB local preservada
- [ ] Testes executando sem erros
- [ ] Padrão AAA seguido
- [ ] Groups organizando testes por método

