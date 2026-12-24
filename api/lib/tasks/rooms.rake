# frozen_string_literal: true

require "digest"

module RoomSeeder
  module_function

  def h(answer)
    Digest::SHA256.hexdigest(answer.strip.downcase)
  end

  def find_lesson(patterns, lab_types)
    patterns.each do |pattern|
      lesson = Lesson.where("title ILIKE ?", "%#{pattern}%").first
      return lesson if lesson
    end
    lab_types.each do |lt|
      lesson = Lesson.where(lab_type: lt).first
      return lesson if lesson
    end
    nil
  end

  def count_questions(tasks)
    tasks.sum { |t| (t["questions"] || []).size }
  end

  def room_definitions
    [
      {
        name: "DVWA SQL Injection",
        patterns: ["SQL Injection"],
        lab_types: ["DVWA"],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Reconhecimento",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Qual a porta do servico HTTP?",
                "type" => "text",
                "answer_hash" => h("80")
              },
              {
                "id" => "q2",
                "text" => "Acesse o DVWA no navegador. Qual o titulo da pagina de login?",
                "type" => "text",
                "answer_hash" => h("dvwa")
              },
              {
                "id" => "q3",
                "text" => "Faca login com as credenciais padrao.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "SQL Injection Manual",
            "questions" => [
              {
                "id" => "q4",
                "text" => "No campo User ID, insira: 1' OR '1'='1. Quantos usuarios retornaram?",
                "type" => "text",
                "answer_hash" => h("5")
              },
              {
                "id" => "q5",
                "text" => "Qual o sobrenome do usuario com ID 1?",
                "type" => "text",
                "answer_hash" => h("admin")
              },
              {
                "id" => "q6",
                "text" => "Extraia a versao do banco com: 1' UNION SELECT null, version()#. " \
                          "Confirme que a string de versao do MySQL/MariaDB aparece no " \
                          "resultado da consulta, depois clique em Completar.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-3",
            "title" => "SQL Injection Automatizada",
            "questions" => [
              {
                "id" => "q7",
                "text" => "Use sqlmap para enumerar os bancos. Quantos bancos existem?",
                "type" => "text",
                "answer_hash" => h("2")
              },
              {
                "id" => "q8",
                "text" => "Qual o nome do banco principal da aplicacao?",
                "type" => "text",
                "answer_hash" => h("dvwa")
              }
            ]
          }
        ]
      },
      {
        name: "Juice Shop Login Bypass",
        patterns: ["OWASP Top 10"],
        lab_types: ["Juice Shop"],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Exploracao Inicial",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Acesse a aplicacao. Qual a porta da interface web?",
                "type" => "text",
                "answer_hash" => h("3000")
              },
              {
                "id" => "q2",
                "text" => "Abra a pagina de login.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Bypass de Autenticacao",
            "questions" => [
              {
                "id" => "q3",
                "text" => "No campo email, insira: ' OR 1=1--. Qual usuario voce acessou?",
                "type" => "text",
                "answer_hash" => h("admin")
              },
              {
                "id" => "q4",
                "text" => "Encontre o painel de administracao. Qual o path?",
                "type" => "text",
                "answer_hash" => h("/#/administration")
              },
              {
                "id" => "q5",
                "text" => "Acesse o painel de administracao e confirme que a lista de usuarios " \
                          "e exibida, incluindo o e-mail da conta de administrador, depois clique em Completar.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-3",
            "title" => "Score Board",
            "questions" => [
              {
                "id" => "q6",
                "text" => "Acesse /#/score-board e confirme que o quadro de desafios carrega, " \
                          "mostrando os desafios agrupados por categoria e nivel de dificuldade, " \
                          "depois clique em Completar.",
                "type" => "no_answer",
                "answer_hash" => nil
              },
              {
                "id" => "q7",
                "text" => "Complete o desafio 'DOM XSS'.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          }
        ]
      },
      {
        name: "WebGoat XSS",
        patterns: ["Cross-Site Scripting"],
        lab_types: ["DVWA"],
        tasks: [
          {
            "id" => "task-1",
            "title" => "Setup",
            "questions" => [
              {
                "id" => "q1",
                "text" => "Acesse o WebGoat. Qual a porta?",
                "type" => "text",
                "answer_hash" => h("8080")
              },
              {
                "id" => "q2",
                "text" => "Registre uma conta e faca login.",
                "type" => "no_answer",
                "answer_hash" => nil
              }
            ]
          },
          {
            "id" => "task-2",
            "title" => "Reflected XSS",
            "questions" => [
              {
                "id" => "q3",
                "text" => "Qual tag HTML e usada para executar JavaScript inline?",
                "type" => "text",
                "answer_hash" => h("script")
              },
              {
                "id" => "q4",
                "text" => "Insira o payload basico de XSS e observe o alerta.",
                "type" => "no_answer",
                "answer_hash" => nil
              },
              {
                "id" => "q5",
                "text" => "Qual atributo HTML pode executar JS sem a tag script?",
                "type" => "text",
                "answer_hash" => h("onerror")
              }
            ]
          }
        ]
      }
    ]
  end
end

namespace :rooms do
  desc "Seed room tasks data into existing lessons"
  task seed: :environment do
    rooms = RoomSeeder.room_definitions
    seeded = 0

    rooms.each do |room|
      lesson = RoomSeeder.find_lesson(room[:patterns], room[:lab_types])
      unless lesson
        puts "[SKIP] Nenhuma aula encontrada para: #{room[:name]}"
        next
      end

      version = lesson.current_version
      version ||= lesson.lesson_versions.order(created_at: :desc).first
      unless version
        puts "[SKIP] #{lesson.title} - sem versao publicada"
        next
      end

      fm = (version.front_matter || {}).merge(
        "room_mode" => true,
        "tasks" => room[:tasks]
      )

      version.update!(front_matter: fm)
      seeded += 1
      puts "[OK] #{lesson.title} (#{lesson.hashid}) - #{room[:tasks].size} tasks, " \
           "#{RoomSeeder.count_questions(room[:tasks])} questions"
    end

    puts "\n#{seeded}/#{rooms.size} rooms populadas."
  end

  desc "Generate SHA-256 hash for a room answer"
  task :hash, [:answer] => :environment do |_t, args|
    answer = args[:answer].to_s.strip.downcase
    puts "Answer: #{answer}"
    puts "SHA-256: #{Digest::SHA256.hexdigest(answer)}"
  end
end
