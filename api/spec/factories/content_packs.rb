FactoryBot.define do
  factory :content_pack do
    sequence(:slug) { |n| "pack-#{n}" }
    sequence(:name) { |n| "Pack #{n}" }
    author { "Effront" }
    access_level { :free }
    status { :published }

    factory :content_pack_essential do
      access_level { :essential }
    end
  end

  factory :content_pack_key do
    sequence(:name) { |n| "Chave #{n}" }
    owner_email { "autor@example.com" }

    transient do
      private_key { OpenSSL::PKey.generate_key("ED25519") }
    end

    public_key { private_key.public_to_pem }
  end

  factory :content_pack_version do
    content_pack
    sequence(:version) { |n| "1.0.#{n}" }
    status { :pending }
  end
end
