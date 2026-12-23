# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

RSpec.describe "Api::V1::ContentPacks", type: :request do
  describe "GET /api/v1/content_packs (publico)" do
    it "lista apenas packs publicados com flag de acesso" do
      create(:content_pack, status: :published, access_level: :free)
      create(:content_pack, status: :draft)

      get "/api/v1/content_packs"
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(1)
      expect(json.first["accessible"]).to be(true)
    end

    it "marca pack de tier superior como inacessivel para usuario sem entitlement" do
      pack = create(:content_pack, status: :published, access_level: :complete)
      get "/api/v1/content_packs/#{pack.hashid}"
      json = JSON.parse(response.body)
      expect(json["accessible"]).to be(false)
    end
  end

  describe "POST admin content pack versions" do
    around do |example|
      Dir.mktmpdir { |dir| @dir = dir; example.run }
    end

    def zip_upload
      src = File.join(@dir, "src")
      ContentPackBuilder.build_dir(src)
      path = ContentPackBuilder.zip_dir(src, File.join(@dir, "pack.zip"))
      Rack::Test::UploadedFile.new(path, "application/zip")
    end

    it "nega acesso a nao-admin" do
      pack = create(:content_pack)
      sign_in create(:user)
      post "/api/v1/admin/content_packs/#{pack.hashid}/content_pack_versions",
           params: { version: "1.0.0", file: zip_upload }
      expect(response).to have_http_status(:forbidden)
    end

    it "aceita upload do admin e enfileira o job" do
      pack = create(:content_pack, slug: "demo-pack")
      sign_in create(:user, :admin)

      expect do
        post "/api/v1/admin/content_packs/#{pack.hashid}/content_pack_versions",
             params: { version: "1.0.0", file: zip_upload }
      end.to have_enqueued_job(ContentPackImportJob)

      expect(response).to have_http_status(:created)
      expect(pack.content_pack_versions.count).to eq(1)
    end
  end

  describe "content pack keys (admin)" do
    it "cria e revoga chave sem expor segredo" do
      sign_in create(:user, :admin)
      pem = OpenSSL::PKey.generate_key("ED25519").public_to_pem

      post "/api/v1/admin/content_pack_keys",
           params: { content_pack_key: { name: "K", public_key: pem, owner_email: "a@b.com" } }
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body).not_to have_key("public_key")
      expect(body["fingerprint"]).to be_present

      key = ContentPackKey.last
      patch "/api/v1/admin/content_pack_keys/#{key.hashid}/revoke"
      expect(response).to have_http_status(:ok)
      expect(key.reload).to be_revoked
    end
  end
end
