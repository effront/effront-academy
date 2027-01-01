# frozen_string_literal: true

# Agendamento recorrente idempotente para jobs que se auto-reagendam.
#
# Problema que resolve: um job que roda `self.class.perform_later` no boot do
# Sidekiq E se auto-reagenda cria uma cadeia nova a cada boot, acumulando
# execucoes paralelas (cada deploy = mais uma cadeia rodando no mesmo intervalo).
#
# Solucao: a proxima execucao so e reagendada se ESTA run vencer um lock NX no
# Redis com TTL menor que o intervalo, entao:
#   - cadeias paralelas colapsam para uma so dentro de um ciclo (as perdedoras
#     nao reagendam e morrem), inclusive as ja acumuladas no Redis;
#   - a unica cadeia sobrevivente sempre vence o NX no proximo ciclo, porque o
#     lock ja expirou (TTL < intervalo) quando a run agendada dispara;
#   - se a cadeia morrer (ex: esgotar retries), o lock expira e o proximo boot
#     reinicia uma unica cadeia.
module SingletonRecurring
  extend ActiveSupport::Concern

  # Margem abaixo do intervalo de reagendamento. O lock precisa expirar antes
  # da proxima run agendada disparar, senao a propria cadeia sobrevivente
  # falharia o NX e morreria. Jobs do Sidekiq nunca disparam adiantado, entao
  # 10 minutos de folga abaixo do intervalo de 1h sao seguros.
  LOCK_MARGIN = 10.minutes

  class_methods do
    def recurring_lock_key
      "job:recurring:#{name}"
    end

    # Enfileira a cadeia no boot. Seguro chamar em todo boot: se ja houver uma
    # cadeia viva, a run disparada aqui perde o NX e morre sem reagendar.
    def ensure_running
      perform_later
    end
  end

  # Reagenda a proxima execucao somente se esta run vencer o slot singleton.
  def reschedule(interval)
    # O lock precisa expirar antes da proxima run agendada. Para intervalos
    # curtos (ex.: 5 min), a margem fixa de 10 min deixaria o TTL negativo e
    # mataria a cadeia, entao usamos no maximo metade do intervalo.
    margin = [LOCK_MARGIN, interval / 2].min
    ttl = (interval - margin).to_i
    won = Sidekiq.redis do |conn|
      conn.set(self.class.recurring_lock_key, Time.current.to_i, nx: true, ex: ttl)
    end
    self.class.set(wait: interval).perform_later if won
  end
end
