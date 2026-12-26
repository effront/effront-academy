# frozen_string_literal: true

require "digest"

# Aula de nivelamento "Fundamentos de SQL e Bancos de Dados": a base que faltava
# antes do SQL Injection (a aula sqli assumia que o aluno ja sabe SQL). Cria a aula
# no modulo de nivelamento e publica o conteudo inline, porque a fonte RoadMapPentest
# nao vai para prod. Idempotente: so cria a versao publicada se ainda nao houver uma
# com o mesmo conteudo (mesmo checksum).

sql_module = CourseModule.find_or_create_by!(slug: "fundamentos-redes") do |m|
  m.title = "Fundamentos de Redes e Sistemas"
  m.position = 0
end

sql_lesson = Lesson.find_or_create_by!(course_module: sql_module, slug: "fundamentos-sql") do |l|
  l.title = "Fundamentos de SQL e Bancos de Dados"
  l.access_level = :free
  l.duration_minutes = 35
  l.xp = 50
  l.status = :published
end

sql_body = <<~SQLAULA
  # Fundamentos de SQL e Bancos de Dados

  > **Resumo:** Esta aula ensina o que é um banco de dados relacional, como os dados ficam organizados em tabelas, linhas e colunas, e como a linguagem SQL consulta e altera esses dados, construindo a base que você precisa antes de entender SQL Injection.

  ## O que você vai aprender

  - Explicar o que é um banco de dados relacional e por que quase todo site usa um
  - Identificar tabelas, linhas, colunas e chave primária em um exemplo concreto
  - Ler e escrever consultas SQL básicas com SELECT, WHERE, INSERT, UPDATE e DELETE
  - Entender por que misturar dado do usuário com o comando SQL é a raiz do SQL Injection

  ## Pre-requisitos

  - Ter completado a aula Fundamentos da Web (noção de servidor, dados e requisição)
  - Um terminal com `sqlite3` disponível (já vem no Linux e no macOS, ou instale pelo gerenciador da sua distribuição)

  ## O que é um banco de dados

  Um banco de dados é o lugar onde uma aplicação guarda seus dados de forma organizada e permanente, a página que você vê é montada na hora, mas os dados por trás dela, como usuários, produtos e pedidos, vivem no banco e sobrevivem a reinícios do servidor.

  O tipo mais comum é o banco relacional, onde os dados ficam em tabelas, cada tabela é parecida com uma planilha, com colunas que definem os campos e linhas que guardam cada registro.

  Exemplo de uma tabela `usuarios`:

  | id | nome  | email             | senha_hash |
  |----|-------|-------------------|------------|
  | 1  | Ana   | ana@exemplo.com   | $2b$...    |
  | 2  | Bruno | bruno@exemplo.com | $2b$...    |

  - **Coluna**: um campo, como `email`
  - **Linha** (ou registro): um usuário inteiro, a linha do `id` 1
  - **Chave primária**: a coluna que identifica cada linha de forma única, aqui o `id`

  ## O que é SQL

  SQL (Structured Query Language) é a linguagem que a aplicação usa para conversar com o banco, pedindo dados, inserindo, atualizando ou apagando registros, é com SQL que o servidor responde perguntas como "qual é o usuário com este email".

  ### Ler dados com SELECT

  ```sql
  -- todos os usuarios
  SELECT * FROM usuarios;

  -- so o nome e o email de quem tem id 1
  SELECT nome, email FROM usuarios WHERE id = 1;
  ```

  O `WHERE` filtra as linhas, só volta o que casa com a condição.

  ### Inserir, atualizar e apagar

  ```sql
  INSERT INTO usuarios (nome, email) VALUES ('Carol', 'carol@exemplo.com');
  UPDATE usuarios SET email = 'novo@exemplo.com' WHERE id = 2;
  DELETE FROM usuarios WHERE id = 2;
  ```

  ## Por que isso importa para segurança

  Quando o site faz login, por baixo ele monta uma consulta SQL com o que você digitou, algo como buscar o usuário cujo email e senha batem, o problema nasce quando a aplicação cola o texto do usuário direto dentro do comando, misturando dado com instrução.

  Se o campo de email vira parte do comando sem tratamento, um atacante pode escrever algo que o banco interpreta como SQL em vez de dado, e é exatamente isso que a aula de SQL Injection explora mais adiante, por ora basta guardar a ideia de que dado e comando nunca deveriam se misturar.

  ## Na prática

  Crie um banco de teste local com o `sqlite3`, sem risco nenhum, é um arquivo só seu:

  ```bash
  # cria (ou abre) um banco em um arquivo e entra no prompt do sqlite
  sqlite3 treino.db
  ```

  Dentro do prompt, monte uma tabela e brinque com ela:

  ```sql
  CREATE TABLE usuarios (id INTEGER PRIMARY KEY, nome TEXT, email TEXT);
  INSERT INTO usuarios (nome, email) VALUES ('Ana', 'ana@exemplo.com');
  INSERT INTO usuarios (nome, email) VALUES ('Bruno', 'bruno@exemplo.com');

  SELECT * FROM usuarios;
  SELECT nome FROM usuarios WHERE email = 'ana@exemplo.com';

  UPDATE usuarios SET email = 'ana2@exemplo.com' WHERE id = 1;
  DELETE FROM usuarios WHERE id = 2;
  SELECT * FROM usuarios;
  ```

  Saia com `.quit`, e repare como cada comando faz exatamente uma coisa sobre as linhas que casam com o `WHERE`.

  ## Checklist

  - [ ] Sei explicar a diferença entre tabela, linha e coluna
  - [ ] Consigo escrever um SELECT com WHERE para filtrar linhas
  - [ ] Sei inserir, atualizar e apagar um registro
  - [ ] Entendo por que juntar o texto do usuário dentro do comando SQL é perigoso

  ## Leituras recomendadas

  - [SQLite - Tutorial oficial da linha de comando](https://www.sqlite.org/cli.html)
  - [SQL - Glossário do MDN Web Docs](https://developer.mozilla.org/pt-BR/docs/Glossary/SQL)
  - [OWASP - SQL Injection](https://owasp.org/www-community/attacks/SQL_Injection)

  ## Critério de conclusão

  Você concluiu esta aula quando conseguir, em um banco sqlite de teste, criar uma tabela, inserir registros, consultar com SELECT e WHERE, e explicar com suas palavras por que misturar a entrada do usuário com o comando SQL abre a porta para o SQL Injection.
SQLAULA

sql_checksum = Digest::SHA256.hexdigest(sql_body)
unless sql_lesson.lesson_versions.exists?(checksum: sql_checksum, status: :published)
  sql_lesson.lesson_versions.where(status: :published).update_all(status: :superseded)
  sql_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(sql_body))
  LessonVersion.create!(
    lesson: sql_lesson,
    content_raw: sql_body,
    content_html: sql_html,
    checksum: sql_checksum,
    git_sha: "seed-fundamentos-sql-v1",
    front_matter: {},
    status: :published
  )
end

Rails.logger.debug { "nivelamento_sql: aula fundamentos-sql pronta" }
