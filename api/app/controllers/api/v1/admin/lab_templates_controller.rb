# frozen_string_literal: true

module Api
  module V1
    module Admin
      class LabTemplatesController < BaseController
        def index
          templates = LabTemplate.order(:name)
          render json: templates.map { |t| template_json(t) }
        end

        def show
          template = LabTemplate.find_by!(hashid: params.expect(:id))
          render json: template_json(template)
        end

        def create
          template = LabTemplate.create!(template_params)

          AuditEvent.create!(
            user: current_user,
            action: "lab_template.created",
            resource_type: "LabTemplate",
            resource_id: template.id,
            metadata: { name: template.name, image: template.docker_image }
          )

          render json: template_json(template), status: :created
        end

        def update
          template = LabTemplate.find_by!(hashid: params.expect(:id))
          template.update!(template_params)

          AuditEvent.create!(
            user: current_user,
            action: "lab_template.updated",
            resource_type: "LabTemplate",
            resource_id: template.id,
            metadata: { name: template.name }
          )

          render json: template_json(template)
        end

        def destroy
          template = LabTemplate.find_by!(hashid: params.expect(:id))

          if template.lab_sessions.exists?
            return render json: {
              error: { code: "HAS_SESSIONS", message: "Template tem sessoes associadas. Remova-as primeiro." }
            }, status: :unprocessable_content
          end

          template.destroy!
          head :no_content
        end

        private

        def template_params
          params.expect(lab_template: [:name, :docker_image, :ram_limit, :description, :difficulty, :category,
                                       { exposed_ports: [] }])
        end

        def template_json(template)
          {
            id: template.hashid,
            name: template.name,
            docker_image: template.docker_image,
            ram_limit: template.ram_limit,
            exposed_ports: template.exposed_ports,
            description: template.description,
            difficulty: template.difficulty,
            category: template.category,
            sessions_count: template.lab_sessions.count,
            created_at: template.created_at,
            updated_at: template.updated_at
          }
        end
      end
    end
  end
end
