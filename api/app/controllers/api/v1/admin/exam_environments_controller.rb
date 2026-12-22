# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ExamEnvironmentsController < BaseController
        def index
          environments = ExamEnvironment.includes(:certification).order(:name)
          render json: ExamEnvironmentBlueprint.render(environments)
        end

        def show
          environment = ExamEnvironment.find_by_hashid!(params.expect(:id))
          render json: ExamEnvironmentBlueprint.render(environment)
        end

        def create
          environment = ExamEnvironment.create!(environment_params)

          AuditEvent.record(
            action: "exam_environment.created",
            user: current_user,
            auditable: environment,
            metadata: { name: environment.name, certification_id: environment.certification_id }
          )

          render json: ExamEnvironmentBlueprint.render(environment), status: :created
        end

        def update
          environment = ExamEnvironment.find_by_hashid!(params.expect(:id))
          environment.update!(environment_params)

          AuditEvent.record(
            action: "exam_environment.updated",
            user: current_user,
            auditable: environment,
            metadata: { name: environment.name }
          )

          render json: ExamEnvironmentBlueprint.render(environment)
        end

        private

        def environment_params
          params.expect(exam_environment: [
                          :name, :docker_compose_file, :ram_limit_mb, :status, :certification_id,
                          { target_apps: [%i[name description url]], flags: [%i[label points order]] }
                        ])
        end
      end
    end
  end
end
