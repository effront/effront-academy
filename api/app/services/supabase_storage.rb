# frozen_string_literal: true

# Ponto unico de configuracao do storage S3-compativel do Supabase.
# Centraliza o client e a geracao de signed URLs pra objetos de bucket privado.
class SupabaseStorage
  def self.client
    Aws::S3::Client.new(
      access_key_id: ENV.fetch("SUPABASE_S3_ACCESS_KEY"),
      secret_access_key: ENV.fetch("SUPABASE_S3_SECRET_KEY"),
      region: ENV.fetch("SUPABASE_S3_REGION", "sa-east-1"),
      endpoint: ENV.fetch("SUPABASE_S3_ENDPOINT"),
      force_path_style: true
    )
  end

  # Signed URL de GET de curta duracao pra um objeto privado.
  def self.presigned_get(bucket:, key:, expires_in: 300)
    Aws::S3::Presigner.new(client: client).presigned_url(
      :get_object, bucket: bucket, key: key, expires_in: expires_in
    )
  end
end
