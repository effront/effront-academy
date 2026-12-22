# frozen_string_literal: true

module Learning
  # Mapeia XP acumulado para um rank nomeado em PT-BR, com piso e teto de XP.
  # Os pisos sao crescentes, o rank atual e o ultimo cujo piso nao supera o XP.
  class RankService
    RANKS = [
      { name: "Script Kiddie", floor: 0 },
      { name: "Enumerador", floor: 1_000 },
      { name: "Operador", floor: 3_000 },
      { name: "Analista", floor: 7_000 },
      { name: "Especialista", floor: 15_000 },
      { name: "Mestre", floor: 30_000 }
    ].freeze

    def self.for_xp(total_xp)
      new(total_xp).call
    end

    def initialize(total_xp)
      @total_xp = total_xp.to_i
    end

    def call
      index = current_index
      current = RANKS[index]
      upcoming = RANKS[index + 1]

      {
        rank: current[:name],
        next_rank: upcoming&.fetch(:name),
        rank_floor_xp: current[:floor],
        next_rank_xp: upcoming&.fetch(:floor)
      }
    end

    private

    attr_reader :total_xp

    def current_index
      last = 0
      RANKS.each_with_index do |rank, i|
        last = i if rank[:floor] <= total_xp
      end
      last
    end
  end
end
