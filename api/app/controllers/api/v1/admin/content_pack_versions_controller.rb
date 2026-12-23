# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ContentPackVersionsController < BaseController
        UPLOAD_DIR = Rails.root.join("tmp/content_packs/uploads").freeze

        def index
          authorize ContentPack
          versions = pack.content_pack_versions.order(created_at: :desc)
          render json: ContentPackVersionBlueprint.render(versions)
        end

        def show
          authorize ContentPack
          version = pack.content_pack_versions.find_by_hashid!(params.expect(:id))
          render json: ContentPackVersionBlueprint.render(version)
        end

        def create
          authorize ContentPack
          upload = params[:file]
          return render_missing_file unless upload.respond_to?(:tempfile)

          version = pack.content_pack_versions.create!(version: params.expect(:version), status: :pending)
          ContentPackImportJob.perform_later(version.id, persist_upload(upload, version))
          AuditEvent.record(action: "content_pack.version_uploaded", user: current_user, auditable: version,
                            metadata: { slug: pack.slug, version: version.version })
          render json: ContentPackVersionBlueprint.render(version), status: :created
        end

        private

        def pack
          @pack ||= ContentPack.find_by_hashid!(params.expect(:content_pack_id))
        end

        def render_missing_file
          render json: { error: { code: "MISSING_FILE", message: "Envie o arquivo zip do pack" } },
                 status: :unprocessable_content
        end

        def persist_upload(upload, version)
          FileUtils.mkdir_p(UPLOAD_DIR)
          dest = UPLOAD_DIR.join("#{version.id}.zip")
          FileUtils.cp(upload.tempfile.path, dest)
          dest.to_s
        end
      end
    end
  end
end
