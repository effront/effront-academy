# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ImportRunsController < BaseController
        def index
          runs = ImportRun.order(created_at: :desc)
          render json: ImportRunBlueprint.render(runs)
        end

        def show
          run = ImportRun.find_by!(id: params.expect(:id))
          render json: ImportRunBlueprint.render(run)
        end

        def create
          run = ImportRun.create!(
            git_sha: params.require(:git_sha),
            status: :pending
          )
          ContentImportJob.perform_later(git_sha: run.git_sha)
          render json: ImportRunBlueprint.render(run), status: :created
        end
      end
    end
  end
end
