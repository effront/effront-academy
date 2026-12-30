# frozen_string_literal: true

module Api
  module V1
    # Segundo cerebro: grafo de conhecimento do aluno (dado privado, current_user).
    class CerebroController < BaseController
      def graph
        render json: Learning::KnowledgeGraph.call(current_user)
      end
    end
  end
end
