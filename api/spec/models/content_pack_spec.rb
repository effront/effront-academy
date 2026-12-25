# frozen_string_literal: true

require "rails_helper"

RSpec.describe ContentPack, type: :model do
  it "gera hashid e valida slug unico" do
    pack = create(:content_pack, slug: "unico")
    expect(pack.hashid).to be_present
    expect { create(:content_pack, slug: "unico") }.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "expoe os enums de access_level e status" do
    pack = create(:content_pack, access_level: :complete, status: :archived)
    expect(pack).to be_complete
    expect(pack).to be_archived
  end
end

RSpec.describe ContentPackKey, type: :model do
  it "computa a fingerprint pelo DER da chave publica no create" do
    key = OpenSSL::PKey.generate_key("ED25519")
    record = create(:content_pack_key, public_key: key.public_to_pem)
    expect(record.fingerprint).to eq(Digest::SHA256.hexdigest(key.public_to_der))
  end

  it "rejeita fingerprint duplicada" do
    key = OpenSSL::PKey.generate_key("ED25519")
    create(:content_pack_key, public_key: key.public_to_pem)
    expect { create(:content_pack_key, public_key: key.public_to_pem) }
      .to raise_error(ActiveRecord::RecordInvalid)
  end

  it "revoga a chave" do
    record = create(:content_pack_key)
    record.revoke!
    expect(record).to be_revoked
    expect(ContentPackKey.active).not_to include(record)
  end
end

RSpec.describe ContentPackVersion, type: :model do
  it "rejeita versao duplicada no mesmo pack" do
    pack = create(:content_pack)
    create(:content_pack_version, content_pack: pack, version: "2.0.0")
    expect { create(:content_pack_version, content_pack: pack, version: "2.0.0") }
      .to raise_error(ActiveRecord::RecordInvalid)
  end
end
